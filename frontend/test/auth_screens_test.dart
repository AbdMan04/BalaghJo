// Widget tests for the signed-out flow: the welcome screen's road sign and
// its two ways in, the sign-in form's validation, and layout on a small
// phone in Arabic with large text.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:balaghjo/core/locale_state.dart';
import 'package:balaghjo/core/strings.dart';
import 'package:balaghjo/core/theme.dart';
import 'package:balaghjo/state/auth_state.dart';
import 'package:balaghjo/ui/auth/login_screen.dart';
import 'package:balaghjo/ui/auth/onboarding_screen.dart';
import 'package:balaghjo/ui/auth/register_screen.dart';

Future<LocaleState> _pumpAuth(
  WidgetTester tester,
  Widget home, {
  bool arabic = false,
  bool reduceMotion = true,
  double textScale = 1,
}) async {
  SharedPreferences.setMockInitialValues({'locale': arabic ? 'ar' : 'en'});
  final locale = LocaleState();
  await locale.bootstrap();
  await tester.pumpWidget(MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: locale),
      ChangeNotifierProvider(create: (_) => AuthState()),
    ],
    child: MaterialApp(
      theme: buildAppTheme(),
      locale: locale.locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reduceMotion,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: home,
    ),
  ));
  await tester.pumpAndSettle();
  return locale;
}

void _usePhone(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = size * 2;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('welcome sign steps through report, record, change',
      (tester) async {
    _usePhone(tester, const Size(393, 852));
    final locale =
        await _pumpAuth(tester, const OnboardingScreen(), reduceMotion: false);
    String t(String key) => AppStrings.ofLocaleState(locale, key);

    expect(find.text('REPORT'), findsOneWidget);
    expect(find.text('بلِّغ'), findsOneWidget);
    expect(find.text(t('onb.report')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 3700));
    await tester.pumpAndSettle();
    expect(find.text('RECORD'), findsOneWidget);
    expect(find.text(t('onb.record')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 3700));
    await tester.pumpAndSettle();
    expect(find.text('CHANGE'), findsOneWidget);
    expect(find.text(t('onb.change')), findsOneWidget);

    // The sign stops on the last step.
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('CHANGE'), findsOneWidget);
  });

  testWidgets('welcome sign stays put when the system reduces motion',
      (tester) async {
    _usePhone(tester, const Size(393, 852));
    await _pumpAuth(tester, const OnboardingScreen());
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('REPORT'), findsOneWidget);
  });

  testWidgets('welcome buttons open create account and sign in',
      (tester) async {
    _usePhone(tester, const Size(393, 852));
    final locale = await _pumpAuth(tester, const OnboardingScreen());
    String t(String key) => AppStrings.ofLocaleState(locale, key);

    await tester.tap(find.text(t('register.create_account')));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(t('login.sign_in')));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  for (final arabic in [false, true]) {
    testWidgets(
        'sign in with empty fields shows what is missing '
        '(${arabic ? 'ar' : 'en'})', (tester) async {
      _usePhone(tester, const Size(393, 852));
      final locale =
          await _pumpAuth(tester, const LoginScreen(), arabic: arabic);
      String t(String key) => AppStrings.ofLocaleState(locale, key);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text(t('login.enter_phone')), findsOneWidget);
      expect(find.text(t('common.required')), findsOneWidget);
    });
  }

  testWidgets('create account flags each invalid field', (tester) async {
    _usePhone(tester, const Size(393, 852));
    final locale = await _pumpAuth(tester, const RegisterScreen());
    String t(String key) => AppStrings.ofLocaleState(locale, key);

    await tester.enterText(find.byType(TextFormField).first, '0612345678');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(t('login.invalid_phone')), findsOneWidget);
    expect(find.text(t('common.required')), findsNWidgets(2));
    expect(find.text(t('register.password_min')), findsOneWidget);
  });

  for (final arabic in [false, true]) {
    testWidgets(
        'sign-in and create-account headers start at the same edge '
        '(${arabic ? 'ar' : 'en'})', (tester) async {
      const width = 393.0;
      _usePhone(tester, const Size(width, 852));
      // Expected inset: the header column's start padding plus the title's.
      const inset = 24.0;
      for (final (screen, titleKey) in [
        (const LoginScreen(), 'login.welcome_back'),
        (const RegisterScreen(), 'register.create_account'),
      ]) {
        // The test font draws every glyph a full em wide; half-size text
        // makes the header narrower than the screen, as real fonts do, so a
        // header that shrinks to its text would show up as centered.
        final locale =
            await _pumpAuth(tester, screen, arabic: arabic, textScale: 0.5);
        final title =
            find.text(AppStrings.ofLocaleState(locale, titleKey)).first;
        if (arabic) {
          expect(tester.getTopRight(title).dx, width - inset,
              reason: '$titleKey should end at the right edge');
        } else {
          expect(tester.getTopLeft(title).dx, inset,
              reason: '$titleKey should start at the left edge');
        }
      }
    });
  }

  for (final screen in const <Widget>[
    OnboardingScreen(),
    LoginScreen(),
    RegisterScreen(),
  ]) {
    testWidgets('${screen.runtimeType} fits a small phone in Arabic',
        (tester) async {
      _usePhone(tester, const Size(320, 568));
      await _pumpAuth(tester, screen, arabic: true, textScale: 1.3);
      expect(tester.takeException(), isNull);
    });
  }
}
