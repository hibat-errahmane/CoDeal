
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:codeal/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:codeal/features/auth/presentation/screens/onboarding_screen2.dart';
import 'package:codeal/features/auth/presentation/screens/onboarding_screen3.dart';
import 'package:codeal/features/auth/presentation/screens/role_selection_screen.dart';
import 'package:codeal/l10n/l10n.dart';

Widget _app({required Locale locale, String initialRoute = '/onboarding'}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    initialRoute: initialRoute,
    routes: {
      '/onboarding': (_) => const OnboardingScreen(),
      '/onboarding2': (_) => const OnboardingScreen2(),
      '/onboarding3': (_) => const OnboardingScreen3(),
      '/role': (_) => const RoleSelectionScreen(),
    },
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('onboarding screen 1 shows English and Arabic', (tester) async {
    await tester.pumpWidget(_app(locale: const Locale('en')));
    await tester.pumpAndSettle();
    expect(find.text('Discover deals'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('Discover deals'))),
        TextDirection.ltr);

    await tester.pumpWidget(_app(locale: const Locale('ar')));
    await tester.pumpAndSettle();
    expect(find.text('اكتشف الصفقات'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('اكتشف الصفقات'))),
        TextDirection.rtl);
  });

  testWidgets('onboarding screen 2 shows English and Arabic', (tester) async {
    await tester.pumpWidget(_app(locale: const Locale('en'), initialRoute: '/onboarding2'));
    await tester.pumpAndSettle();
    expect(find.text('Buy together to save more'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('Buy together to save more'))),
        TextDirection.ltr);

    await tester.pumpWidget(_app(locale: const Locale('ar'), initialRoute: '/onboarding2'));
    await tester.pumpAndSettle();
    expect(find.text('اشتروا معًا لتوفير أكثر'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('اشتروا معًا لتوفير أكثر'))),
        TextDirection.rtl);
  });

  testWidgets('onboarding screen 3 shows English and Arabic', (tester) async {
    await tester.pumpWidget(_app(locale: const Locale('en'), initialRoute: '/onboarding3'));
    await tester.pumpAndSettle();
    expect(find.text('Track group orders'), findsOneWidget);
    expect(find.text('Finish'), findsWidgets);
    expect(Directionality.of(tester.element(find.text('Track group orders'))),
        TextDirection.ltr);

    await tester.pumpWidget(_app(locale: const Locale('ar'), initialRoute: '/onboarding3'));
    await tester.pumpAndSettle();
    expect(find.text('تتبع طلبات المجموعة'), findsOneWidget);
    expect(find.text('إنهاء'), findsWidgets);
    expect(Directionality.of(tester.element(find.text('تتبع طلبات المجموعة'))),
        TextDirection.rtl);
  });

  testWidgets('role selection shows English and Arabic', (tester) async {
    await tester.pumpWidget(_app(locale: const Locale('en'), initialRoute: '/role'));
    await tester.pumpAndSettle();
    expect(find.text('Join CoDeal'), findsOneWidget);
    expect(find.text('How will you use CoDeal?'), findsOneWidget);
    expect(find.text('Customer'), findsOneWidget);
    expect(find.text('Seller'), findsOneWidget);
    expect(find.text('Continue as Customer'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('Join CoDeal'))),
        TextDirection.ltr);

    await tester.pumpWidget(_app(locale: const Locale('ar'), initialRoute: '/role'));
    await tester.pumpAndSettle();
    expect(find.text('انضم إلى CoDeal'), findsOneWidget);
    expect(find.text('كيف ستستخدم CoDeal؟'), findsOneWidget);
    expect(find.text('زبون'), findsOneWidget);
    expect(find.text('بائع'), findsOneWidget);
    expect(find.text('المتابعة كـ زبون'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('انضم إلى CoDeal'))),
        TextDirection.rtl);
  });

  testWidgets('onboarding navigation works and keeps Arabic across screens', (tester) async {
    await tester.pumpWidget(_app(locale: const Locale('ar')));
    await tester.pumpAndSettle();
    expect(find.text('اكتشف الصفقات'), findsOneWidget);

    await _tapVisible(tester, find.text('التالي'));
    expect(find.text('اشتروا معًا لتوفير أكثر'), findsOneWidget);

    await _tapVisible(tester, find.text('تخطي'));
    expect(find.text('تتبع طلبات المجموعة'), findsOneWidget);

    await _tapVisible(tester, find.text('إنهاء').last);
    expect(find.text('كيف ستستخدم CoDeal؟'), findsOneWidget);
    expect(find.text('المتابعة كـ زبون'), findsOneWidget);
  });

  testWidgets('onboarding next/skip/finish navigation works in English', (tester) async {
    await tester.pumpWidget(_app(locale: const Locale('en')));
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.text('Next'));
    expect(find.text('Buy together to save more'), findsOneWidget);

    await _tapVisible(tester, find.text('Next'));
    expect(find.text('Track group orders'), findsOneWidget);

    await _tapVisible(tester, find.text('Finish').last);
    expect(find.text('How will you use CoDeal?'), findsOneWidget);
  });
}
