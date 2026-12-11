import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/error/failures.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/core/widgets/error_view.dart';
import 'package:harvest_haven_mobile/features/messages/domain/entities/chat_message.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/bloc/messages_bloc.dart';
import 'package:harvest_haven_mobile/features/messages/presentation/pages/chat_page.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockGetMessages getMessages;
  late MockSendMessage sendMessage;

  const sampleThread = ChatThread(
    unreadNotifications: 3,
    messages: [
      ChatMessage(
        id: 'm-1',
        text: 'Account number: AMT001 Confirmed',
        isFromMe: false,
        dateLabel: '8/10/2018',
      ),
      ChatMessage(
        id: 'm-2',
        text: 'Yes',
        isFromMe: true,
        dateLabel: '8/10/2018',
      ),
    ],
  );

  setUp(() {
    getMessages = MockGetMessages();
    sendMessage = MockSendMessage();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    Size physicalSize = const Size(1290, 2796),
    double bottomInset = 0,
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final bloc = MessagesBloc(
      getMessages: getMessages,
      sendMessage: sendMessage,
    );
    addTearDown(bloc.close);
    bloc.add(const MessagesRequested());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(physicalSize.width / 3, physicalSize.height / 3),
            viewInsets: EdgeInsets.only(bottom: bottomInset),
          ),
          child: Scaffold(
            body: BlocProvider<MessagesBloc>.value(
              value: bloc,
              child: const ChatPage(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('renders chat history and sends a new message', (tester) async {
    when(() => getMessages())
        .thenAnswer((_) async => const Right(sampleThread));
    when(() => sendMessage('Thanks!')).thenAnswer(
      (_) async => const Right(
        ChatMessage(
          id: 'm-3',
          text: 'Thanks!',
          isFromMe: true,
          dateLabel: 'Today',
        ),
      ),
    );

    await pumpPage(tester);

    expect(find.text('Talk to us'), findsOneWidget);
    expect(find.text('8/10/2018'), findsOneWidget);
    expect(find.text('Yes'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('chat_message_input')),
      'Thanks!',
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('chat_send_button')));
    await tester.pumpAndSettle();

    expect(find.text('Thanks!'), findsOneWidget);
    verify(() => sendMessage('Thanks!')).called(1);
  });

  testWidgets('shows ErrorView on load failure and retries cleanly',
      (tester) async {
    when(() => getMessages())
        .thenAnswer((_) async => const Left(NetworkFailure()));
    await pumpPage(tester);

    expect(find.byType(ErrorView), findsOneWidget);
    when(() => getMessages())
        .thenAnswer((_) async => const Right(sampleThread));

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Yes'), findsOneWidget);
  });

  testWidgets(
      'renders cleanly on compact 360x640 Android viewport with keyboard open',
      (tester) async {
    when(() => getMessages())
        .thenAnswer((_) async => const Right(sampleThread));
    await pumpPage(
      tester,
      physicalSize: const Size(1080, 1920),
      bottomInset: 280,
    );

    expect(find.byKey(const Key('chat_message_input')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
