
import 'package:flutter/material.dart';
import 'package:codeal/features/admin/presentation/screens/admin_users_screen.dart';

class AdminSellersScreen extends StatelessWidget {
  const AdminSellersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminUsersScreen(
      role: 'seller',
      title: 'Sellers Management',
    );
  }
}
