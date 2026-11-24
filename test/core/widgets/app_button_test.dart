import 'package:flutter_test/flutter_test.dart';
import 'package:harvest_haven_mobile/core/widgets/app_button.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('calls onPressed when tapped', (tester) async {
    var taps = 0;
    await tester.pumpApp(AppButton(label: 'Send', onPressed: () => taps++));

    await tester.tap(find.text('Send'));
    expect(taps, 1);
  });

  testWidgets('does nothing when disabled', (tester) async {
    await tester.pumpApp(const AppButton(label: 'Send', onPressed: null));

    await tester.tap(find.text('Send'));
    expect(find.text('Send'), findsOneWidget);
  });

  testWidgets('shows spinner and ignores taps while loading', (tester) async {
    var taps = 0;
    await tester.pumpApp(
        AppButton(label: 'Send', onPressed: () => taps++, isLoading: true));

    expect(find.text('Send'), findsNothing);
    await tester.tap(find.byType(AppButton));
    expect(taps, 0);
  });
}