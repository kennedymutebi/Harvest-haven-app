import 'dart:async';
import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/network/auth_session_events.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_event.dart';
import 'package:harvest_haven_mobile/core/realtime/realtime_service.dart';
import 'package:harvest_haven_mobile/core/storage/secure_storage.dart';
import 'package:harvest_haven_mobile/core/utils/view_status.dart';
import 'package:harvest_haven_mobile/core/widgets/live_status_badge.dart';
import 'package:harvest_haven_mobile/features/home/presentation/bloc/home_cubit.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:harvest_haven_mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:harvest_haven_mobile/features/notifications/presentation/bloc/notifications_bloc.dart';
import 'package:harvest_haven_mobile/features/savings/domain/entities/saving_entry.dart';
import 'package:harvest_haven_mobile/features/savings/presentation/bloc/savings_bloc.dart';
import 'package:harvest_haven_mobile/features/targets/domain/entities/savings_target.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/bloc/targets_bloc.dart';
import 'package:harvest_haven_mobile/features/transactions/domain/entities/transaction_entry.dart';
import 'package:harvest_haven_mobile/features/transactions/presentation/bloc/transactions_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';

class _FakeWebSocketSink implements WebSocketSink {
  final List<dynamic> sent = [];
  bool closed = false;

  @override
  void add(dynamic data) => sent.add(data);

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<dynamic> addStream(Stream<dynamic> stream) => stream.drain();

  @override
  Future<dynamic> close([int? closeCode, String? closeReason]) async {
    closed = true;
  }

  @override
  Future<dynamic> get done => Future.value();
}

class _FakeWebSocketChannel with StreamChannelMixin<dynamic> implements WebSocketChannel {
  _FakeWebSocketChannel()
      : incoming = StreamController<dynamic>.broadcast(),
        _sink = _FakeWebSocketSink();

  final StreamController<dynamic> incoming;
  final _FakeWebSocketSink _sink;

  int? _closeCode;

  @override
  int? get closeCode => _closeCode;

  @override
  String? get closeReason => null;

  @override
  String? get protocol => null;

  @override
  Future<void> get ready => Future.value();

  @override
  WebSocketSink get sink => _sink;

  @override
  Stream<dynamic> get stream => incoming.stream;

  Future<void> drop({int? closeCode}) async {
    _closeCode = closeCode;
    await incoming.close();
  }
}

class _FakeSecureStore extends SecureStore {
  _FakeSecureStore(this.token);
  String? token;

  @override
  Future<String?> readToken() async => token;
}

void main() {
  group('buildRealtimeWsUri', () {
    test('maps http and https API URLs to /ws/realtime/ with token query', () {
      expect(
        buildRealtimeWsUri('http://10.0.2.2:8000/api/mobile', 'jwt-123').toString(),
        'ws://10.0.2.2:8000/ws/realtime/?token=jwt-123',
      );
      expect(
        buildRealtimeWsUri('https://sacco.example.com/api/mobile/', 'abc').toString(),
        'wss://sacco.example.com/ws/realtime/?token=abc',
      );
    });
  });

  group('RealtimeService', () {
    test('connects once, dispatches events, reconnects on drop and onAppResumed', () async {
      final channels = <_FakeWebSocketChannel>[];
      final uris = <Uri>[];
      final store = _FakeSecureStore('token-abc');

      final service = RealtimeService(
        store: store,
        baseUrl: 'http://10.0.2.2:8000/api/mobile',
        enabled: true,
        initialBackoff: const Duration(milliseconds: 40),
        maxBackoff: const Duration(milliseconds: 200),
        fallbackPollInterval: const Duration(seconds: 30),
        pingInterval: const Duration(seconds: 60),
        channelFactory: (uri) {
          uris.add(uri);
          final ch = _FakeWebSocketChannel();
          channels.add(ch);
          return ch;
        },
      );

      final received = <RealtimeEvent>[];
      final sub = service.events.listen(received.add);

      await service.start();
      // Calling start() again while connecting must keep ONE connection open
      await service.start();
      expect(channels.length, 1);
      expect(uris.single.path, '/ws/realtime/');
      expect(uris.single.queryParameters['token'], 'token-abc');
      expect(service.status, RealtimeConnectionStatus.connecting);

      channels.first.incoming.add(jsonEncode({
        'type': 'connection_established',
        'data': {'server_time': '2026-12-16T12:00:00+00:00'},
      }));
      channels.first.incoming.add(jsonEncode({
        'type': 'saving_created',
        'data': {'id': '77', 'amount': 25000},
      }));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(service.isConnected, isTrue);
      expect(received.length, 1);
      expect(received.single.type, RealtimeEventType.savingCreated);
      expect(received.single.data['id'], '77');

      // Drop socket -> triggers auto-reconnect; handshake completes on connection_established
      await channels.first.drop();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(channels.length, greaterThanOrEqualTo(2));
      channels.last.incoming.add(jsonEncode({
        'type': 'connection_established',
        'data': {'server_time': '2026-12-16T12:01:00+00:00'},
      }));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(service.isConnected, isTrue);

      // Drop again and call onAppResumed() -> reconnects immediately
      final countBeforeResume = channels.length;
      await channels.last.drop();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(service.isConnected, isFalse);
      await service.onAppResumed();
      expect(channels.length, countBeforeResume + 1);
      channels.last.incoming.add(jsonEncode({
        'type': 'connection_established',
        'data': {'server_time': '2026-12-16T12:02:00+00:00'},
      }));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(service.isConnected, isTrue);

      await sub.cancel();
      await service.dispose();
    });

    test('default fallback poll is 25s, reconnect catch-up preserves previous server_time, and 4401 refreshes token', () async {
      final queriedSince = <String?>[];
      final seenTokens = <String?>[];
      final channels = <_FakeWebSocketChannel>[];
      final store = _FakeSecureStore('expired-token');
      final sessionEvents = AuthSessionEvents();

      final service = RealtimeService(
        store: store,
        baseUrl: 'http://10.0.2.2:8000/api/mobile',
        enabled: true,
        sessionEvents: sessionEvents,
        initialBackoff: const Duration(milliseconds: 50),
        maxBackoff: const Duration(milliseconds: 200),
        pingInterval: const Duration(seconds: 60),
        tokenRefresher: () async {
          store.token = 'fresh-token';
          return 'fresh-token';
        },
        channelFactory: (uri) {
          seenTokens.add(uri.queryParameters['token']);
          final ch = _FakeWebSocketChannel();
          channels.add(ch);
          return ch;
        },
        fallbackFetcher: (since) async {
          queriedSince.add(since);
          return {
            'server_time': '2026-12-16T12:10:00+00:00',
            'unread_notifications': 0,
            'has_changes': false,
            'savings': [],
            'withdrawals': [],
            'notifications': [],
            'messages': [],
            'targets': [],
          };
        },
      );

      expect(service.fallbackPollInterval, const Duration(seconds: 25));

      await service.start();
      channels.first.incoming.add(jsonEncode({
        'type': 'connection_established',
        'data': {'server_time': '2026-12-16T12:00:00+00:00'},
      }));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(seenTokens.first, 'expired-token');

      // Server closes with 4401 (expired JWT) -> refreshes token and reconnects immediately
      await channels.first.drop(closeCode: 4401);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(seenTokens.length, 2);
      expect(seenTokens.last, 'fresh-token');

      // Reconnect handshake must catch up using PREVIOUS server_time (12:00:00), not 12:05:00!
      channels.last.incoming.add(jsonEncode({
        'type': 'connection_established',
        'data': {'server_time': '2026-12-16T12:05:00+00:00'},
      }));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(queriedSince, contains('2026-12-16T12:00:00+00:00'));

      await service.dispose();
      sessionEvents.dispose();
    });

    testWidgets('LiveStatusBadge updates between Sync, Live, and Offline', (tester) async {
      final channels = <_FakeWebSocketChannel>[];
      final store = _FakeSecureStore('tok-badge');
      final service = RealtimeService(
        store: store,
        baseUrl: 'http://10.0.2.2:8000/api/mobile',
        enabled: true,
        initialBackoff: const Duration(seconds: 60),
        fallbackPollInterval: const Duration(seconds: 60),
        channelFactory: (_) {
          final ch = _FakeWebSocketChannel();
          channels.add(ch);
          return ch;
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: LiveStatusBadge(realtimeService: service)),
        ),
      );
      expect(find.text('Offline'), findsOneWidget);

      await service.start();
      await tester.pump();
      expect(find.text('Sync'), findsOneWidget);

      channels.first.incoming.add(jsonEncode({
        'type': 'connection_established',
        'data': {'server_time': '2026-12-16T12:00:00+00:00'},
      }));
      await tester.pump();
      await tester.pump();
      expect(find.text('Live'), findsOneWidget);

      await channels.first.drop();
      await tester.pump();
      await tester.pump();
      expect(find.text('Offline'), findsOneWidget);

      await service.dispose();
    });

    test('fallback polling uses updated_since when socket is disconnected', () async {
      final queriedSince = <String?>[];
      final store = _FakeSecureStore('token-poll');

      final service = RealtimeService(
        store: store,
        baseUrl: 'http://10.0.2.2:8000/api/mobile',
        enabled: true,
        initialBackoff: const Duration(seconds: 60),
        fallbackPollInterval: const Duration(seconds: 60),
        channelFactory: (_) => throw StateError('Socket offline'),
        fallbackFetcher: (since) async {
          queriedSince.add(since);
          return {
            'server_time': '2026-12-16T12:05:00+00:00',
            'unread_notifications': 4,
            'has_changes': true,
            'savings': [
              {'id': '91', 'amount': 15000, 'date': '2026-12-16'},
            ],
            'withdrawals': [],
            'notifications': [
              {
                'id': 'n1',
                'category': 'saving',
                'title': 'Saving Recorded',
                'body': 'UGX 15,000 recorded.',
                'date_label': 'Today',
                'is_read': false,
              }
            ],
            'messages': [
              {
                'id': 'm1',
                'text': 'Hello member',
                'sender_role': 'admin',
                'date_label': 'Today',
              }
            ],
            'targets': [],
          };
        },
      );

      final received = <RealtimeEvent>[];
      final sub = service.events.listen(received.add);

      await service.start();
      expect(service.isConnected, isFalse);

      await service.pollUpdatesOnce();
      await service.pollUpdatesOnce();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(queriedSince.first, isNull);
      expect(queriedSince[1], '2026-12-16T12:05:00+00:00');
      expect(
        received.map((e) => e.type).toSet(),
        containsAll([
          RealtimeEventType.savingCreated,
          RealtimeEventType.notificationCreated,
          RealtimeEventType.chatMessageCreated,
        ]),
      );

      await sub.cancel();
      await service.dispose();
    });

    test('default fallback poll is 25s, reconnect catch-up preserves previous server_time, and 4401 refreshes token', () async {
      final queriedSince = <String?>[];
      final seenTokens = <String?>[];
      final channels = <_FakeWebSocketChannel>[];
      final store = _FakeSecureStore('expired-token');
      final sessionEvents = AuthSessionEvents();

      final service = RealtimeService(
        store: store,
        baseUrl: 'http://10.0.2.2:8000/api/mobile',
        enabled: true,
        sessionEvents: sessionEvents,
        initialBackoff: const Duration(milliseconds: 50),
        maxBackoff: const Duration(milliseconds: 200),
        pingInterval: const Duration(seconds: 60),
        tokenRefresher: () async {
          store.token = 'fresh-token';
          return 'fresh-token';
        },
        channelFactory: (uri) {
          seenTokens.add(uri.queryParameters['token']);
          final ch = _FakeWebSocketChannel();
          channels.add(ch);
          return ch;
        },
        fallbackFetcher: (since) async {
          queriedSince.add(since);
          return {
            'server_time': '2026-12-16T12:10:00+00:00',
            'unread_notifications': 0,
            'has_changes': false,
            'savings': [],
            'withdrawals': [],
            'notifications': [],
            'messages': [],
            'targets': [],
          };
        },
      );

      expect(service.fallbackPollInterval, const Duration(seconds: 25));

      await service.start();
      channels.first.incoming.add(jsonEncode({
        'type': 'connection_established',
        'data': {'server_time': '2026-12-16T12:00:00+00:00'},
      }));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(seenTokens.first, 'expired-token');

      // Server closes with 4401 (expired JWT) -> refreshes token and reconnects immediately
      await channels.first.drop(closeCode: 4401);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(seenTokens.length, 2);
      expect(seenTokens.last, 'fresh-token');

      // Reconnect handshake must catch up using PREVIOUS server_time (12:00:00), not 12:05:00!
      channels.last.incoming.add(jsonEncode({
        'type': 'connection_established',
        'data': {'server_time': '2026-12-16T12:05:00+00:00'},
      }));
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(queriedSince, contains('2026-12-16T12:00:00+00:00'));

      await service.dispose();
      sessionEvents.dispose();
    });

    testWidgets('LiveStatusBadge updates between Sync, Live, and Offline', (tester) async {
      final channels = <_FakeWebSocketChannel>[];
      final store = _FakeSecureStore('tok-badge');
      final service = RealtimeService(
        store: store,
        baseUrl: 'http://10.0.2.2:8000/api/mobile',
        enabled: true,
        initialBackoff: const Duration(seconds: 60),
        fallbackPollInterval: const Duration(seconds: 60),
        channelFactory: (_) {
          final ch = _FakeWebSocketChannel();
          channels.add(ch);
          return ch;
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: LiveStatusBadge(realtimeService: service)),
        ),
      );
      expect(find.text('Offline'), findsOneWidget);

      await service.start();
      await tester.pump();
      expect(find.text('Sync'), findsOneWidget);

      channels.first.incoming.add(jsonEncode({
        'type': 'connection_established',
        'data': {'server_time': '2026-12-16T12:00:00+00:00'},
      }));
      await tester.pump();
      await tester.pump();
      expect(find.text('Live'), findsOneWidget);

      await channels.first.drop();
      await tester.pump();
      await tester.pump();
      expect(find.text('Offline'), findsOneWidget);

      await service.dispose();
    });
  });

  group('Incremental BLoC/Cubit live updates without full screen reload', () {
    late RealtimeService realtime;

    setUp(() {
      realtime = RealtimeService(
        store: _FakeSecureStore('tok'),
        enabled: false,
      );
    });

    tearDown(() async {
      await realtime.dispose();
    });

    test('HomeCubit updates balance and badge in place without flashing loading', () async {
      final mockGetDashboard = MockGetDashboard();
      when(() => mockGetDashboard()).thenAnswer(
        (_) async => const Right(sampleDashboard),
      );
      final cubit = HomeCubit(
        getDashboard: mockGetDashboard,
        realtimeService: realtime,
      );
      await cubit.load();

      final observedStatuses = <ViewStatus>[];
      final sub = cubit.stream.listen((s) => observedStatuses.add(s.status));

      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.notificationCreated,
          data: {'id': '99', 'unread_count': 7},
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(cubit.state.summary?.unreadNotifications, 7);
      expect(observedStatuses, isNot(contains(ViewStatus.loading)));

      // Now simulate an incoming deposit event updating live balance
      final refreshedAfterDeposit = sampleDashboard.copyWith(
        totalBalance: sampleDashboard.totalBalance + 50000,
        thisMonth: sampleDashboard.thisMonth + 50000,
        deposits: sampleDashboard.deposits + 50000,
        receivedToday: sampleDashboard.receivedToday + 50000,
      );
      when(() => mockGetDashboard()).thenAnswer(
        (_) async => Right(refreshedAfterDeposit),
      );

      realtime.emitEvent(
        RealtimeEvent(
          type: RealtimeEventType.savingCreated,
          data: {
            'id': '202',
            'amount': 50000,
            'balance': {
              'total_balance': refreshedAfterDeposit.totalBalance,
              'this_month': refreshedAfterDeposit.thisMonth,
              'brought_forward': sampleDashboard.lastMonth,
            },
          },
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(cubit.state.summary?.totalBalance, refreshedAfterDeposit.totalBalance);
      expect(cubit.state.summary?.receivedToday, refreshedAfterDeposit.receivedToday);
      expect(observedStatuses, isNot(contains(ViewStatus.loading)));

      await sub.cancel();
      await cubit.close();
    });

    test('TransactionsBloc prepends incoming deposit and withdrawal live without loading flash', () async {
      final mockGetTx = MockGetTransactions();
      final mockGetHistory = MockGetHistory();
      when(() => mockGetTx()).thenAnswer(
        (_) async => const Right(
          TransactionReport(entries: [], unreadNotifications: 0),
        ),
      );

      final bloc = TransactionsBloc(
        getTransactions: mockGetTx,
        getHistory: mockGetHistory,
        realtimeService: realtime,
      );
      bloc.add(const TransactionsRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.savingCreated,
          data: {'id': '301', 'amount': 25000},
        ),
      );
      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.withdrawalCreated,
          data: {'id': '401', 'amount': 10000},
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(bloc.state.report?.entries.length, 2);
      expect(bloc.state.report?.entries.first.type, TransactionType.withdrawal);
      expect(bloc.state.report?.entries.first.amount, 10000);
      expect(bloc.state.report?.entries.last.type, TransactionType.deposit);
      expect(bloc.state.report?.entries.last.amount, 25000);
      await bloc.close();
    });

    test('MessagesBloc appends incoming admin reply in place', () async {
      final mockGet = MockGetMessages();
      final mockSend = MockSendMessage();
      when(() => mockGet()).thenAnswer(
        (_) async => const Right(
          ChatThread(
            messages: [
              ChatMessage(id: '1', text: 'Hi', isFromMe: true, dateLabel: 'Today'),
            ],
            unreadNotifications: 1,
          ),
        ),
      );

      final bloc = MessagesBloc(
        getMessages: mockGet,
        sendMessage: mockSend,
        realtimeService: realtime,
      );
      bloc.add(const MessagesRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.chatMessageCreated,
          data: {
            'id': '2',
            'text': 'Hello back!',
            'sender_role': 'admin',
            'date_label': 'Today',
          },
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.messages.length, 2);
      expect(bloc.state.messages.last.text, 'Hello back!');
      expect(bloc.state.messages.last.isFromMe, isFalse);
      await bloc.close();
    });

    test('NotificationsBloc prepends incoming notification and updates read status', () async {
      final mockGet = MockGetNotifications();
      when(() => mockGet()).thenAnswer((_) async => const Right(<AppNotification>[]));
      final bloc = NotificationsBloc(
        getNotifications: mockGet,
        realtimeService: realtime,
      );
      bloc.add(const NotificationsRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.notificationCreated,
          data: {
            'id': '50',
            'category': 'saving',
            'title': 'Saving Recorded',
            'body': 'UGX 10,000 recorded.',
            'date_label': 'Today',
            'is_read': false,
          },
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.items?.length, 1);
      expect(bloc.state.unreadCount, 1);

      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.notificationRead,
          data: {'id': '50', 'unread_count': 0},
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.unreadCount, 0);
      await bloc.close();
    });

    test('SavingsBloc prepends new saving entry and updates totalAmount in place', () async {
      final mockGetSavings = MockGetSavings();
      final mockGetWithdrawals = MockGetWithdrawals();
      when(() => mockGetSavings()).thenAnswer(
        (_) async => Right(
          SavingsLedger(
            totalAmount: 10000,
            entries: [
              SavingEntry(id: '1', date: DateTime(2026, 12, 1), amount: 10000),
            ],
            unreadNotifications: 0,
          ),
        ),
      );

      final bloc = SavingsBloc(
        getSavings: mockGetSavings,
        getWithdrawals: mockGetWithdrawals,
        realtimeService: realtime,
      );
      bloc.add(const SavingsRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.savingCreated,
          data: {'id': '2', 'amount': 5000, 'date': '2026-12-16'},
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.ledger?.totalAmount, 15000);
      expect(bloc.state.ledger?.entries.length, 2);
      expect(bloc.state.ledger?.entries.first.id, '2');
      await bloc.close();
    });

    test('TargetsBloc upserts and deletes targets in place', () async {
      final mockGet = MockGetTargets();
      final mockCreate = MockCreateTarget();
      final mockDraft = MockSaveTargetDraft();
      when(() => mockGet()).thenAnswer(
        (_) async => const Right(TargetsOverview(targets: [], unreadNotifications: 0)),
      );

      final bloc = TargetsBloc(
        getTargets: mockGet,
        createTarget: mockCreate,
        saveTargetDraft: mockDraft,
        realtimeService: realtime,
      );
      bloc.add(const TargetsRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.targetCreated,
          data: {
            'id': 't1',
            'name': 'School Fees',
            'saved_amount': 20000,
            'target_amount': 100000,
            'category': 'education',
            'is_priority': true,
            'is_draft': false,
          },
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.overview?.targets.length, 1);
      expect(bloc.state.overview?.targets.first.name, 'School Fees');

      realtime.emitEvent(
        const RealtimeEvent(
          type: RealtimeEventType.targetDeleted,
          data: {'id': 't1'},
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.overview?.targets, isEmpty);
      await bloc.close();
    });
  });
}
