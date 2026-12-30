import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';
import 'package:refundia/services/local_store.dart';
import 'package:refundia/utils/password_hash.dart';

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

Future<void> startApp(WidgetTester tester) async {
  await tester.pumpWidget(const RefundiaApp());
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
}

Future<void> openProfileTab(WidgetTester tester) async {
  await tester.tap(find.text('Profile'));
  await waitForLocalContent(tester);
}

Future<void> scrollProfileTo(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    300,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LocalStore updates editable profiles locally and rejects duplicate emails', () async {
    SharedPreferences.setMockInitialValues({
      'session_email': 'asha@example.com',
      'demo_users': jsonEncode([
        {
          'name': 'Asha Demo',
          'email': 'asha@example.com',
          'passwordHash': hashDemoPassword('secret123'),
        },
        {
          'name': 'Ravi Demo',
          'email': 'ravi@example.com',
          'passwordHash': hashDemoPassword('secret456'),
        },
      ]),
    });

    expect(
      await LocalStore.updateUserProfile(
        currentEmail: 'asha@example.com',
        name: 'Asha Updated',
        email: 'ASHA.NEW@Example.com',
      ),
      isTrue,
    );
    expect(await LocalStore.getSessionEmail(), 'asha.new@example.com');
    expect(await LocalStore.findUserByEmail('asha@example.com'), isNull);
    final updated = await LocalStore.findUserByEmail('asha.new@example.com');
    expect(updated, isNotNull);
    expect(updated!.name, 'Asha Updated');
    expect(updated.email, 'asha.new@example.com');
    expect(updated.passwordHash, hashDemoPassword('secret123'));

    expect(
      await LocalStore.updateUserProfile(
        currentEmail: 'asha.new@example.com',
        name: 'Asha Updated',
        email: 'ravi@example.com',
      ),
      isFalse,
    );
    expect(await LocalStore.getSessionEmail(), 'asha.new@example.com');
    expect((await LocalStore.findUserByEmail('ravi@example.com'))!.name, 'Ravi Demo');

    expect(
      await LocalStore.updateUserProfile(
        currentEmail: 'asha.new@example.com',
        name: 'A',
        email: 'valid@example.com',
      ),
      isFalse,
    );

    SharedPreferences.setMockInitialValues({
      'session_email': 'demo@refundia.local',
    });
    expect(
      await LocalStore.updateUserProfile(
        currentEmail: 'demo@refundia.local',
        name: 'Demo Learner',
        email: 'learner@example.com',
      ),
      isTrue,
    );
    expect(await LocalStore.getSessionEmail(), 'learner@example.com');
    expect((await LocalStore.findUserByEmail('learner@example.com'))!.name, 'Demo Learner');
  });

  test('LocalStore saves and restores app settings preferences', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await LocalStore.getThemeModeName(), 'system');
    expect(await LocalStore.getTextSizeName(), 'standard');
    expect(await LocalStore.getConfirmLogout(), isFalse);

    await LocalStore.saveThemeModeName('dark');
    await LocalStore.saveTextSizeName('large');
    await LocalStore.saveConfirmLogout(true);

    expect(await LocalStore.getThemeModeName(), 'dark');
    expect(await LocalStore.getTextSizeName(), 'large');
    expect(await LocalStore.getConfirmLogout(), isTrue);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('theme_mode'), 'dark');
    expect(prefs.getString('text_size'), 'large');
    expect(prefs.getBool('confirm_logout'), isTrue);
  });

  testWidgets('Profile edit updates local account, persists after restart, and new email logs in', (tester) async {
    configureTestView(tester);
    SharedPreferences.setMockInitialValues({
      'session_email': 'asha@example.com',
      'demo_users': jsonEncode([
        {
          'name': 'Asha Demo',
          'email': 'asha@example.com',
          'passwordHash': hashDemoPassword('secret123'),
        },
      ]),
    });
    await startApp(tester);
    await openProfileTab(tester);

    expect(find.text('Asha Demo'), findsOneWidget);
    expect(find.text('asha@example.com'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('edit-profile-button')));
    await tester.pumpAndSettle();

    expect(find.text('Edit profile'), findsOneWidget);
    expect(find.text('Profile details'), findsOneWidget);
    final fields = find.byType(TextFormField);
    expect(tester.widget<TextFormField>(fields.at(0)).controller!.text, 'Asha Demo');
    expect(
      tester.widget<TextFormField>(fields.at(1)).controller!.text,
      'asha@example.com',
    );

    await tester.enterText(fields.at(0), 'A');
    await tester.enterText(fields.at(1), 'bad-email');
    await tester.tap(find.byKey(const ValueKey('save-profile-button')));
    await tester.pump();
    expect(find.text('Name must be at least 2 characters.'), findsOneWidget);
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(fields.at(0), 'Asha Updated');
    await tester.enterText(fields.at(1), 'asha.new@example.com');
    await tester.tap(find.byKey(const ValueKey('save-profile-button')));
    await tester.pumpAndSettle();

    expect(find.text('Asha Updated'), findsOneWidget);
    expect(find.text('asha.new@example.com'), findsOneWidget);
    expect(find.text('Profile updated'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('session_email'), 'asha.new@example.com');
    expect(prefs.getString('demo_users'), contains('Asha Updated'));
    expect(prefs.getString('demo_users'), isNot(contains('asha@example.com')));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await startApp(tester);
    await openProfileTab(tester);

    expect(find.text('Asha Updated'), findsOneWidget);
    expect(find.text('asha.new@example.com'), findsOneWidget);

    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();

    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), 'asha@example.com');
    await tester.enterText(loginFields.at(1), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();
    expect(
      find.text('No account found for this email. Please register first.'),
      findsOneWidget,
    );

    await tester.enterText(loginFields.at(0), 'asha.new@example.com');
    await tester.enterText(loginFields.at(1), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back, Asha'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getString('session_email'), 'asha.new@example.com');
  });

  testWidgets('Profile opens application information with version and local data details', (tester) async {
    configureTestView(tester);
    SharedPreferences.setMockInitialValues({
      'session_email': 'demo@refundia.local',
    });
    await startApp(tester);
    await openProfileTab(tester);

    final infoButton = find.byKey(const ValueKey('app-info-button'));
    await scrollProfileTo(tester, infoButton);
    await tester.tap(infoButton);
    await tester.pumpAndSettle();

    expect(find.text('Application information'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('app-version'))).data,
      'Version 1.0.0',
    );
    expect(find.text('Offline Refund Awareness & Education'), findsOneWidget);
    expect(find.text('Works offline'), findsOneWidget);
    expect(find.text('Stored on this device'), findsOneWidget);
    expect(find.text('Educational use'), findsOneWidget);
    expect(find.text('No network services'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('app-info-button')), findsOneWidget);
  });

  testWidgets('Theme, text size, and logout confirmation apply, persist, and logout works', (tester) async {
    configureTestView(tester);
    SharedPreferences.setMockInitialValues({
      'session_email': 'demo@refundia.local',
    });
    await startApp(tester);
    await openProfileTab(tester);

    final themeSelector = find.byKey(const ValueKey('theme-mode-selector'));
    await scrollProfileTo(tester, themeSelector);
    expect(
      Theme.of(tester.element(themeSelector)).brightness,
      Brightness.light,
    );
    await tester.tap(
      find.descendant(of: themeSelector, matching: find.text('Dark')),
    );
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(themeSelector)).brightness, Brightness.dark);
    expect(
      (await SharedPreferences.getInstance()).getString('theme_mode'),
      'dark',
    );

    final textSizeSelector = find.byKey(const ValueKey('text-size-selector'));
    await scrollProfileTo(tester, textSizeSelector);
    expect(
      MediaQuery.textScalerOf(tester.element(textSizeSelector)).scale(10),
      closeTo(10, 0.001),
    );
    await tester.tap(
      find.descendant(of: textSizeSelector, matching: find.text('Large')),
    );
    await tester.pumpAndSettle();
    expect(
      MediaQuery.textScalerOf(tester.element(textSizeSelector)).scale(10),
      closeTo(11.5, 0.01),
    );
    expect(
      (await SharedPreferences.getInstance()).getString('text_size'),
      'large',
    );

    final confirmSwitch = find.byKey(const ValueKey('confirm-logout-switch'));
    await scrollProfileTo(tester, confirmSwitch);
    expect(tester.widget<SwitchListTile>(confirmSwitch).value, isFalse);
    await tester.tap(confirmSwitch);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(confirmSwitch).value, isTrue);
    expect(
      (await SharedPreferences.getInstance()).getBool('confirm_logout'),
      isTrue,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await startApp(tester);
    await openProfileTab(tester);

    await scrollProfileTo(tester, themeSelector);
    expect(Theme.of(tester.element(themeSelector)).brightness, Brightness.dark);
    await scrollProfileTo(tester, textSizeSelector);
    expect(
      MediaQuery.textScalerOf(tester.element(textSizeSelector)).scale(10),
      closeTo(11.5, 0.01),
    );
    await scrollProfileTo(tester, confirmSwitch);
    expect(tester.widget<SwitchListTile>(confirmSwitch).value, isTrue);

    final logoutButton = find.widgetWithText(FilledButton, 'Logout');
    await scrollProfileTo(tester, logoutButton);
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();
    expect(find.text('Log out?'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('session_email'),
      'demo@refundia.local',
    );

    await tester.tap(find.byKey(const ValueKey('cancel-logout-button')));
    await tester.pumpAndSettle();
    expect(find.text('Edit profile'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('session_email'),
      'demo@refundia.local',
    );

    await scrollProfileTo(tester, logoutButton);
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('confirm-logout-button')));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('session_email'),
      isNull,
    );
  });
}
