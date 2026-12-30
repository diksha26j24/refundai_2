import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:refundia/app.dart';

Future<void> openLogin(WidgetTester tester) async {
  await tester.pumpWidget(const RefundiaApp());
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle();
}

Future<void> openRegister(WidgetTester tester) async {
  await tester.tap(find.text('Create an account'));
  await tester.pumpAndSettle();
}

Future<void> fillRegisterForm(
  WidgetTester tester, {
  String name = 'Asha Demo',
  String email = 'asha@example.com',
  String password = 'secret123',
}) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), name);
  await tester.enterText(fields.at(1), email);
  await tester.enterText(fields.at(2), password);
}

Future<void> registerAndOpenHome(
  WidgetTester tester, {
  String name = 'Asha Demo',
  String email = 'asha@example.com',
  String password = 'secret123',
}) async {
  await openLogin(tester);
  await openRegister(tester);
  await fillRegisterForm(tester, name: name, email: email, password: password);
  await tester.tap(find.text('Create Account'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Registration stores account locally and opens dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await registerAndOpenHome(tester);

    expect(find.text('Offline Refund Awareness & Education'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('session_email'), 'asha@example.com');
    final usersRaw = prefs.getString('demo_users');
    expect(usersRaw, isNotNull);
    expect(usersRaw, contains('asha@example.com'));
    expect(usersRaw, contains('Asha Demo'));
    expect(usersRaw, isNot(contains('secret123')));
  });

  testWidgets('Registered account can login after logout', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await registerAndOpenHome(tester);

    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();

    final prefBeforeLogin = await SharedPreferences.getInstance();
    expect(prefBeforeLogin.getString('session_email'), isNull);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'asha@example.com');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Offline Refund Awareness & Education'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('session_email'), 'asha@example.com');
  });

  testWidgets('Login shows validation for empty and invalid inputs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await openLogin(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump();

    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'not-an-email');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('Login shows clear errors for unknown email and wrong password', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await registerAndOpenHome(tester);

    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'unknown@example.com');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(
      find.text('No account found for this email. Please register first.'),
      findsOneWidget,
    );

    await tester.enterText(fields.at(0), 'asha@example.com');
    await tester.enterText(fields.at(1), 'wrongpassword');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect password. Please try again.'), findsOneWidget);
  });

  testWidgets('Password visibility control toggles', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await openLogin(tester);

    expect(find.byTooltip('Show password'), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(find.byTooltip('Show password'), findsOneWidget);
  });

  testWidgets('Registration validates inputs and rejects duplicate email', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await openLogin(tester);
    await openRegister(tester);

    await tester.tap(find.text('Create Account'));
    await tester.pump();

    expect(find.text('Name is required.'), findsOneWidget);
    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Asha Demo');
    await tester.enterText(fields.at(1), 'bad-email');
    await tester.enterText(fields.at(2), '123');
    await tester.tap(find.text('Create Account'));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters.'), findsOneWidget);

    await tester.enterText(fields.at(1), 'asha@example.com');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();
    await openRegister(tester);
    await fillRegisterForm(
      tester,
      name: 'Another User',
      email: 'ASHA@example.com',
      password: 'secret456',
    );
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );
  });
}
