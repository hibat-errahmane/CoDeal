
import 'package:flutter/material.dart';
import 'package:codeal/features/admin/presentation/screens/admin_users_screen.dart';

class AdminBuyersScreen extends StatelessWidget {
  const AdminBuyersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminUsersScreen(
      role: 'customer',
      title: 'Buyers Management',
    );
  }
}
