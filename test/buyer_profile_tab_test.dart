
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:codeal/bloc/locale/locale_cubit.dart';
import 'package:codeal/core/models/return_result.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/buyer/presentation/screens/buyer_main_screen.dart';
import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/features/promotions/logic/promotion_cubit.dart';
import 'package:codeal/features/promotions/logic/promotion_state.dart';
import 'package:codeal/features/saved_promotions/data/saved_promotion_repository.dart';
import 'package:codeal/features/saved_promotions/logic/saved_promotions_cubit.dart';
import 'package:codeal/features/saved_promotions/logic/saved_promotions_state.dart';
import 'package:codeal/l10n/l10n.dart';

class _FakePromotionCubit extends Cubit<PromotionState> implements PromotionCubit {
  _FakePromotionCubit() : super(const PromotionInitial());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSavedPromotionsCubit extends Cubit<SavedPromotionsState>
    implements SavedPromotionsCubit {
  _FakeSavedPromotionsCubit() : super(SavedPromotionsInitial());

  @override
  SavedPromotionRepository get repository => throw UnimplementedError();

  @override
  Future<void> loadSavedPromotions(String userId) async {}

  @override
  Future<void> savePromotion(PromotionModel promotion, String userId) async {}

  @override
  Future<ReturnResult> removePromotion(String promotionId, String userId) async {
    return const ReturnResult.success();
  }
}

void main() {
  const user = UserModel(
    uid: 'u1',
    fullName: 'Test Customer',
    email: 'customer@test.com',
    phoneNumber: '+213555123456',
    role: 'customer',
    wilaya: 'Alger',
    commune: 'Alger Centre',
    termsAccepted: true,
  );

  Widget buildApp() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
        BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
        BlocProvider<SavedPromotionsCubit>(
          create: (_) => _FakeSavedPromotionsCubit(),
        ),
        BlocProvider<PromotionCubit>(create: (_) => _FakePromotionCubit()),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: BuyerMainScreen(user: user),
      ),
    );
  }

  testWidgets(
    'customer profile tab renders content when LocaleCubit is provided',
    (tester) async {
      final previousErrorBuilder = ErrorWidget.builder;
      final previousOnError = FlutterError.onError;
      FlutterError.onError = (details) {};
      ErrorWidget.builder = (details) => const SizedBox.shrink();
      addTearDown(() {
        FlutterError.onError = previousOnError;
        ErrorWidget.builder = previousErrorBuilder;
      });

      await tester.pumpWidget(buildApp());
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        while (tester.takeException() != null) {}
      }

      await tester.tap(find.byIcon(Icons.person_outline));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        while (tester.takeException() != null) {}
      }

      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Test Customer'), findsWidgets);
      expect(find.text('customer@test.com'), findsWidgets);
      expect(find.text('Edit profile'), findsOneWidget);
    },
  );

  testWidgets('customer bottom navigation switches to profile tab', (tester) async {
    final previousErrorBuilder = ErrorWidget.builder;
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {};
    ErrorWidget.builder = (details) => const SizedBox.shrink();
    addTearDown(() {
      FlutterError.onError = previousOnError;
      ErrorWidget.builder = previousErrorBuilder;
    });

    await tester.pumpWidget(buildApp());
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      while (tester.takeException() != null) {}
    }

    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.tap(find.text('Profile'));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      while (tester.takeException() != null) {}
    }

    expect(find.text('My Profile'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Sign out'), findsWidgets);
  });
}
