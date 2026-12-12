import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';
import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/features/promotions/data/repositories/promotion_repo_abstract.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/promotions/logic/promotion_cubit.dart';
import 'package:codeal/features/promotions/logic/seller_promotion_cubit.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/seller/presentation/screens/seller_main_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/dummy_buying_group_repository.dart';
import 'support/dummy_seller_promotion_repository.dart';

void main() {
  const user = UserModel(
    uid: 'seller-1',
    fullName: 'Test Seller',
    email: 'seller@example.com',
    phoneNumber: '',
    role: 'seller',
    termsAccepted: true,
  );

  testWidgets('bottom navigation stays available when creating a promotion', (
    tester,
  ) async {
    final repository = _UnusedPromotionRepository();
    final promotions = DummySellerPromotionRepository();
    final groups = DummyBuyingGroupRepository(promotions: promotions);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => PromotionCubit(repository: repository)),
          BlocProvider(
            create: (_) => SellerPromotionCubit(
              sellerId: user.uid,
              repository: repository,
            ),
          ),
        ],
        child: MaterialApp(
          home: SellerMainScreen(
            user: user,
            promotionRepository: promotions as SellerPromotionRepository,
            buyingGroupRepository: groups as BuyingGroupRepository,
          ),
        ),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Create Promotion'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Create Promotion'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('SELLER WORKSPACE'), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsOneWidget);
  });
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
