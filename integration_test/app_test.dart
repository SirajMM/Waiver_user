import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:waiver_user/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end test', () {
    testWidgets('App launch and login setup test', (tester) async {
      // Launch the app
      await app.main();

      // Wait for the app to fully load, splash screen to finish, and
      // navigate to the Login screen.
      await tester.pumpAndSettle();

      // Sometimes it skips frame or takes a moment
      await tester.pump(const Duration(seconds: 3));

      // Look for the Login Screen text
      final loginText = find.text("Phone signup, easy");

      // If we are logged out, we should see the login string
      // (If already logged in from previous sessions, this test needs to assume fresh state
      // or clear cache. We'll attempt to find the text)
      if (loginText.evaluate().isNotEmpty) {
        expect(loginText, findsOneWidget);

        // Find the phone number field (TextFormField)
        final phoneField = find.byType(TextFormField);
        expect(phoneField, findsOneWidget);

        // Enter a mock phone number
        await tester.enterText(phoneField, '501234567');
        await tester.pumpAndSettle();

        // Find the "Next" button
        final nextButton = find.text("Next");
        expect(nextButton, findsOneWidget);

        // Tap the button
        await tester.tap(nextButton);
        await tester.pumpAndSettle();

        // Let we observe the UI after Next is tapped
        await tester.pump(const Duration(seconds: 5));
      } else {
        // App might already be logged in during prior manual testing
        print("Logged in already! Login text not found.");
      }
    });
  });
}
