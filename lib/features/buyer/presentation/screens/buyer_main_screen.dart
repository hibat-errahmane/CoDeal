import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/buying_groups/presentation/providers/buying_groups_repository_scope.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_groups_screen.dart';
import 'package:codeal/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:codeal/features/buyer/presentation/screens/buyer_home_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/explore_screen.dart';
import 'package:codeal/features/saved_promotions/presentation/saved_promotions_screen.dart';
import 'package:codeal/bloc/locale/locale_cubit.dart';
import 'package:codeal/l10n/l10n.dart';
import 'package:codeal/widgets/language_selector.dart';
import 'package:codeal/features/notifications/presentation/notification_bell.dart';

class BuyerMainScreen extends StatefulWidget {
  final UserModel user;

  const BuyerMainScreen({super.key, required this.user});

  @override
  State<BuyerMainScreen> createState() => _BuyerMainScreenState();
}

class _BuyerMainScreenState extends State<BuyerMainScreen> {
  int _selectedIndex = 0;

  void _openExplore() {
    if (!mounted) return;
    setState(() => _selectedIndex = 1);
  }

  void _onTabSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = <Widget>[
      BuyerHomeScreen(user: widget.user, onOpenExplore: _openExplore),

      ExploreScreen(user: widget.user),

      SavedPromotionsScreen(userId: widget.user.uid),

      BuyingGroupsRepositoryNavigator(
        user: widget.user,
        child: const BuyingGroupsScreen(),
      ),

      _BuyerProfileTab(user: widget.user),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onTabSelected,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE6F1EB),
        elevation: 0,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.search),
            label: l10n.navExplore,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bookmark_border),
            selectedIcon: const Icon(Icons.bookmark),
            label: l10n.navSaved,
          ),
          NavigationDestination(
            icon: const Icon(Icons.groups_outlined),
            selectedIcon: const Icon(Icons.groups),
            label: l10n.navMyGroups,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

class _BuyerProfileTab extends StatelessWidget {
  final UserModel user;

  const _BuyerProfileTab({required this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentLocale = context.watch<LocaleCubit>().state.languageCode;
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          l10n.myProfile,
          style: const TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),

        actions: [
          NotificationBell(userId: user.uid),
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout_rounded, color: AppColors.primary),

            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.signOutConfirmTitle),
                  content: Text(l10n.signOutConfirmMessage),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: Text(l10n.cancel),
                    ),

                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: Text(l10n.signOut),
                    ),
                  ],
                ),
              );

              if (confirmed == true && context.mounted) {
                context.read<AuthCubit>().signOut();
              }
            },
          ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [
          Container(
            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),

            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: const Color(0xFFE6F1EB),

                  backgroundImage: user.photoUrl != null
                      ? NetworkImage(user.photoUrl!)
                      : null,

                  child: user.photoUrl == null
                      ? Text(
                          user.fullName.isNotEmpty
                              ? user.fullName[0].toUpperCase()
                              : '?',

                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        )
                      : null,
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        user.email,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textGrey,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),

                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F1EB),
                          borderRadius: BorderRadius.circular(6),
                        ),

                        child: Text(
                          user.isSeller
                              ? l10n.sellerAccount
                              : l10n.buyerAccount,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),

            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    l10n.editProfile,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),

                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textGrey,
                  ),

                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const EditProfileScreen(),
                      ),
                    );
                  },
                ),

                const Divider(height: 1, indent: 16, endIndent: 16),

                ListTile(
                  leading: const Icon(Icons.language, color: AppColors.primary),
                  title: Text(
                    l10n.language,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    currentLocale == 'ar' ? l10n.arabic : l10n.english,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textGrey,
                  ),
                  onTap: () => showLanguagePickerSheet(context),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(
                    Icons.phone_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(l10n.phoneNumber),
                  subtitle: Text(
                    user.phoneNumber.isEmpty ? l10n.notSet : user.phoneNumber,
                  ),
                ),

                if (user.wilaya != null && user.wilaya!.isNotEmpty) ...[
                  const Divider(height: 1, indent: 16, endIndent: 16),

                  ListTile(
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primary,
                    ),
                    title: Text(l10n.location),
                    subtitle: Text('${user.commune ?? ''}, ${user.wilaya}'),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 48,

            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout, color: Colors.red),
              label: Text(
                l10n.signOut,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),

              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),

              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l10n.signOutConfirmTitle),
                    content: Text(l10n.signOutConfirmMessage),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: Text(l10n.cancel),
                      ),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),

                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: Text(l10n.signOut),
                      ),
                    ],
                  ),
                );

                if (confirmed == true && context.mounted) {
                  context.read<AuthCubit>().signOut();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
