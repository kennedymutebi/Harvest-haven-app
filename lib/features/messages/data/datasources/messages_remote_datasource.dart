import 'package:dio/dio.dart';
import 'package:harvest_haven_mobile/core/network/api_call.dart';
import 'package:harvest_haven_mobile/core/utils/json_parsers.dart';
import 'package:harvest_haven_mobile/features/messages/data/models/chat_message_model.dart';

abstract class MessagesRemoteDataSource {
  Future<ChatThreadModel> getMessages();
  Future<ChatMessageModel> sendMessage(String text);
  Future<void> markRepliesRead();
}

/// Real Django REST API calls for Support Chat under `/api/mobile`.
class MessagesRemoteDataSourceImpl implements MessagesRemoteDataSource {
  MessagesRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<ChatThreadModel> getMessages() => apiCall(() async {
        final res = await _dio.get<dynamic>('/messages/');
        return ChatThreadModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<ChatMessageModel> sendMessage(String text) => apiCall(() async {
        final res = await _dio.post<dynamic>(
          '/messages/',
          data: {'text': text},
        );
        return ChatMessageModel.fromJson(JsonParsers.asMap(res.data));
      });

  @override
  Future<void> markRepliesRead() => apiCall(() async {
        await _dio.post<dynamic>('/messages/read/');
      });
}
