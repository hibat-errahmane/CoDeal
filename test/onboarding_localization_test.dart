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
    expect(
      Directionality.of(tester.element(find.text('Discover deals'))),
      TextDirection.ltr,
    );

    await tester.pumpWidget(_app(locale: const Locale('ar')));
    await tester.pumpAndSettle();
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(find.text(ar.onboardingDiscoverDealsTitle), findsOneWidget);
    expect(find.text(ar.next), findsOneWidget);
    expect(find.text(ar.skip), findsOneWidget);
    expect(
      Directionality.of(
        tester.element(find.text(ar.onboardingDiscoverDealsTitle)),
      ),
      TextDirection.rtl,
    );
  });

  testWidgets('onboarding screen 2 shows English and Arabic', (tester) async {
    final en = lookupAppLocalizations(const Locale('en'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    await tester.pumpWidget(
      _app(locale: const Locale('en'), initialRoute: '/onboarding2'),
    );
    await tester.pumpAndSettle();
    expect(find.text(en.onboardingBuyTogetherTitle), findsOneWidget);
    expect(find.text(en.next), findsOneWidget);

    await tester.pumpWidget(
      _app(locale: const Locale('ar'), initialRoute: '/onboarding2'),
    );
    await tester.pumpAndSettle();
    expect(find.text(ar.onboardingBuyTogetherTitle), findsOneWidget);
    expect(find.text(ar.next), findsOneWidget);
    expect(
      Directionality.of(
        tester.element(find.text(ar.onboardingBuyTogetherTitle)),
      ),
      TextDirection.rtl,
    );
  });

  testWidgets('onboarding screen 3 shows English and Arabic', (tester) async {
    final en = lookupAppLocalizations(const Locale('en'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    await tester.pumpWidget(
      _app(locale: const Locale('en'), initialRoute: '/onboarding3'),
    );
    await tester.pumpAndSettle();
    expect(find.text(en.onboardingTrackOrdersTitle), findsOneWidget);
    expect(find.text(en.finish), findsOneWidget);

    await tester.pumpWidget(
      _app(locale: const Locale('ar'), initialRoute: '/onboarding3'),
    );
    await tester.pumpAndSettle();
    expect(find.text(ar.onboardingTrackOrdersTitle), findsOneWidget);
    expect(find.text(ar.finish), findsOneWidget);
    expect(
      Directionality.of(
        tester.element(find.text(ar.onboardingTrackOrdersTitle)),
      ),
      TextDirection.rtl,
    );
  });

  testWidgets('role selection shows English and Arabic', (tester) async {
    final en = lookupAppLocalizations(const Locale('en'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    await tester.pumpWidget(
      _app(locale: const Locale('en'), initialRoute: '/role'),
    );
    await tester.pumpAndSettle();
    expect(find.text(en.roleJoinCoDeal), findsOneWidget);
    expect(find.text(en.roleHowWillYouUse), findsOneWidget);
    expect(find.text(en.roleCustomer), findsOneWidget);
    expect(find.text(en.roleSeller), findsOneWidget);

    await tester.pumpWidget(
      _app(locale: const Locale('ar'), initialRoute: '/role'),
    );
    await tester.pumpAndSettle();
    expect(find.text(ar.roleJoinCoDeal), findsOneWidget);
    expect(find.text(ar.roleHowWillYouUse), findsOneWidget);
    expect(find.text(ar.roleCustomer), findsOneWidget);
    expect(find.text(ar.roleSeller), findsOneWidget);
  });

  testWidgets('skip from onboarding screen 1 goes to role selection', (
    tester,
  ) async {
    final en = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(_app(locale: const Locale('en')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text(en.skip));
    expect(find.text(en.roleHowWillYouUse), findsOneWidget);
    expect(find.byType(RoleSelectionScreen), findsOneWidget);
  });

  testWidgets('skip from onboarding screen 2 goes to role selection', (
    tester,
  ) async {
    final en = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      _app(locale: const Locale('en'), initialRoute: '/onboarding2'),
    );
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text(en.skip));
    expect(find.text(en.roleHowWillYouUse), findsOneWidget);
  });

  testWidgets('skip from onboarding screen 3 goes to role selection', (
    tester,
  ) async {
    final en = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(
      _app(locale: const Locale('en'), initialRoute: '/onboarding3'),
    );
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text(en.skip));
    expect(find.text(en.roleHowWillYouUse), findsOneWidget);
  });

  testWidgets('next/finish onboarding navigation works in English', (
    tester,
  ) async {
    final en = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(_app(locale: const Locale('en')));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text(en.next));
    expect(find.text(en.onboardingBuyTogetherTitle), findsOneWidget);
    await _tapVisible(tester, find.text(en.next));
    expect(find.text(en.onboardingTrackOrdersTitle), findsOneWidget);
    await _tapVisible(tester, find.text(en.finish).last);
    expect(find.text(en.roleHowWillYouUse), findsOneWidget);
  });
}
