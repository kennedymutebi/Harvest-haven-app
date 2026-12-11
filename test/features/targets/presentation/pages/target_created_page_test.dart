import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/theme/app_theme.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/pages/target_created_page.dart';
import 'package:harvest_haven_mobile/features/targets/presentation/widgets/confetti_check_badge.dart';

void main() {
  testWidgets('shows ConfettiCheckBadge, dynamic title, and Close callback',
      (tester) async {
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: TargetCreatedPage(
            targetName: 'School fee',
            onClose: () => closed = true,
          ),
        ),
      ),
    );

    expect(find.byType(ConfettiCheckBadge), findsOneWidget);
    expect(find.text('School fee target has been set'), findsOneWidget);

    await tester.tap(find.text('Close'));
    expect(closed, isTrue);
  });
}
