// Smoke test for the welcome screen.
//
// We test WelcomeScreen in isolation (not the whole IhuzaApp) so the test does
// not require a live Firebase connection — a good example of why UI is kept
// separate from the Firebase-backed providers.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ihuza/features/onboarding/welcome_screen.dart';

void main() {
  testWidgets('Welcome screen shows brand + entry buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: WelcomeScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Ihuza'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('I already have an account'), findsOneWidget);
  });
}
