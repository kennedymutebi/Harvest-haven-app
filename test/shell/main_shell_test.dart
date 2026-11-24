import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/shell/main_shell.dart';

void main() {
  Future<void> pumpShell(WidgetTester tester) => tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const MainShell(
            pages: [
              Text('Home page'),
              Text('Target page'),
              Text('Message page'),
              Text('Setting page'),
            ],
          ),
        ),
      );

  testWidgets('starts on the Home tab with its label shown', (tester) async {
    await pumpShell(tester);

    expect(find.text('Home page'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('tapping a tab shows its page and label', (tester) async {
    await pumpShell(tester);

    await tester.tap(find.byIcon(Icons.add_task_rounded));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Target page'), findsOneWidget);
    expect(find.text('Target'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Setting page'), findsOneWidget);
    expect(find.text('Setting'), findsOneWidget);
  });
}
