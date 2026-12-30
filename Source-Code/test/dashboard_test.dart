import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';

Future<void> openDashboard(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({
    'session_email': 'asha@example.com',
    'demo_users': jsonEncode([
      {
        'name': 'Asha Demo',
        'email': 'asha@example.com',
        'passwordHash': 'demo-hash',
      },
    ]),
  });
  await tester.pumpWidget(const RefundiaApp());
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Dashboard shows welcome message, summaries, and feature cards', (tester) async {
    await openDashboard(tester);

    expect(find.text('Welcome back, Asha'), findsOneWidget);
    expect(find.text('Offline Refund Awareness & Education'), findsOneWidget);
    expect(find.text('Guided refund topics'), findsOneWidget);
    expect(find.text('Works without internet'), findsOneWidget);
    expect(find.text('Refund Basics'), findsOneWidget);
    expect(find.text('Know Your Rights'), findsOneWidget);
    expect(find.text('Spot Refund Scams'), findsOneWidget);
    expect(find.text('Request Checklist'), findsOneWidget);
    expect(find.text('See all'), findsOneWidget);
  });

  testWidgets('Every feature card opens its guide and returns to the dashboard', (tester) async {
    await openDashboard(tester);

    const titles = [
      'Refund Basics',
      'Know Your Rights',
      'Spot Refund Scams',
      'Request Checklist',
    ];

    for (final title in titles) {
      await tester.ensureVisible(find.text(title));
      await tester.pumpAndSettle();
      await tester.tap(find.text(title));
      await tester.pumpAndSettle();

      expect(find.text('Key points'), findsOneWidget);
      expect(find.text('Remember this'), findsOneWidget);

      final backButton = find.widgetWithText(OutlinedButton, 'Back to Refundia');
      await tester.ensureVisible(backButton);
      await tester.pumpAndSettle();
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.text('Welcome back, Asha'), findsOneWidget);
    }
  });

  testWidgets('See all opens the learning hub and bottom navigation switches tabs', (tester) async {
    await openDashboard(tester);

    await tester.ensureVisible(find.text('See all'));
    await tester.tap(find.text('See all'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();

    expect(find.text('Refund awareness'), findsOneWidget);
    expect(find.text('Online Shopping'), findsWidgets);
    expect(find.text('Return window basics'), findsOneWidget);

    final firstTopic = find.byKey(const ValueKey('topic-return-window-basics'));
    await tester.ensureVisible(firstTopic);
    await tester.pumpAndSettle();
    await tester.tap(firstTopic);
    await tester.pumpAndSettle();
    expect(find.text('Key points'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back, Asha'), findsOneWidget);
  });

  testWidgets('Profile tab shows account summary and logout works', (tester) async {
    await openDashboard(tester);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Asha Demo'), findsOneWidget);
    expect(find.text('asha@example.com'), findsOneWidget);
    expect(find.text('Local demo account'), findsOneWidget);

    final logoutButton = find.widgetWithText(FilledButton, 'Logout');
    await tester.scrollUntilVisible(
      logoutButton,
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(logoutButton);
    await tester.pumpAndSettle();
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('session_email'), isNull);
  });
}
