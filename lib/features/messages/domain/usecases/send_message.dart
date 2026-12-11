import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/utils/validators.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/domain/repositories/messages_repository.dart';

class SendMessage {
  SendMessage(this._repository);
  final MessagesRepository _repository;

  Future<Either<Failure, ChatMessage>> call(String text) async {
    final error = Validators.required(text, 'Type a message to send');
    if (error != null) return Left(ValidationFailure(error));
    return _repository.sendMessage(text.trim());
  }
}
