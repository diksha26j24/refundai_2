import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';
import 'package:refundia/services/content_repository.dart';
import 'package:refundia/services/content_search.dart';

Future<void> openLearnTab(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  SharedPreferences.setMockInitialValues({'session_email': 'demo@refundia.local'});
  await tester.pumpWidget(const RefundiaApp());
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Learn'));
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

Future<void> searchFor(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('learn-search-field')), text);
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ContentSearch matches case-insensitively across local content', () async {
    final categories = await const ContentRepository().loadCategories();

    final lower = ContentSearch.search(categories, 'otp');
    final mixed = ContentSearch.search(categories, 'OtP');
    expect(lower.map((result) => result.topic.id), contains('otp-and-fee-requests'));
    expect(
      mixed.map((result) => result.topic.id).toList(),
      lower.map((result) => result.topic.id).toList(),
    );

    final titleMatch = ContentSearch.search(categories, 'RETURN WINDOW');
    expect(titleMatch.map((result) => result.topic.id), contains('return-window-basics'));

    final contentMatch = ContentSearch.search(categories, 'PROCESSING FEE');
    expect(contentMatch.map((result) => result.topic.id), contains('otp-and-fee-requests'));

    final categoryMatch = ContentSearch.search(categories, 'BOOKINGS');
    expect(categoryMatch, hasLength(2));
    expect(categoryMatch.every((result) => result.category.id == 'travel-bookings'), isTrue);

    expect(ContentSearch.search(categories, '   '), isEmpty);
    expect(ContentSearch.search(categories, 'unlikely-xyz-topic'), isEmpty);
  });

  testWidgets('Search filters topics case-insensitively and hides categories', (tester) async {
    await openLearnTab(tester);

    await searchFor(tester, 'otp');
    expect(find.text('Search results'), findsOneWidget);
    expect(find.text('OTP and fee requests'), findsOneWidget);
    expect(find.text('Return window basics'), findsNothing);
    expect(find.text('Categories'), findsNothing);

    await searchFor(tester, 'RETURN WINDOW');
    expect(find.text('Search results'), findsOneWidget);
    expect(find.text('Return window basics'), findsOneWidget);
    expect(find.text('OTP and fee requests'), findsNothing);
  });

  testWidgets('Search result opens topic and keeps query when navigating back', (tester) async {
    await openLearnTab(tester);

    await searchFor(tester, 'otp');
    await tester.tap(find.byKey(const ValueKey('search-result-otp-and-fee-requests')));
    await tester.pumpAndSettle();

    expect(find.text('OTP and fee requests'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Practical example'), findsNWidgets(2));

    final backButton = find.widgetWithText(OutlinedButton, 'Back to categories');
    await tester.ensureVisible(backButton);
    await tester.pumpAndSettle();
    await tester.tap(backButton);
    await tester.pumpAndSettle();

    expect(find.text('Search results'), findsOneWidget);
    expect(find.text('OTP and fee requests'), findsOneWidget);

    final searchField = tester.widget<TextFormField>(
      find.descendant(
        of: find.byKey(const ValueKey('learn-search-field')),
        matching: find.byType(TextFormField),
      ),
    );
    expect(searchField.controller?.text, 'otp');
  });

  testWidgets('Search shows no-result message and both clear actions restore content', (tester) async {
    await openLearnTab(tester);

    await searchFor(tester, 'zzz-no-such-topic');
    expect(find.text('No matching topics'), findsOneWidget);
    expect(
      find.textContaining('Nothing in the offline library matched "zzz-no-such-topic".'),
      findsOneWidget,
    );
    expect(find.text('Categories'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('clear-search-button')));
    await tester.pumpAndSettle();

    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Online Shopping'), findsWidgets);
    expect(find.text('No matching topics'), findsNothing);
    expect(find.byTooltip('Clear search'), findsNothing);

    await searchFor(tester, 'SCAM');
    expect(find.text('Search results'), findsOneWidget);
    expect(find.byTooltip('Clear search'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Search results'), findsNothing);
    expect(find.byTooltip('Clear search'), findsNothing);
  });
}
