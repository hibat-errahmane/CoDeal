import 'package:codeal/features/promotions/logic/promotion_cubit.dart';
import 'package:codeal/features/promotions/logic/seller_promotion_cubit.dart';
import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/promotions/data/repositories/promotion_repo_abstract.dart';
import 'package:codeal/features/seller/presentation/screens/seller_main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const user = UserModel(
    uid: 'seller-1',
    fullName: 'Test Seller',
    email: 'seller@example.com',
    phoneNumber: '',
    role: 'seller',
    termsAccepted: true,
  );

  testWidgets(
    'bottom navigation stays available when creating a promotion',
    (tester) async {
      final repository = _UnusedPromotionRepository();

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => PromotionCubit(repository: repository),
            ),
            BlocProvider(
              create: (_) => SellerPromotionCubit(
                sellerId: user.uid,
                repository: repository,
              ),
            ),
          ],
          child: const MaterialApp(home: SellerMainScreen(user: user)),
        ),
      );

      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Promotions'),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('Create promotion'));
      await tester.pump();

      expect(find.text('SELLER WORKSPACE'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Dashboard'),
        ),
      );
      await tester.pump();
      expect(find.text('SELLER WORKSPACE'), findsNothing);

      await tester.scrollUntilVisible(
        find.text('Create Promotion'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Create Promotion'));
      await tester.pump();

      expect(find.text('SELLER WORKSPACE'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavigationBar),
          matching: find.text('Promotions'),
        ),
      );
      await tester.pump();
      expect(find.text('SELLER WORKSPACE'), findsNothing);
    },
  );
}

class _UnusedPromotionRepository implements AbstractPromotionRepo {
  @override
  Future<String> createPromotion(PromotionModel promotion) =>
      throw UnimplementedError();

  @override
  Future<void> deletePromotion(String promotionId, String sellerId) =>
      throw UnimplementedError();

  @override
  Future<List<PromotionModel>> getAvailablePromotions() async => [];

  @override
  Future<List<PromotionModel>> getFeaturedPromotions() async => [];

  @override
  Future<PromotionModel> getPromotionById(String id) =>
      throw UnimplementedError();

  @override
  Future<List<PromotionModel>> getPromotions() async => [];

  @override
  Future<List<PromotionModel>> getPromotionsByCategory(String category) async =>
      [];

  @override
  Future<List<PromotionModel>> getSellerPromotions(String sellerId) async => [];

  @override
  Future<void> setPromotionActive(
    String promotionId,
    String sellerId,
    bool isActive,
  ) => throw UnimplementedError();

  @override
  Future<void> updatePromotion(PromotionModel promotion) =>
      throw UnimplementedError();

  @override
  Stream<List<PromotionModel>> watchPromotions() => const Stream.empty();

  @override
  Stream<PromotionModel> watchPromotionById(String id) => const Stream.empty();

  @override
  Stream<List<PromotionModel>> watchSellerPromotions(String sellerId) =>
      const Stream.empty();
}
