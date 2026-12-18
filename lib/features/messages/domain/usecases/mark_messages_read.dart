import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/messages/domain/repositories/messages_repository.dart';

class MarkMessagesRead {
  MarkMessagesRead(this._repo);

  final MessagesRepository _repo;

  Future<Either<Failure, Unit>> call() => _repo.markRepliesRead();
}
