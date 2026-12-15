import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherly/main.dart';
import 'package:weatherly/screens/login_screen.dart';

void main() {
  testWidgets('First launch displays privacy consent', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const WeatherlyApp());
    await tester.pumpAndSettle();

    expect(find.text('Your privacy matters'), findsOneWidget);
    expect(find.text('Agree and continue'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('Accepted privacy displays login screen', (tester) async {
    SharedPreferences.setMockInitialValues({
      'privacy_consent_2026_12_15': true,
    });

    await tester.pumpWidget(const WeatherlyApp());
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('Accepting privacy saves consent', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const WeatherlyApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agree and continue'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('privacy_consent_2026_12_15'), isTrue);
  });
}
