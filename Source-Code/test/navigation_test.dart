import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';

Future<void> openApp(WidgetTester tester) async {
  await tester.pumpWidget(const RefundiaApp());
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Splash navigates to login when there is no session', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const RefundiaApp());

    expect(find.text('Loading your learning space...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Splash opens dashboard when a session exists', (tester) async {
    SharedPreferences.setMockInitialValues({'session_email': 'demo@refundia.local'});
    await openApp(tester);

    expect(find.text('Offline Refund Awareness & Education'), findsOneWidget);
  });

  testWidgets('Logout clears session and returns to login', (tester) async {
    SharedPreferences.setMockInitialValues({'session_email': 'demo@refundia.local'});
    await openApp(tester);

    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('session_email'), isNull);
  });
}
