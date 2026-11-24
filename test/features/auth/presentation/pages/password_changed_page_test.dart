import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/features/auth/presentation/pages/password_changed_page.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester, VoidCallback onDone) async {
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: PasswordChangedPage(onDone: onDone),
    ));
  }

  testWidgets('shows the success texts', (tester) async {
    await pumpPage(tester, () {});

    expect(find.text('Change password successfully!'), findsOneWidget);
    expect(find.textContaining('use the new password'), findsOneWidget);
  });

  testWidgets('back arrow calls onDone', (tester) async {
    var done = false;
    await pumpPage(tester, () => done = true);

    await tester.tap(find.byIcon(Icons.chevron_left));

    expect(done, isTrue);
  });
}