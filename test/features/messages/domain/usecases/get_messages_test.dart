import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/domain/usecases/get_messages.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockMessagesRepository repo;
  late GetMessages usecase;

  const thread = ChatThread(messages: []);

  setUp(() {
    repo = MockMessagesRepository();
    usecase = GetMessages(repo);
  });

  test('delegates to MessagesRepository.getMessages', () async {
    when(() => repo.getMessages()).thenAnswer((_) async => const Right(thread));

    final result = await usecase();

    expect(result, const Right<Failure, ChatThread>(thread));
    verify(() => repo.getMessages()).called(1);
  });
}
