import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';
import 'package:refundia/screens/quick_reference_screen.dart';
import 'package:refundia/services/quick_reference_repository.dart';
import 'package:refundia/theme/app_theme.dart';
import 'package:refundia/widgets/app_button.dart';

void configureTestView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> waitForReferenceContent(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

Future<void> openDashboard(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'session_email': 'demo@refundia.local'});
  await tester.pumpWidget(const RefundiaApp());
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Quick reference repository loads offline cards with valid content', () async {
    final cards = await const QuickReferenceRepository().loadCards();

    expect(cards.length, 8);
    expect(cards.map((card) => card.id).toSet().length, 8);
    for (final card in cards) {
      expect(card.id, isNotEmpty);
      expect(card.title, isNotEmpty);
      expect(card.explanation, isNotEmpty);
      expect(card.remember, isNotEmpty);
      expect(card.isValid, isTrue);
    }
    expect(
      cards.map((card) => card.title),
      containsAll([
        'Keep your proof',
        'Check the return window',
        'Use official channels',
        'Never share an OTP',
        'Never pay a release fee',
        'Track the refund timeline',
        'Save cancellation proof',
        'Dispute wrong charges',
      ]),
    );
    final otpCard = cards.firstWhere((card) => card.id == 'never-share-otp');
    expect(
      otpCard.explanation,
      'A genuine refund never needs your OTP, PIN, password, or card CVV.',
    );
  });

  testWidgets('Quick reference opens from dashboard with cards and working navigation', (tester) async {
    configureTestView(tester);
    await openDashboard(tester);

    final dashboardEntry = find.byKey(
      const ValueKey('dashboard-quick-reference'),
    );
    await tester.ensureVisible(dashboardEntry);
    await tester.pumpAndSettle();
    await tester.tap(dashboardEntry);
    await waitForReferenceContent(tester);

    expect(find.text('Quick reference'), findsOneWidget);
    expect(find.text('Refund awareness quick reference'), findsOneWidget);
    expect(find.text('Reference cards'), findsOneWidget);
    expect(find.text('8 offline cards with quick explanations'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('reference-card-keep-proof')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('reference-card-never-share-otp')),
      findsOneWidget,
    );
    expect(
      find.text(
        'A genuine refund never needs your OTP, PIN, password, or card CVV.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Save the invoice, order ID, payment receipt, and delivery details before you raise a complaint.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('reference-card-keep-proof')));
    await tester.pumpAndSettle();

    expect(find.text('Card 1 of 8'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('reference-detail-title')))
          .data,
      'Keep your proof',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('reference-detail-explanation')),
          )
          .data,
      'Save the invoice, order ID, payment receipt, and delivery details before you raise a complaint.',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('reference-detail-remember')))
          .data,
      'One folder with your invoice, order ID, and a short timeline makes support faster.',
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byKey(const ValueKey('reference-detail-progress-bar')),
          )
          .value,
      closeTo(1 / 8, 0.001),
    );
    var previousButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('reference-previous-button')),
    );
    var nextButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('reference-next-button')),
    );
    expect(previousButton.onPressed, isNull);
    expect(nextButton.onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('reference-next-button')));
    await tester.pumpAndSettle();

    expect(find.text('Card 2 of 8'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('reference-detail-title')))
          .data,
      'Check the return window',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('reference-detail-explanation')),
          )
          .data,
      'Return deadlines usually count from delivery, not from the order date.',
    );
    previousButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('reference-previous-button')),
    );
    nextButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('reference-next-button')),
    );
    expect(previousButton.onPressed, isNotNull);
    expect(nextButton.onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('reference-previous-button')));
    await tester.pumpAndSettle();

    expect(find.text('Card 1 of 8'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('reference-detail-title')))
          .data,
      'Keep your proof',
    );

    await tester.tap(find.byKey(const ValueKey('reference-all-cards-button')));
    await tester.pumpAndSettle();

    expect(find.text('Reference cards'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Offline Refund Awareness & Education'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('dashboard-quick-reference')),
      findsOneWidget,
    );
  });

  testWidgets('Reference card navigation respects first and last card boundaries', (tester) async {
    configureTestView(tester);
    final cards = await const QuickReferenceRepository().loadCards();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: QuickReferenceDetailScreen(
          cards: cards,
          initialIndex: cards.length - 1,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Card 8 of 8'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('reference-detail-title')))
          .data,
      'Dispute wrong charges',
    );
    var previousButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('reference-previous-button')),
    );
    var nextButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('reference-next-button')),
    );
    expect(previousButton.onPressed, isNotNull);
    expect(nextButton.onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('reference-previous-button')));
    await tester.pumpAndSettle();

    expect(find.text('Card 7 of 8'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('reference-detail-title')))
          .data,
      'Save cancellation proof',
    );
    previousButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('reference-previous-button')),
    );
    nextButton = tester.widget<AppButton>(
      find.byKey(const ValueKey('reference-next-button')),
    );
    expect(previousButton.onPressed, isNotNull);
    expect(nextButton.onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('reference-next-button')));
    await tester.pumpAndSettle();
    expect(find.text('Card 8 of 8'), findsOneWidget);
  });
}
