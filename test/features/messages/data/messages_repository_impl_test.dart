import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/exceptions.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/messages/data/models/chat_message_model.dart';
import 'package:harvest_haven_mobile/features/messages/data/repositories/messages_repository_impl.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/mocks.dart';

void main() {
  late MockMessagesRemoteDataSource remote;
  late MessagesRepositoryImpl repo;

  const sentModel = ChatMessageModel(
    id: 'm-1',
    text: 'Thanks!',
    isFromMe: true,
    dateLabel: 'Today',
  );
  const threadModel = ChatThreadModel(
    unreadNotifications: 3,
    messages: [sentModel],
  );

  setUp(() {
    remote = MockMessagesRemoteDataSource();
    repo = MessagesRepositoryImpl(remote: remote);
  });

  test('getMessages returns thread on success', () async {
    when(() => remote.getMessages()).thenAnswer((_) async => threadModel);

    final result = await repo.getMessages();

    expect(result, const Right<Failure, ChatThread>(threadModel));
  });

  test('getMessages maps UnimplementedError to ServerFailure', () async {
    when(() => remote.getMessages())
        .thenThrow(UnimplementedError('pending messages endpoint'));

    final result = await repo.getMessages();

    expect(
      result,
      const Left<Failure, ChatThread>(
        ServerFailure('pending messages endpoint'),
      ),
    );
  });

  test('sendMessage returns sent message on success', () async {
    when(() => remote.sendMessage('Thanks!'))
        .thenAnswer((_) async => sentModel);

    final result = await repo.sendMessage('Thanks!');

    expect(result, const Right<Failure, ChatMessage>(sentModel));
  });

  test('sendMessage maps NetworkException to NetworkFailure', () async {
    when(() => remote.sendMessage('Thanks!'))
        .thenThrow(const NetworkException());

    final result = await repo.sendMessage('Thanks!');

    expect(result, const Left<Failure, ChatMessage>(NetworkFailure()));
  });
}
