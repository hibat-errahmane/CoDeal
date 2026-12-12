import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';
import 'package:codeal/features/buying_groups/data/repositories/firestore_buying_group_repository.dart';
import 'package:codeal/features/promotions/data/repositories/firestore_seller_promotion_repository.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';

class BuyingGroupsRepositoryScope extends StatelessWidget {
  const BuyingGroupsRepositoryScope({
    super.key,
    required this.user,
    required this.child,
    this.promotionRepository,
    this.buyingGroupRepository,
  });

  final UserModel user;
  final Widget child;
  final SellerPromotionRepository? promotionRepository;
  final BuyingGroupRepository? buyingGroupRepository;

  @override
  Widget build(BuildContext context) {
    final actor = GroupActor(id: user.uid, name: user.fullName);
    final profile = SellerBusinessProfile(
      sellerId: user.uid,
      ownerName: user.fullName,
      storeName: user.storeName?.trim().isNotEmpty == true
          ? user.storeName!.trim()
          : user.fullName,
      category: user.storeCategory ?? '',
      description: user.storeDescription ?? '',
      email: user.email,
      phone: user.phoneNumber,
      address: user.storeAddress ?? '',
      wilaya: user.wilaya ?? '',
      city: user.commune ?? '',
      website: user.storeWebsite ?? '',
      verificationState: BusinessVerificationState.unverified,
    );

    final injectedPromotions = promotionRepository;
    final injectedGroups = buyingGroupRepository;

    return MultiProvider(
      providers: [
        if (injectedPromotions != null)
          ChangeNotifierProvider<SellerPromotionRepository>.value(
            value: injectedPromotions,
          )
        else
          ChangeNotifierProvider<SellerPromotionRepository>(
            create: (_) =>
                FirestoreSellerPromotionRepository(businessProfile: profile),
          ),
        if (injectedGroups != null)
          ChangeNotifierProvider<BuyingGroupRepository>.value(
            value: injectedGroups,
          )
        else
          ChangeNotifierProvider<BuyingGroupRepository>(
            create: (context) => FirestoreBuyingGroupRepository(
              actor: actor,
              promotions: context.read<SellerPromotionRepository>(),
            ),
          ),
      ],
      child: Builder(
        builder: (context) => BlocProvider<BuyingGroupCubit>(
          create: (_) => BuyingGroupCubit(
            repository: context.read<BuyingGroupRepository>(),
          ),
          child: child,
        ),
      ),
    );
  }
}

class BuyingGroupsRepositoryNavigator extends StatelessWidget {
  const BuyingGroupsRepositoryNavigator({
    super.key,
    required this.user,
    required this.child,
  });

  final UserModel user;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BuyingGroupsRepositoryScope(
      user: user,
      child: Navigator(
        onGenerateRoute: (settings) =>
            MaterialPageRoute<void>(settings: settings, builder: (_) => child),
      ),
    );
  }
}
