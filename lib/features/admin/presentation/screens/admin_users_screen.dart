import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/admin/presentation/widgets/admin_widgets.dart';
import 'package:codeal/features/notifications/data/repositories/notification_repository.dart';
import 'package:codeal/l10n/l10n.dart';

class AdminUsersScreen extends StatefulWidget {
  final String role;
  final String title;

  const AdminUsersScreen({super.key, required this.role, required this.title});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return AdminEmptyState(message: l10n.adminLoadAccountsError);
        }

        final docs = (snapshot.data?.docs ?? []).where((doc) {
          final role = (doc.data()['role'] ?? '').toString().toLowerCase();

          if (widget.role == 'customer') {
            return role == 'customer' || role == 'buyer';
          }

          return role == widget.role;
        }).toList();

        final query = _searchController.text.trim().toLowerCase();

        final filteredDocs = docs.where((doc) {
          final data = doc.data();

          final name = (data['fullName'] ?? '').toString().toLowerCase();

          final email = (data['email'] ?? '').toString().toLowerCase();

          final phone = (data['phoneNumber'] ?? '').toString().toLowerCase();

          return name.contains(query) ||
              email.contains(query) ||
              phone.contains(query);
        }).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AdminSectionTitle(
                    title: widget.title,
                    subtitle: l10n.adminAccountsSubtitle(
                      widget.role == 'seller'
                          ? l10n.adminSellersTab
                          : l10n.adminBuyersTab,
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: l10n.adminSearchAccounts,
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    l10n.adminAccountsFound(filteredDocs.length),
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child:
                  snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : filteredDocs.isEmpty
                  ? AdminEmptyState(message: l10n.adminNoAccountsFound)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                      itemCount: filteredDocs.length,
                      itemBuilder: (context, index) {
                        final doc = filteredDocs[index];

                        return _UserCard(data: doc.data(), uid: doc.id);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _UserCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String uid;

  const _UserCard({required this.data, required this.uid});

  Future<void> _changeStatus(BuildContext context, bool suspended) async {
    final l10n = context.l10n;
    final name = (data['fullName'] ?? l10n.adminUnknownUser).toString();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          suspended
              ? ctx.l10n.adminSuspendAccountQuestion
              : ctx.l10n.adminReactivateAccountQuestion,
        ),
        content: Text(
          suspended
              ? ctx.l10n.adminConfirmSuspendAccount(name)
              : ctx.l10n.adminConfirmRestoreAccount(name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: suspended ? Colors.red : AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(
              suspended ? ctx.l10n.adminSuspend : ctx.l10n.adminReactivate,
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      final ref = FirebaseFirestore.instance.collection('users').doc(uid);

      if (suspended) {
        await ref.update({
          'isSuspended': true,
          'suspensionReason': 'Suspended by administrator',
          'suspendedAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await ref.update({
          'isSuspended': false,
          'suspensionReason': FieldValue.delete(),
          'suspendedAt': FieldValue.delete(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      // Only reached when the update above succeeded. Not awaited, and it
      // never throws, so it cannot block or undo the status change.
      final adminId = FirebaseAuth.instance.currentUser?.uid;
      if (adminId != null) {
        unawaited(
          NotificationRepository().notifyAccountStatus(
            userId: uid,
            actorId: adminId,
          ),
        );
      }

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            suspended
                ? context.l10n.adminAccountSuspendedSuccess
                : context.l10n.adminAccountReactivatedSuccess,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.adminUnableToUpdateAccount(e.toString())),
        ),
      );
    }
  }

  void _showDetails(BuildContext context) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          (data['fullName'] ?? ctx.l10n.adminAccountDetails).toString(),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detail(ctx, l10n.emailLabel, data['email']),
            _detail(ctx, l10n.adminPhone, data['phoneNumber']),
            _detail(ctx, l10n.adminRole, data['role']),
            _detail(ctx, l10n.wilayaLabel, data['wilaya']),
            _detail(ctx, l10n.adminCommune, data['commune']),
            _detail(ctx, l10n.adminStore, data['storeName']),
            _detail(
              ctx,
              l10n.adminStatus,
              data['isSuspended'] == true ? l10n.adminSuspended : l10n.active,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.l10n.close),
          ),
        ],
      ),
    );
  }

  Widget _detail(BuildContext context, String label, dynamic value) {
    final text = value == null || value.toString().isEmpty
        ? context.l10n.adminNotProvided
        : value.toString();

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 75,
            child: Text(
              '$label:',
              style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = (data['fullName'] ?? l10n.adminUnknownUser).toString();
    final email = (data['email'] ?? '').toString();
    final suspended = data['isSuspended'] == true;

    final photo = (data['photoUrl'] ?? '').toString();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AdminCard(
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFFE6F1EB),
                  backgroundImage: photo.startsWith('http')
                      ? NetworkImage(photo)
                      : null,
                  child: !photo.startsWith('http')
                      ? const Icon(Icons.person, color: AppColors.primary)
                      : null,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ),

                AdminStatusBadge(active: !suspended),
              ],
            ),

            const Divider(height: 24),

            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _showDetails(context),
                    icon: const Icon(Icons.visibility_outlined),
                    label: Text(l10n.adminDetails),
                  ),
                ),

                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _changeStatus(context, !suspended),
                    icon: Icon(
                      suspended
                          ? Icons.check_circle_outline
                          : Icons.block_outlined,
                    ),
                    label: Text(
                      suspended ? l10n.adminReactivate : l10n.adminSuspend,
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: suspended
                          ? AppColors.primary
                          : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
