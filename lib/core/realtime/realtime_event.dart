import 'package:equatable/equatable.dart';

/// Event types emitted by the backend WebSocket consumer and fallback poller.
class RealtimeEventType {
  RealtimeEventType._();

  static const String connectionEstablished = 'connection_established';
  static const String pong = 'pong';
  static const String savingCreated = 'saving_created';
  static const String savingUpdated = 'saving_updated';
  static const String savingDeleted = 'saving_deleted';
  static const String withdrawalCreated = 'withdrawal_created';
  static const String notificationCreated = 'notification_created';
  static const String notificationRead = 'notification_read';
  static const String chatMessageCreated = 'chat_message_created';
  static const String chatMessagesRead = 'chat_messages_read';
  static const String targetCreated = 'target_created';
  static const String targetUpdated = 'target_updated';
  static const String targetDeleted = 'target_deleted';
  static const String targetContributed = 'target_contributed';
  static const String cycleUpdated = 'cycle_updated';
}

/// A small real-time event pushed over WebSocket (or synthesized by fallback polling).
class RealtimeEvent extends Equatable {
  const RealtimeEvent({
    required this.type,
    required this.data,
    this.timestamp,
  });

  factory RealtimeEvent.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final dataMap = rawData is Map<String, dynamic>
        ? rawData
        : rawData is Map
            ? Map<String, dynamic>.from(rawData)
            : <String, dynamic>{};
    final rawTs = json['timestamp'];
    return RealtimeEvent(
      type: (json['type'] ?? '').toString(),
      data: dataMap,
      timestamp: rawTs is String ? DateTime.tryParse(rawTs) : null,
    );
  }

  final String type;
  final Map<String, dynamic> data;
  final DateTime? timestamp;

  @override
  List<Object?> get props => [type, data, timestamp];
}
