import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';
import 'package:harvest_haven_mobile/core/widgets/avatar_bell_header.dart';
import 'package:harvest_haven_mobile/core/widgets/page_header.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('renders title and triggers onBack when back arrow tapped',
      (tester) async {
    var backCount = 0;
    await tester.pumpApp(
      PageHeader(
        title: 'Savings',
        onBack: () => backCount++,
      ),
    );

    expect(find.text('Savings'), findsOneWidget);
    await tester.tap(find.byKey(const Key('page_header_back')));
    expect(backCount, 1);
  });

  testWidgets('supports custom title color and AvatarBellHeader',
      (tester) async {
    await tester.pumpApp(
      const PageHeader(
        title: 'Withdrawals',
        titleColor: AppColors.danger,
        showAvatarBell: true,
        stackAvatarBell: true,
        unreadCount: 3,
      ),
    );

    final titleWidget = tester.widget<Text>(find.text('Withdrawals'));
    expect(titleWidget.style?.color, AppColors.danger);
    expect(find.byType(AvatarBellHeader), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('hides back arrow when showBack is false', (tester) async {
    await tester.pumpApp(
      const PageHeader(
        title: 'Savings Targets',
        showBack: false,
        showAvatarBell: true,
      ),
    );

    expect(find.byKey(const Key('page_header_back')), findsNothing);
    expect(find.byType(AvatarBellHeader), findsOneWidget);
  });
}
