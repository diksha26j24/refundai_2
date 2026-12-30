import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';

void main() {
  testWidgets('Splash navigates to login when there is no session', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const RefundiaApp());

    expect(find.text('Loading your learning space...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Refundia'), findsOneWidget);
  });

  testWidgets('Continue saves session and opens dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const RefundiaApp());

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue to Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Offline Refund Awareness & Education'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('session_email'), 'demo@refundia.local');
  });

  testWidgets('Splash opens dashboard when a session exists', (tester) async {
    SharedPreferences.setMockInitialValues({'session_email': 'demo@refundia.local'});
    await tester.pumpWidget(const RefundiaApp());

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Offline Refund Awareness & Education'), findsOneWidget);
  });

  testWidgets('Logout clears session and returns to login', (tester) async {
    SharedPreferences.setMockInitialValues({'session_email': 'demo@refundia.local'});
    await tester.pumpWidget(const RefundiaApp());

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Refundia'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('session_email'), isNull);
  });
}
