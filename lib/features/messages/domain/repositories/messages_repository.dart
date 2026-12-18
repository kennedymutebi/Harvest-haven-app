import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';

abstract class MessagesRepository {
  Future<Either<Failure, ChatThread>> getMessages();
  Future<Either<Failure, ChatMessage>> sendMessage(String text);
  Future<Either<Failure, Unit>> markRepliesRead();
}
