import 'package:flutter_test/flutter_test.dart';

import 'package:refundia/app.dart';

void main() {
  testWidgets('Refundia basic app renders', (tester) async {
    await tester.pumpWidget(const RefundiaApp());

    expect(find.text('Refundia'), findsWidgets);
    expect(find.text('Offline Refund Awareness & Education'), findsOneWidget);
  });
}
