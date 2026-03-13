// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:soniq/app.dart';

void main() {
  testWidgets('Onboarding flow shows Next and Get Started', (
    WidgetTester tester,
  ) async {
    // Build the app and wait for animations
    await tester.pumpWidget(const SoniqApp());
    await tester.pumpAndSettle();

    // Onboarding initial page should show "Next" (not a counter)
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Get Started'), findsNothing);

    // Advance to the last onboarding page and verify "Get Started"
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Get Started'), findsOneWidget);
  });
}
