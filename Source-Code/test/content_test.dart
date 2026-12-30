import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';
import 'package:refundia/services/content_repository.dart';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Local content repository loads categories and topics from the asset', () async {
    final categories = await const ContentRepository().loadCategories();

    expect(categories.length, 4);
    expect(
      categories.map((category) => category.title),
      containsAll([
        'Online Shopping',
        'Travel & Bookings',
        'Bills & Subscriptions',
        'Scams & Safety',
      ]),
    );
    expect(
      categories.expand((category) => category.topics).length,
      10,
    );

    for (final category in categories) {
      expect(category.topics, isNotEmpty);
      for (final topic in category.topics) {
        expect(topic.content, isNotEmpty);
        expect(topic.sections, isNotEmpty);
        expect(topic.keyPoints, isNotEmpty);
        expect(topic.reminder, isNotEmpty);
        for (final section in topic.sections) {
          expect(section.heading, isNotEmpty);
          expect(section.explanation, isNotEmpty);
          expect(section.example, isNotEmpty);
        }
      }
    }

    final scams = categories.firstWhere((category) => category.id == 'scams-safety');
    expect(
      scams.topics.map((topic) => topic.title),
      containsAll(['Fake refund links', 'OTP and fee requests', 'Safe complaint habits']),
    );
  });

  testWidgets('Learn tab shows category icons and switches selectable topics', (tester) async {
    await openLearnTab(tester);

    expect(find.text('Refund awareness'), findsOneWidget);
    expect(find.text('Online Shopping'), findsWidgets);
    expect(find.text('Travel & Bookings'), findsOneWidget);
    expect(find.text('Bills & Subscriptions'), findsOneWidget);
    expect(find.text('Scams & Safety'), findsOneWidget);
    expect(find.byIcon(Icons.shopping_bag_rounded), findsWidgets);
    expect(find.byIcon(Icons.flight_takeoff_rounded), findsOneWidget);
    expect(find.byIcon(Icons.subscriptions_rounded), findsOneWidget);
    expect(find.byIcon(Icons.shield_rounded), findsOneWidget);

    expect(find.text('Return window basics'), findsOneWidget);
    expect(find.text('Damaged or wrong item'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('category-scams-safety')));
    await tester.pumpAndSettle();

    expect(find.text('Fake refund links'), findsOneWidget);
    expect(find.text('OTP and fee requests'), findsOneWidget);
    expect(find.text('Return window basics'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('category-online-shopping')));
    await tester.pumpAndSettle();

    expect(find.text('Return window basics'), findsOneWidget);
    expect(find.text('OTP and fee requests'), findsNothing);
  });

  testWidgets('Topic detail shows headings, practical examples, and topic navigation', (tester) async {
    await openLearnTab(tester);

    await tester.tap(find.byKey(const ValueKey('topic-return-window-basics')));
    await tester.pumpAndSettle();

    expect(find.text('Return window basics'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Explanation & examples'), findsOneWidget);
    expect(find.text('How the return window works'), findsOneWidget);
    expect(find.text('Practical example'), findsNWidgets(2));
    expect(find.textContaining('If an order arrives on 4 March'), findsOneWidget);
    expect(find.text('Available offline'), findsOneWidget);
    expect(find.byKey(const ValueKey('previous-topic')), findsNothing);
    expect(find.byKey(const ValueKey('next-topic')), findsOneWidget);

    var nextButton = find.byKey(const ValueKey('next-topic'));
    await tester.ensureVisible(nextButton);
    await tester.pumpAndSettle();
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(find.text('Damaged or wrong item'), findsOneWidget);
    expect(find.text('Report the problem early'), findsOneWidget);
    expect(find.byKey(const ValueKey('previous-topic')), findsOneWidget);

    nextButton = find.byKey(const ValueKey('next-topic'));
    await tester.ensureVisible(nextButton);
    await tester.pumpAndSettle();
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(find.text('Refund delays'), findsOneWidget);
    expect(find.text('Where a refund can get delayed'), findsOneWidget);
    expect(find.byKey(const ValueKey('next-topic')), findsNothing);

    final previousButton = find.byKey(const ValueKey('previous-topic'));
    await tester.ensureVisible(previousButton);
    await tester.pumpAndSettle();
    await tester.tap(previousButton);
    await tester.pumpAndSettle();

    expect(find.text('Damaged or wrong item'), findsOneWidget);

    final backButton = find.widgetWithText(OutlinedButton, 'Back to categories');
    await tester.ensureVisible(backButton);
    await tester.pumpAndSettle();
    await tester.tap(backButton);
    await tester.pumpAndSettle();

    expect(find.text('Refund awareness'), findsOneWidget);
    expect(find.text('Damaged or wrong item'), findsOneWidget);
  });

  testWidgets('Every category opens its topics and topics navigate back', (tester) async {
    final categories = await const ContentRepository().loadCategories();
    await openLearnTab(tester);

    for (final category in categories) {
      final categoryCard = find.byKey(ValueKey('category-${category.id}'));
      await tester.ensureVisible(categoryCard);
      await tester.pumpAndSettle();
      await tester.tap(categoryCard);
      await tester.pumpAndSettle();

      final topic = category.topics.first;
      final topicCard = find.byKey(ValueKey('topic-${topic.id}'));
      await tester.ensureVisible(topicCard);
      await tester.pumpAndSettle();
      await tester.tap(topicCard);
      await tester.pumpAndSettle();

      expect(find.text(topic.title), findsOneWidget);
      expect(find.text('Key points'), findsOneWidget);
      expect(find.text('Remember this'), findsOneWidget);
      expect(find.text(topic.reminder), findsOneWidget);

      final backButton = find.widgetWithText(OutlinedButton, 'Back to categories');
      await tester.ensureVisible(backButton);
      await tester.pumpAndSettle();
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.text('Refund awareness'), findsOneWidget);
      expect(find.text(topic.title), findsOneWidget);
    }
  });
}
