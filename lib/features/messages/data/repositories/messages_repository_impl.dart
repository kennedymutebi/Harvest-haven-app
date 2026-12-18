import 'package:dartz/dartz.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/error/guard.dart';
import 'package:harvest_haven_mobile/features/messages/data/datasources/messages_remote_datasource.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/domain/repositories/messages_repository.dart';

class MessagesRepositoryImpl implements MessagesRepository {
  MessagesRepositoryImpl({required MessagesRemoteDataSource remote})
      : _remote = remote;

  final MessagesRemoteDataSource _remote;

  @override
  Future<Either<Failure, ChatThread>> getMessages() =>
      _guarded(() => _remote.getMessages());

  @override
  Future<Either<Failure, ChatMessage>> sendMessage(String text) =>
      _guarded(() => _remote.sendMessage(text));

  @override
  Future<Either<Failure, Unit>> markRepliesRead() => _guarded<Unit>(() async {
        await _remote.markRepliesRead();
        return unit;
      });

  Future<Either<Failure, T>> _guarded<T>(Future<T> Function() call) async {
    try {
      return await guardCall<T>(call);
    } on UnimplementedError catch (e) {
      return Left(
        ServerFailure(
          e.message ?? 'Messages API endpoint is not yet configured.',
        ),
      );
    }
  }
}
