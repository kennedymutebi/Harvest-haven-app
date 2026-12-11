import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/send_message.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockMessagesRepository repo;
  late SendMessage usecase;

  const sent = ChatMessage(
    id: 'm-9',
    text: 'Thanks!',
    isFromMe: true,
    dateLabel: 'Today',
  );

  setUp(() {
    repo = MockMessagesRepository();
    usecase = SendMessage(repo);
  });

  test('rejects blank message without calling repository', () async {
    final result = await usecase('   ');

    expect(
      result,
      const Left<Failure, ChatMessage>(
        ValidationFailure('Type a message to send'),
      ),
    );
    verifyNever(() => repo.sendMessage(any()));
  });

  test('trims text and delegates to repository', () async {
    when(() => repo.sendMessage('Thanks!'))
        .thenAnswer((_) async => const Right(sent));

    final result = await usecase('  Thanks!  ');

    expect(result, const Right<Failure, ChatMessage>(sent));
    verify(() => repo.sendMessage('Thanks!')).called(1);
  });
}
