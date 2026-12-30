import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';
import 'package:refundia/services/local_store.dart';

void configureTestView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> waitForLocalContent(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

Future<void> dismissSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

Future<void> openLearnTab(WidgetTester tester) async {
  await tester.tap(find.text('Learn'));
  await waitForLocalContent(tester);
}

Future<void> openSavedTab(WidgetTester tester) async {
  await tester.tap(find.text('Saved'));
  await waitForLocalContent(tester);
}

Future<void> startApp(WidgetTester tester) async {
  await tester.pumpWidget(const RefundiaApp());
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LocalStore bookmark toggle and removal persist locally', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await LocalStore.getBookmarkedTopicIds(), isEmpty);
    expect(await LocalStore.isTopicBookmarked('otp-and-fee-requests'), isFalse);

    expect(await LocalStore.toggleBookmark('otp-and-fee-requests'), isTrue);
    expect(await LocalStore.toggleBookmark('otp-and-fee-requests'), isFalse);
    expect(await LocalStore.isTopicBookmarked('otp-and-fee-requests'), isFalse);

    expect(await LocalStore.toggleBookmark('otp-and-fee-requests'), isTrue);
    expect(await LocalStore.toggleBookmark('return-window-basics'), isTrue);
    expect(
      await LocalStore.getBookmarkedTopicIds(),
      ['return-window-basics', 'otp-and-fee-requests'],
    );

    await LocalStore.removeBookmark('return-window-basics');
    expect(await LocalStore.isTopicBookmarked('return-window-basics'), isFalse);
    expect(await LocalStore.isTopicBookmarked('otp-and-fee-requests'), isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('bookmarked_topics'), contains('otp-and-fee-requests'));
  });

  testWidgets('Bookmark can be added, viewed, reopened, and removed', (tester) async {
    configureTestView(tester);
    SharedPreferences.setMockInitialValues({'session_email': 'demo@refundia.local'});
    await startApp(tester);

    await openLearnTab(tester);
    await tester.tap(find.byKey(const ValueKey('topic-return-window-basics')));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Bookmark topic'), findsOneWidget);
    await tester.tap(find.byTooltip('Bookmark topic'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Remove bookmark'), findsOneWidget);
    expect(find.text('Topic bookmarked'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('bookmarked_topics'), contains('return-window-basics'));
    await dismissSnackBar(tester);

    final backButton = find.widgetWithText(OutlinedButton, 'Back to categories');
    await tester.ensureVisible(backButton);
    await tester.pumpAndSettle();
    await tester.tap(backButton);
    await tester.pumpAndSettle();

    await openSavedTab(tester);
    expect(find.text('Saved topics'), findsOneWidget);
    expect(find.text('Your bookmarks'), findsOneWidget);
    expect(find.text('1 saved topic'), findsOneWidget);
    expect(find.text('Return window basics'), findsOneWidget);
    expect(find.text('ONLINE SHOPPING'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('saved-topic-return-window-basics')));
    await tester.pumpAndSettle();

    expect(find.text('Return window basics'), findsOneWidget);
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove bookmark'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Bookmark topic'), findsOneWidget);
    expect(find.text('Bookmark removed'), findsOneWidget);
    await dismissSnackBar(tester);

    final detailBackButton = find.widgetWithText(OutlinedButton, 'Back to categories');
    await tester.ensureVisible(detailBackButton);
    await tester.pumpAndSettle();
    await tester.tap(detailBackButton);
    await tester.pumpAndSettle();

    expect(find.text('No bookmarked topics yet'), findsOneWidget);
    expect(find.byKey(const ValueKey('saved-topic-return-window-basics')), findsNothing);
    expect(await LocalStore.isTopicBookmarked('return-window-basics'), isFalse);
  });

  testWidgets('Saved topics persist after restarting the app', (tester) async {
    configureTestView(tester);
    SharedPreferences.setMockInitialValues({'session_email': 'demo@refundia.local'});
    await startApp(tester);

    await openLearnTab(tester);
    await tester.tap(find.byKey(const ValueKey('category-scams-safety')));
    await tester.pumpAndSettle();

    final otpTopic = find.byKey(const ValueKey('topic-otp-and-fee-requests'));
    await tester.ensureVisible(otpTopic);
    await tester.pumpAndSettle();
    await tester.tap(otpTopic);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Bookmark topic'));
    await tester.pumpAndSettle();
    expect(await LocalStore.isTopicBookmarked('otp-and-fee-requests'), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await startApp(tester);

    await openSavedTab(tester);
    expect(find.text('OTP and fee requests'), findsOneWidget);
    expect(find.text('1 saved topic'), findsOneWidget);
  });

  testWidgets('Saved list removes bookmarks and empty state opens topics', (tester) async {
    configureTestView(tester);
    SharedPreferences.setMockInitialValues({
      'session_email': 'demo@refundia.local',
      'bookmarked_topics': jsonEncode(['otp-and-fee-requests', 'return-window-basics']),
    });
    await startApp(tester);

    await openSavedTab(tester);
    expect(find.text('2 saved topics'), findsOneWidget);
    expect(find.text('OTP and fee requests'), findsOneWidget);
    expect(find.text('Return window basics'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('remove-bookmark-otp-and-fee-requests')));
    await tester.pumpAndSettle();

    expect(find.text('OTP and fee requests'), findsNothing);
    expect(find.text('Return window basics'), findsOneWidget);
    expect(find.text('1 saved topic'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('remove-bookmark-return-window-basics')));
    await tester.pumpAndSettle();

    expect(find.text('No bookmarked topics yet'), findsOneWidget);
    expect(await LocalStore.getBookmarkedTopicIds(), isEmpty);

    await tester.tap(find.byKey(const ValueKey('browse-topics-button')));
    await waitForLocalContent(tester);

    expect(find.text('Refund awareness'), findsOneWidget);
  });
}
