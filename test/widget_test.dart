import 'package:flutter_test/flutter_test.dart';

import 'package:gpi_connect/core/utils/validators.dart';
import 'package:gpi_connect/main.dart';
import 'package:gpi_connect/services/demo_gateway.dart';

void main() {
  group('AppValidators security & sanitization tests', () {
    test('rejects invalid emails and accepts university emails', () {
      expect(AppValidators.validateEmail('not-an-email'), isNotNull);
      expect(AppValidators.validateEmail(''), isNotNull);
      expect(AppValidators.validateEmail('student@pict.edu'), isNull);
    });

    test('enforces strong password rules', () {
      expect(AppValidators.validatePassword('short'), isNotNull);
      expect(AppValidators.validatePassword('lowercase1'), isNotNull);
      expect(AppValidators.validatePassword('NoDigitsHere'), isNotNull);
      expect(AppValidators.validatePassword('StrongPass1'), isNull);
    });

    test('sanitizes control characters and extracts initials', () {
      expect(AppValidators.sanitizeText('  Hello\x00 World  '), 'Hello World');
      expect(AppValidators.extractInitials('Aarav Kulkarni'), 'AK');
    });
  });

  testWidgets('GPI Connect SPA end-to-end navigation and interaction flow',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      GpiConnectApp(
        authGateway: DemoAuthGateway(),
        dataGateway: DemoDataGateway(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Auth Screen renders in Local Demo Mode
    expect(find.text('Sign in to GPI Connect'), findsOneWidget);
    expect(find.text('Quick Explore as Demo Student'), findsOneWidget);

    // Tap Demo Sign-In button
    await tester.tap(find.text('Quick Explore as Demo Student'));
    await tester.pumpAndSettle();

    // Home Feed SPA loads with Streak Banner & Posts
    expect(find.textContaining('Continuous Learning Streak'), findsOneWidget);
    expect(find.text('Dr. Meera Deshmukh'), findsOneWidget);

    // Switch to Network tab
    await tester.tap(find.text('Network'));
    await tester.pumpAndSettle();
    expect(find.text('Manage My Network'), findsOneWidget);
    expect(find.text('Ananya Iyer'), findsOneWidget);

    // Accept an incoming connection invitation
    await tester.tap(find.text('Accept').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Connected with Ananya Iyer'), findsOneWidget);

    // Switch to Jobs & Learning tab
    await tester.tap(find.text('Jobs'));
    await tester.pumpAndSettle();
    expect(find.text('Flutter Mobile App Intern (GPI Track)'), findsOneWidget);

    // Switch to Learning & Skills segment
    await tester.tap(find.text('Learning & Skills'));
    await tester.pumpAndSettle();
    expect(find.text('Continuous Professional Development'), findsOneWidget);
    expect(find.text('Flutter Architecture & State Mastery'), findsOneWidget);

    // Switch to Alerts tab
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Mark all read'), findsOneWidget);
  });
}
