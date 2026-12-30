import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';

void main() {
  testWidgets('Splash screen renders Refundia branding', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const RefundiaApp());

    expect(find.text('Refundia'), findsOneWidget);
    expect(find.text('Offline Refund Awareness & Education'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
  });
}
