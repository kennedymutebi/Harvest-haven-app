import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/domain/repositories/messages_repository.dart';

class GetMessages {
  GetMessages(this._repository);
  final MessagesRepository _repository;

  Future<Either<Failure, ChatThread>> call() => _repository.getMessages();
}
