import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';
import 'package:refundia/services/local_store.dart';

const allCorrectAnswers = <String, int>{
  'return-window-basics': 2,
  'damaged-or-wrong-item': 0,
  'refund-delays': 2,
  'cancellation-charges': 0,
  'delayed-or-cancelled-trips': 3,
  'unexpected-auto-renewals': 2,
  'duplicate-or-wrong-charges': 1,
  'fake-refund-links': 3,
  'otp-and-fee-requests': 1,
  'safe-complaint-habits': 3,
};

void configureTestView(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> startApp(WidgetTester tester) async {
  await tester.pumpWidget(const RefundiaApp());
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
}

Future<void> waitForLocalContent(WidgetTester tester) async {
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
}

Future<void> scrollTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

Future<void> dismissSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Full learner journey covers authentication, dashboard, categories, search, bookmarks, quiz, progress, and profile navigation',
    (tester) async {
      configureTestView(tester);
      SharedPreferences.setMockInitialValues({});
      await startApp(tester);

      expect(find.text('Welcome back'), findsOneWidget);
      expect(
        find.text('Login with your local Refundia account.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Create an account'));
      await tester.pumpAndSettle();
      expect(find.text('Join Refundia'), findsOneWidget);

      final registerFields = find.byType(TextFormField);
      await tester.enterText(registerFields.at(0), 'Asha Learner');
      await tester.enterText(registerFields.at(1), 'asha.learner@example.com');
      await tester.enterText(registerFields.at(2), 'secret123');
      await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome back, Asha'), findsOneWidget);
      expect(find.text('Guided refund topics'), findsOneWidget);
      expect(find.text('Refund Basics'), findsOneWidget);
      expect(find.text('See all'), findsOneWidget);
      expect(
        (await SharedPreferences.getInstance()).getString('session_email'),
        'asha.learner@example.com',
      );

      await tester.ensureVisible(find.text('See all'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('See all'));
      await waitForLocalContent(tester);
      expect(find.text('Refund awareness'), findsOneWidget);
      expect(find.text('Online Shopping'), findsWidgets);
      expect(find.text('Travel & Bookings'), findsOneWidget);
      expect(find.text('Bills & Subscriptions'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('category-scams-safety')));
      await tester.pumpAndSettle();
      expect(find.text('Fake refund links'), findsOneWidget);
      expect(find.text('OTP and fee requests'), findsOneWidget);
      expect(find.text('Return window basics'), findsNothing);

      final otpTopic = find.byKey(const ValueKey('topic-otp-and-fee-requests'));
      await tester.ensureVisible(otpTopic);
      await tester.pumpAndSettle();
      await tester.tap(otpTopic);
      await tester.pumpAndSettle();
      expect(find.text('OTP and fee requests'), findsOneWidget);
      expect(find.text('Key points'), findsOneWidget);

      await tester.tap(find.byTooltip('Bookmark topic'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Remove bookmark'), findsOneWidget);
      expect(find.text('Topic bookmarked'), findsOneWidget);

      final completeToggle = find.byKey(
        const ValueKey('topic-complete-toggle'),
      );
      await scrollTo(tester, completeToggle);
      await tester.tap(completeToggle);
      await tester.pumpAndSettle();
      expect(find.text('Topic marked complete'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('topic-completed-chip')),
        findsOneWidget,
      );
      expect(await LocalStore.isTopicBookmarked('otp-and-fee-requests'), isTrue);
      expect(await LocalStore.isTopicCompleted('otp-and-fee-requests'), isTrue);
      await dismissSnackBar(tester);

      final backToCategories = find.widgetWithText(
        OutlinedButton,
        'Back to categories',
      );
      await scrollTo(tester, backToCategories);
      await tester.tap(backToCategories);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('learn-search-field')),
        'otp',
      );
      await tester.pumpAndSettle();
      expect(find.text('Search results'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('search-result-otp-and-fee-requests')),
        findsOneWidget,
      );
      expect(find.text('Return window basics'), findsNothing);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('Categories'), findsOneWidget);

      await tester.tap(find.text('Saved'));
      await waitForLocalContent(tester);
      expect(find.text('Saved topics'), findsOneWidget);
      expect(find.text('1 saved topic'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('saved-topic-otp-and-fee-requests')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('saved-topic-otp-and-fee-requests')),
      );
      await tester.pumpAndSettle();
      expect(find.text('OTP and fee requests'), findsOneWidget);
      expect(find.byTooltip('Remove bookmark'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Saved topics'), findsOneWidget);

      await tester.tap(find.text('Quiz'));
      await waitForLocalContent(tester);
      expect(find.text('Refund awareness quiz'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('quiz-start-button')));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 10'), findsOneWidget);

      var questionNumber = 1;
      for (final entry in allCorrectAnswers.entries) {
        final option = find.byKey(
          ValueKey('quiz-option-${entry.key}-${entry.value}'),
        );
        await scrollTo(tester, option);
        await tester.tap(option);
        await tester.pumpAndSettle();
        if (questionNumber < 10) {
          final nextButton = find.byKey(const ValueKey('quiz-next-button'));
          await scrollTo(tester, nextButton);
          await tester.tap(nextButton);
          await tester.pumpAndSettle();
          questionNumber++;
        }
      }

      final finishButton = find.byKey(const ValueKey('quiz-next-button'));
      await scrollTo(tester, finishButton);
      await tester.tap(finishButton);
      await tester.pumpAndSettle();
      expect(find.text('Quiz complete!'), findsOneWidget);
      expect(find.text('10 / 10'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('Excellent work!'), findsOneWidget);
      final storedResult = await LocalStore.getLastQuizResult();
      expect(storedResult, isNotNull);
      expect(storedResult!.score, 10);
      expect(storedResult.percentage, 100);

      final dashboardButton = find.byKey(
        const ValueKey('quiz-dashboard-button'),
      );
      await scrollTo(tester, dashboardButton);
      await tester.tap(dashboardButton);
      await tester.pumpAndSettle();
      expect(find.text('Welcome back, Asha'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await waitForLocalContent(tester);
      expect(find.text('Asha Learner'), findsOneWidget);
      expect(find.text('asha.learner@example.com'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('learning-progress-overview')),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('completed-topics-text')))
            .data,
        '1 of 10',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(const ValueKey('topic-progress-percentage')),
            )
            .data,
        '10% complete',
      );
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byKey(const ValueKey('topic-progress-bar')),
            )
            .value,
        closeTo(0.1, 0.001),
      );
      expect(
        find.byKey(const ValueKey('completed-topic-otp-and-fee-requests')),
        findsOneWidget,
      );

      final quizHistory = find.byKey(const ValueKey('quiz-history'));
      await scrollTo(tester, quizHistory);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('quiz-history-attempts')),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('quiz-history-best')),
          matching: find.text('100%'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('quiz-history-latest')),
          matching: find.text('10/10'),
        ),
        findsOneWidget,
      );

      final editButton = find.byKey(const ValueKey('edit-profile-button'));
      await scrollTo(tester, editButton);
      await tester.tap(editButton);
      await tester.pumpAndSettle();
      expect(find.text('Edit profile'), findsOneWidget);
      expect(find.text('Profile details'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Asha Learner'), findsOneWidget);

      final infoButton = find.byKey(const ValueKey('app-info-button'));
      await scrollTo(tester, infoButton);
      await tester.tap(infoButton);
      await tester.pumpAndSettle();
      expect(find.text('Application information'), findsOneWidget);
      expect(find.text('Works offline'), findsOneWidget);
      expect(find.text('Stored on this device'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Asha Learner'), findsOneWidget);

      final logoutButton = find.widgetWithText(FilledButton, 'Logout');
      await scrollTo(tester, logoutButton);
      await tester.tap(logoutButton);
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);

      final loginFields = find.byType(TextFormField);
      await tester.enterText(loginFields.at(0), 'asha.learner@example.com');
      await tester.enterText(loginFields.at(1), 'secret123');
      await tester.tap(find.widgetWithText(FilledButton, 'Login'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back, Asha'), findsOneWidget);

      await tester.tap(find.text('Saved'));
      await waitForLocalContent(tester);
      expect(
        find.byKey(const ValueKey('saved-topic-otp-and-fee-requests')),
        findsOneWidget,
      );

      await tester.tap(find.text('Profile'));
      await waitForLocalContent(tester);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('completed-topics-text')))
            .data,
        '1 of 10',
      );
    },
  );
}
