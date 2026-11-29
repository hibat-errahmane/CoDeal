import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/buying_group.dart';
import '../../repositories/buying_group_repository.dart';
import '../../repositories/seller_promotion_repository.dart';
import '../../widgets/buying_group_components.dart';
import '../groups/buying_groups_screen.dart';
import 'seller_workspace_shell.dart';

class AppRoleSwitchButton extends StatelessWidget {
  const AppRoleSwitchButton({super.key, required this.isSellerWorkspace});

  final bool isSellerWorkspace;

  @override
  Widget build(BuildContext context) {
    return RoleSwitchChip(
      isSellerWorkspace: isSellerWorkspace,
      onSwitch: () {
        final groupRepo = context.read<BuyingGroupRepository>();
        final promoRepo = context.read<SellerPromotionRepository>();
        if (isSellerWorkspace) {
          groupRepo.switchActor(
            const GroupActor(id: 'demo_buyer', name: 'Demo Buyer'),
          );
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(builder: (_) => const BuyingGroupsScreen()),
            (route) => false,
          );
        } else {
          final profile = promoRepo.businessProfile;
          groupRepo.switchActor(
            GroupActor(id: profile.sellerId, name: profile.storeName),
          );
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute<void>(
              builder: (_) => const SellerWorkspaceShell(initialTab: 0),
            ),
            (route) => false,
          );
        }
      },
    );
  }
}
