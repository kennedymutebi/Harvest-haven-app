import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/config/env.dart';
import 'package:harvest_haven_mobile/core/network/auth_session_events.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/storage/secure_storage.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

/// Factory signature for creating a WebSocketChannel (injectable for tests).
typedef WebSocketChannelFactory = WebSocketChannel Function(Uri uri);

/// Fallback fetcher signature for `GET /updates/?updated_since=...`.
typedef RealtimeFallbackFetcher = Future<Map<String, dynamic>> Function(
  String? updatedSince,
);

/// Optional token refresher callback (returns new access token or null).
typedef RealtimeTokenRefresher = Future<String?> Function();

/// Connection state exposed by [RealtimeService].
enum RealtimeConnectionStatus { disconnected, connecting, connected }

/// Pure helper that converts an HTTP(S) API base URL into the backend
/// WebSocket URI (`ws://.../ws/realtime/?token=...`).
Uri buildRealtimeWsUri(String baseUrl, String token) {
  final parsed = Uri.parse(baseUrl.trim());
  final scheme = parsed.scheme == 'https' ? 'wss' : 'ws';
  return Uri(
    scheme: scheme,
    host: parsed.host,
    port: parsed.hasPort ? parsed.port : null,
    path: '/ws/realtime/',
    queryParameters: {'token': token},
  );
}

/// Manages a single multiplexed WebSocket connection for the mobile app with:
/// - JWT authentication using the token already stored in [SecureStore]
/// - Silent JWT refresh on 4401 expiry and reconnect when REST refreshes token
/// - Exponential backoff auto-reconnect on drop (without cancelling fallback poll)
/// - Catch-up `updated_since` sync on reconnect and app resume
/// - Lightweight `updated_since` fallback polling every 25s while disconnected
class RealtimeService {
  RealtimeService({
    required SecureStore store,
    Dio? dio,
    String? baseUrl,
    bool enabled = !Env.useFakeApi,
    AuthSessionEvents? sessionEvents,
    WebSocketChannelFactory? channelFactory,
    RealtimeFallbackFetcher? fallbackFetcher,
    RealtimeTokenRefresher? tokenRefresher,
    this.initialBackoff = const Duration(seconds: 2),
    this.maxBackoff = const Duration(seconds: 30),
    this.fallbackPollInterval = const Duration(seconds: 25),
    this.pingInterval = const Duration(seconds: 25),
    this.pongTimeout = const Duration(seconds: 6),
  })  : _store = store,
        _dio = dio,
        _baseUrlOverride = baseUrl,
        _enabled = enabled,
        _channelFactory = channelFactory ?? WebSocketChannel.connect,
        _fallbackFetcher = fallbackFetcher,
        _tokenRefresher = tokenRefresher {
    _tokenRefreshSub = sessionEvents?.onTokenRefreshed.listen((_) {
      unawaited(onTokenRefreshed());
    });
  }

  final SecureStore _store;
  final Dio? _dio;
  final String? _baseUrlOverride;
  final bool _enabled;
  final WebSocketChannelFactory _channelFactory;
  final RealtimeFallbackFetcher? _fallbackFetcher;
  final RealtimeTokenRefresher? _tokenRefresher;

  final Duration initialBackoff;
  final Duration maxBackoff;
  final Duration fallbackPollInterval;
  final Duration pingInterval;
  final Duration pongTimeout;

  final StreamController<RealtimeEvent> _eventsController =
      StreamController<RealtimeEvent>.broadcast();
  final StreamController<RealtimeConnectionStatus> _statusController =
      StreamController<RealtimeConnectionStatus>.broadcast();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _channelSub;
  StreamSubscription<String>? _tokenRefreshSub;
  Timer? _reconnectTimer;
  Timer? _fallbackTimer;
  Timer? _pingTimer;
  Timer? _pongWatchdogTimer;

  bool _active = false;
  bool _disposed = false;
  bool _pollingInFlight = false;
  bool _refreshingToken = false;
  bool _hadPriorConnection = false;
  int _reconnectAttempt = 0;
  String? _lastServerTime;
  RealtimeConnectionStatus _status = RealtimeConnectionStatus.disconnected;

  /// Whether live sync is enabled (false in fake-API / offline test mode).
  bool get isEnabled => _enabled;

  /// Broadcast stream of incoming real-time events.
  Stream<RealtimeEvent> get events => _eventsController.stream;

  /// Broadcast stream of connection status transitions.
  Stream<RealtimeConnectionStatus> get statusStream => _statusController.stream;

  RealtimeConnectionStatus get status => _status;

  bool get isConnected => _status == RealtimeConnectionStatus.connected;

  /// Exposed for tests & local cross-screen sync.
  void emitEvent(RealtimeEvent event) {
    if (_disposed || _eventsController.isClosed) return;
    _eventsController.add(event);
  }

  /// Starts maintaining a single WebSocket connection for the signed-in member.
  Future<void> start() async {
    if (!_enabled || _disposed) return;
    if (_active &&
        (_status == RealtimeConnectionStatus.connected ||
            _status == RealtimeConnectionStatus.connecting)) {
      return;
    }
    _active = true;
    _reconnectAttempt = 0;
    await _connect();
  }

  /// Stops the WebSocket connection, reconnect timers, and fallback polling.
  Future<void> stop() async {
    _active = false;
    _reconnectAttempt = 0;
    _hadPriorConnection = false;
    _lastServerTime = null;
    _cancelTimers();
    await _closeChannel();
    _setStatus(RealtimeConnectionStatus.disconnected);
  }

  /// Called when REST refreshes the JWT access token so the socket uses it.
  Future<void> onTokenRefreshed() async {
    if (!_enabled || _disposed || !_active) return;
    if (_status == RealtimeConnectionStatus.connected) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempt = 0;
    await _connect();
  }

  /// Called when the app returns to the foreground (`AppLifecycleState.resumed`).
  Future<void> onAppResumed() async {
    if (!_enabled || _disposed) return;
    if (!_active) {
      final token = await _store.readToken();
      if (token == null || token.trim().isEmpty) return;
      _active = true;
    }

    // Always catch up missed events from the background immediately.
    if (_lastServerTime != null) {
      unawaited(_pollUpdatesOnce(allowWhenConnected: true));
    }

    if (_status == RealtimeConnectionStatus.connected) {
      // Verify the existing socket is genuinely alive (not half-open).
      _sendPing(expectPong: true);
      return;
    }

    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempt = 0;
    await _connect();
  }

  /// Permanently releases resources.
  Future<void> dispose() async {
    _disposed = true;
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    await stop();
    await _eventsController.close();
    await _statusController.close();
  }

  Future<void> _connect() async {
    if (!_active || _disposed) return;

    String? token;
    try {
      token = await _store.readToken();
    } catch (_) {
      _setStatus(RealtimeConnectionStatus.disconnected);
      return;
    }
    if (token == null || token.trim().isEmpty) {
      _setStatus(RealtimeConnectionStatus.disconnected);
      return;
    }

    await _closeChannel();
    _setStatus(RealtimeConnectionStatus.connecting);
    // Keep fallback polling running while waiting for handshake confirmation.
    _startFallbackPolling();

    final base = _baseUrlOverride ?? Env.baseUrl;
    final uri = buildRealtimeWsUri(base, token);

    try {
      final channel = _channelFactory(uri);
      _channel = channel;
      _channelSub = channel.stream.listen(
        _handleRawMessage,
        onError: (_) => _handleDisconnect(closeCode: channel.closeCode),
        onDone: () => _handleDisconnect(closeCode: channel.closeCode),
        cancelOnError: false,
      );
      // Guard against async handshake rejections on mobile platforms.
      unawaited(
        channel.ready.catchError((Object _) {
          if (_channel == channel) {
            _handleDisconnect(closeCode: channel.closeCode);
          }
        }),
      );
    } catch (_) {
      _handleDisconnect();
    }
  }

  void _handleRawMessage(dynamic raw) {
    if (_disposed) return;
    Map<String, dynamic>? decoded;
    if (raw is String) {
      try {
        final obj = jsonDecode(raw);
        if (obj is Map<String, dynamic>) {
          decoded = obj;
        } else if (obj is Map) {
          decoded = Map<String, dynamic>.from(obj);
        }
      } catch (_) {
        return;
      }
    } else if (raw is Map) {
      decoded = Map<String, dynamic>.from(raw);
    }
    if (decoded == null) return;

    final event = RealtimeEvent.fromJson(decoded);
    if (event.type.isEmpty) return;

    if (event.type == RealtimeEventType.connectionEstablished) {
      // Preserve the PREVIOUS server timestamp BEFORE updating so catch-up
      // polling fetches every event missed while disconnected!
      final prevServerTime = _lastServerTime;
      final newServerTime = event.data['server_time']?.toString();
      if (newServerTime != null && newServerTime.isNotEmpty) {
        _lastServerTime = newServerTime;
      } else if (event.timestamp != null) {
        _lastServerTime = event.timestamp!.toUtc().toIso8601String();
      }

      final wasReconnect = _hadPriorConnection;
      _hadPriorConnection = true;
      _reconnectAttempt = 0;
      _setStatus(RealtimeConnectionStatus.connected);
      _stopFallbackPolling();
      _startPingTimer();

      if (wasReconnect && prevServerTime != null) {
        unawaited(
          _pollUpdatesOnce(
            allowWhenConnected: true,
            sinceOverride: prevServerTime,
          ),
        );
      }
      return;
    }

    if (event.type == RealtimeEventType.pong) {
      _pongWatchdogTimer?.cancel();
      _pongWatchdogTimer = null;
      final serverTime = event.data['server_time']?.toString();
      if (serverTime != null && serverTime.isNotEmpty) {
        _lastServerTime = serverTime;
      }
      return;
    }

    // Any real event confirms the socket is live and advances _lastServerTime.
    if (_status != RealtimeConnectionStatus.connected) {
      _hadPriorConnection = true;
      _reconnectAttempt = 0;
      _setStatus(RealtimeConnectionStatus.connected);
      _stopFallbackPolling();
      _startPingTimer();
    }
    if (event.timestamp != null) {
      _lastServerTime = event.timestamp!.toUtc().toIso8601String();
    }

    emitEvent(event);
  }

  void _handleDisconnect({int? closeCode}) {
    if (_disposed) return;
    _pingTimer?.cancel();
    _pingTimer = null;
    _pongWatchdogTimer?.cancel();
    _pongWatchdogTimer = null;
    _channelSub?.cancel();
    _channelSub = null;
    _channel = null;

    _setStatus(RealtimeConnectionStatus.disconnected);
    if (!_active) return;

    _startFallbackPolling();

    if (closeCode == 4401 && !_refreshingToken) {
      unawaited(_refreshTokenAndReconnect());
      return;
    }
    _scheduleReconnect();
  }

  Future<void> _refreshTokenAndReconnect() async {
    _refreshingToken = true;
    try {
      final refreshed = await _refreshAccessToken();
      if (!_active || _disposed) return;
      if (refreshed != null && refreshed.isNotEmpty) {
        _reconnectAttempt = 0;
        await _connect();
        return;
      }
    } finally {
      _refreshingToken = false;
    }
    _scheduleReconnect();
  }

  Future<String?> _refreshAccessToken() async {
    if (_tokenRefresher != null) {
      try {
        return await _tokenRefresher();
      } catch (_) {
        return null;
      }
    }
    final dio = _dio;
    if (dio == null) return null;
    final refreshToken = await _store.readRefreshToken();
    if (refreshToken == null || refreshToken.trim().isEmpty) return null;

    try {
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: dio.options.baseUrl,
          connectTimeout: dio.options.connectTimeout,
          receiveTimeout: dio.options.receiveTimeout,
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      )..httpClientAdapter = dio.httpClientAdapter;

      final res = await refreshDio.post<dynamic>(
        '/auth/token/refresh/',
        data: {'refresh': refreshToken},
      );
      final data = JsonParsers.asMap(res.data);
      final newAccess = JsonParsers.parseNullableString(
        data['access'] ?? data['token'],
        emptyAsNull: true,
      );
      final newRefresh = JsonParsers.parseNullableString(
        data['refresh'],
        emptyAsNull: true,
      );
      if (newAccess == null) return null;
      await _store.saveToken(newAccess);
      if (newRefresh != null) {
        await _store.saveRefreshToken(newRefresh);
      }
      return newAccess;
    } catch (_) {
      return null;
    }
  }

  void _scheduleReconnect() {
    if (!_active || _disposed) return;
    _reconnectTimer?.cancel();

    final minMs = initialBackoff.inMilliseconds;
    final maxMs =
        maxBackoff.inMilliseconds < minMs ? minMs : maxBackoff.inMilliseconds;
    final multiplier = 1 << _reconnectAttempt.clamp(0, 10);
    final delayMs = (minMs * multiplier).clamp(minMs, maxMs);
    _reconnectAttempt++;

    _reconnectTimer = Timer(Duration(milliseconds: delayMs), () {
      if (_active && !_disposed) {
        _connect();
      }
    });
  }

  void _startPingTimer() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(pingInterval, (_) => _sendPing(expectPong: true));
  }

  void _sendPing({bool expectPong = false}) {
    final ch = _channel;
    if (ch == null) return;
    try {
      ch.sink.add(jsonEncode({'type': 'ping'}));
      if (expectPong) {
        _pongWatchdogTimer?.cancel();
        _pongWatchdogTimer = Timer(pongTimeout, () {
          if (_channel == ch && _status == RealtimeConnectionStatus.connected) {
            _handleDisconnect();
          }
        });
      }
    } catch (_) {
      _handleDisconnect();
    }
  }

  void _startFallbackPolling() {
    if (!_active || _disposed || _fallbackTimer != null) return;
    _fallbackTimer = Timer.periodic(fallbackPollInterval, (_) {
      _pollUpdatesOnce();
    });
  }

  void _stopFallbackPolling() {
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
  }

  /// Executes one lightweight fallback poll (`GET /updates/?updated_since=...`)
  /// and fans out any changed records as [RealtimeEvent]s.
  Future<void> pollUpdatesOnce() => _pollUpdatesOnce();

  Future<void> _pollUpdatesOnce({
    bool allowWhenConnected = false,
    String? sinceOverride,
  }) async {
    if (!_active || _disposed || _pollingInFlight) return;
    if (isConnected && !allowWhenConnected) return;
    _pollingInFlight = true;
    try {
      final payload = await _fetchUpdates(sinceOverride ?? _lastServerTime);
      if (payload == null) return;

      final serverTime = payload['server_time']?.toString();
      if (serverTime != null && serverTime.isNotEmpty) {
        _lastServerTime = serverTime;
      }

      final unreadCount = payload['unread_notifications'];
      final balanceSnapshot = payload['balance'] is Map
          ? Map<String, dynamic>.from(payload['balance'] as Map)
          : null;

      final savings = payload['savings'];
      if (savings is List) {
        for (final item in savings) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            if (balanceSnapshot != null && !map.containsKey('balance')) {
              map['balance'] = balanceSnapshot;
            }
            emitEvent(
              RealtimeEvent(
                type: RealtimeEventType.savingCreated,
                data: map,
              ),
            );
          }
        }
      }

      final withdrawals = payload['withdrawals'];
      if (withdrawals is List) {
        for (final item in withdrawals) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            if (balanceSnapshot != null && !map.containsKey('balance')) {
              map['balance'] = balanceSnapshot;
            }
            emitEvent(
              RealtimeEvent(
                type: RealtimeEventType.withdrawalCreated,
                data: map,
              ),
            );
          }
        }
      }

      final notifications = payload['notifications'];
      if (notifications is List) {
        for (final item in notifications) {
          if (item is Map) {
            final map = Map<String, dynamic>.from(item);
            if (unreadCount is int) {
              map['unread_count'] = unreadCount;
            }
            emitEvent(
              RealtimeEvent(
                type: RealtimeEventType.notificationCreated,
                data: map,
              ),
            );
          }
        }
      }

      final messages = payload['messages'];
      if (messages is List) {
        for (final item in messages) {
          if (item is Map) {
            emitEvent(
              RealtimeEvent(
                type: RealtimeEventType.chatMessageCreated,
                data: Map<String, dynamic>.from(item),
              ),
            );
          }
        }
      }

      final targets = payload['targets'];
      if (targets is List) {
        for (final item in targets) {
          if (item is Map) {
            emitEvent(
              RealtimeEvent(
                type: RealtimeEventType.targetUpdated,
                data: Map<String, dynamic>.from(item),
              ),
            );
          }
        }
      }
    } catch (_) {
      // Fallback poll failures are silently ignored; next tick retries.
    } finally {
      _pollingInFlight = false;
    }
  }

  Future<Map<String, dynamic>?> _fetchUpdates(String? updatedSince) async {
    if (_fallbackFetcher != null) {
      return _fallbackFetcher(updatedSince);
    }
    final dio = _dio;
    if (dio == null) return null;

    final query = <String, dynamic>{};
    if (updatedSince != null && updatedSince.isNotEmpty) {
      query['updated_since'] = updatedSince;
    }
    final response = await dio.get<dynamic>(
      '/updates/',
      queryParameters: query.isEmpty ? null : query,
    );
    final data = response.data;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return null;
  }

  Future<void> _closeChannel() async {
    final sub = _channelSub;
    _channelSub = null;
    await sub?.cancel();
    final ch = _channel;
    _channel = null;
    try {
      await ch?.sink.close();
    } catch (_) {}
  }

  void _cancelTimers() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
    _pingTimer?.cancel();
    _pingTimer = null;
    _pongWatchdogTimer?.cancel();
    _pongWatchdogTimer = null;
  }

  void _setStatus(RealtimeConnectionStatus next) {
    if (_status == next) return;
    _status = next;
    if (!_disposed && !_statusController.isClosed) {
      _statusController.add(next);
    }
  }
}
