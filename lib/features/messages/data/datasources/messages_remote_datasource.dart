import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/features/messages/data/models/chat_message_model.dart';

abstract class MessagesRemoteDataSource {
  Future<ChatThreadModel> getMessages();
  Future<ChatMessageModel> sendMessage(String text);
}

/// Real API datasource placeholder for Support Chat ("Talk to us").
///
/// PENDING BACKEND ENDPOINTS: Do not invent Django URLs. Once backend
/// contracts are confirmed, wrap `_dio.get` / `_dio.post` with `apiCall` and
/// parse via `ChatThreadModel.fromJson` / `ChatMessageModel.fromJson`.
class MessagesRemoteDataSourceImpl implements MessagesRemoteDataSource {
  MessagesRemoteDataSourceImpl(this._dio);

  // Retained so switching to real Dio requests is a direct drop-in change.
  // ignore: unused_field
  final Dio _dio;

  @override
  Future<ChatThreadModel> getMessages() {
    throw UnimplementedError(
      'Messages list API endpoint is not yet configured.',
    );
  }

  @override
  Future<ChatMessageModel> sendMessage(String text) {
    throw UnimplementedError(
      'Send message API endpoint is not yet configured.',
    );
  }
}
