import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/features/onboarding/presentation/pages/onboarding_page.dart';

void main() {
  Widget wrap(VoidCallback onNext) => MaterialApp(
        theme: AppTheme.light,
        home: OnboardingPage(onNext: onNext),
      );

  testWidgets('shows title and description', (tester) async {
    await tester.pumpWidget(wrap(() {}));

    expect(find.text('Twezimbe Development Group'), findsOneWidget);
    expect(find.textContaining('Empowering communities'), findsOneWidget);
  });

  testWidgets('arrow button calls onNext', (tester) async {
    var called = false;
    await tester.pumpWidget(wrap(() => called = true));

    await tester.tap(find.byKey(const Key('onboarding_next')));
    expect(called, isTrue);
  });
}