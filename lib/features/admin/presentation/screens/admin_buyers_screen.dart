import 'package:flutter/material.dart';
import 'package:codeal/features/admin/presentation/screens/admin_users_screen.dart';
import 'package:codeal/l10n/l10n.dart';

class AdminBuyersScreen extends StatelessWidget {
  const AdminBuyersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminUsersScreen(
      role: 'customer',
      title: context.l10n.adminBuyerManagementTitle,
    );
  }
}
