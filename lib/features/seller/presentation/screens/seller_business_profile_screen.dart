import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_components.dart';
import 'package:codeal/features/seller/presentation/screens/seller_workspace_shell.dart';
import 'package:codeal/l10n/l10n.dart';
import 'package:codeal/widgets/language_selector.dart';

class SellerBusinessProfileScreen extends StatelessWidget {
  const SellerBusinessProfileScreen({super.key, this.onSwitchTab});

  final ValueChanged<int>? onSwitchTab;

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.logOut),
        content: Text(l10n.logOutSellerConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: BuyingGroupColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(l10n.logOut),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      Navigator.of(
        context,
        rootNavigator: true,
      ).popUntil((route) => route.isFirst);
      context.read<AuthCubit>().signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final promoRepo = context.watch<SellerPromotionRepository>();
    final groupRepo = context.watch<BuyingGroupRepository>();
    final profile = promoRepo.businessProfile;
    final sellerPromos = promoRepo.promotionsForSeller(profile.sellerId);
    final activePromos = sellerPromos.where((p) => p.isLive).toList();
    final promoIds = sellerPromos.map((p) => p.id).toSet();
    final sellerGroups = groupRepo.groups
        .where((g) => promoIds.contains(g.promotionId))
        .toList();
    final totalBuyers = sellerGroups.fold<int>(
      0,
      (sum, g) => sum + g.activeParticipantCount,
    );

    final verificationLabel = switch (profile.verificationState) {
      BusinessVerificationState.verified => l10n.businessVerificationState(
        l10n.sellerVerifiedBadge,
      ),
      BusinessVerificationState.inReview => l10n.businessVerificationState(
        l10n.sellerInReview,
      ),
      BusinessVerificationState.changesRequired =>
        l10n.businessVerificationState(l10n.sellerChangesRequired),
      BusinessVerificationState.unverified => l10n.businessVerificationState(
        l10n.sellerStartVerification,
      ),
    };

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.businessProfileTitle,
              style: const TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerWorkspaceHeader,
              style: const TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: BuyingGroupColors.ink),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SellerEditProfileScreen(),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: BuyingGroupColors.green,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.spa_outlined,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.storeName,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: BuyingGroupColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.verified_outlined,
                          size: 14,
                          color: BuyingGroupColors.green,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          profile.verificationState ==
                                  BusinessVerificationState.verified
                              ? l10n.sellerVerifiedBusiness
                              : l10n.sellerPendingVerification,
                          style: const TextStyle(
                            fontSize: 12,
                            color: BuyingGroupColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: BuyingGroupColors.greenTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                profile.category,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.greenDark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            profile.description,
            style: const TextStyle(
              fontSize: 13,
              color: BuyingGroupColors.muted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              _StatBox(
                value: '${activePromos.length}',
                label: l10n.sellerActivePromotions,
              ),
              const SizedBox(width: 10),
              _StatBox(
                value: '${sellerGroups.length}',
                label: l10n.sellerGroups,
              ),
              const SizedBox(width: 10),
              _StatBox(
                value: '$totalBuyers',
                label: l10n.sellerParticipatingBuyers,
              ),
            ],
          ),
          const SizedBox(height: 14),

          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sellerBusinessDetails,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                _DetailRow(icon: Icons.email_outlined, text: profile.email),
                const SizedBox(height: 8),
                _DetailRow(icon: Icons.phone_outlined, text: profile.phone),
                const SizedBox(height: 8),
                _DetailRow(
                  icon: Icons.location_on_outlined,
                  text: profile.address,
                ),
                const SizedBox(height: 8),
                _DetailRow(
                  icon: Icons.language_outlined,
                  text: profile.website,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          SurfaceCard(
            onTap: () => onSwitchTab?.call(1),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: BuyingGroupColors.greenTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.local_offer_outlined,
                    color: BuyingGroupColors.green,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.managePromotions,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: BuyingGroupColors.ink,
                        ),
                      ),
                      Text(
                        l10n.yourActivePromosCount(activePromos.length),
                        style: const TextStyle(
                          fontSize: 11,
                          color: BuyingGroupColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: BuyingGroupColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 12),

          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                _MenuRow(
                  icon: Icons.language,
                  label: l10n.language,
                  onTap: () => showLanguagePickerSheet(context),
                ),
                const Divider(height: 1),
                _MenuRow(
                  icon: Icons.notifications_none,
                  label: l10n.notifications,
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.notificationsEnabled)),
                  ),
                ),
                const Divider(height: 1),
                _MenuRow(
                  icon: Icons.settings_outlined,
                  label: l10n.settings,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SellerEditProfileScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                _MenuRow(
                  icon: Icons.help_outline,
                  label: l10n.helpAndSupport,
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.sellerContactSupportEmail)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          SurfaceCard(
            onTap: () => _confirmSignOut(context),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: BuyingGroupColors.redTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.logout,
                    color: BuyingGroupColors.red,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.logOut,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: BuyingGroupColors.red,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: BuyingGroupColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Center(
            child: Text(
              l10n.sellerBusinessWorkspaceSummary(profile.storeName),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                color: BuyingGroupColors.muted,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) {
                    switch (profile.verificationState) {
                      case BusinessVerificationState.verified:
                        return const BusinessVerifiedScreen();
                      case BusinessVerificationState.inReview:
                        return const VerificationStatusScreen();
                      case BusinessVerificationState.changesRequired:
                        return const UpdateDocumentsScreen();
                      case BusinessVerificationState.unverified:
                        return const BusinessVerificationFormScreen();
                    }
                  },
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                verificationLabel,
                style: const TextStyle(
                  color: BuyingGroupColors.greenDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  const _StatBox({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SurfaceCard(
        padding: const EdgeInsets.all(12),
        child: SizedBox(
          height: 62,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: BuyingGroupColors.ink,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: BuyingGroupColors.muted,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: BuyingGroupColors.green),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 12, color: BuyingGroupColors.ink),
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: BuyingGroupColors.greenTint,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: BuyingGroupColors.green),
        ),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: BuyingGroupColors.ink,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: BuyingGroupColors.muted,
          size: 18,
        ),
        onTap: onTap,
      ),
    );
  }
}

class SellerEditProfileScreen extends StatefulWidget {
  const SellerEditProfileScreen({super.key});

  @override
  State<SellerEditProfileScreen> createState() =>
      _SellerEditProfileScreenState();
}

class _SellerEditProfileScreenState extends State<SellerEditProfileScreen> {
  late TextEditingController _ownerController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _storeNameController;
  late TextEditingController _descController;
  late TextEditingController _categoryController;
  late TextEditingController _websiteController;
  late TextEditingController _addressController;
  late String _wilaya;
  late String _city;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<SellerPromotionRepository>().businessProfile;
    _ownerController = TextEditingController(text: p.ownerName);
    _emailController = TextEditingController(text: p.email);
    _phoneController = TextEditingController(text: p.phone);
    _storeNameController = TextEditingController(text: p.storeName);
    _descController = TextEditingController(text: p.description);
    _categoryController = TextEditingController(text: p.category);
    _websiteController = TextEditingController(text: p.website);
    _addressController = TextEditingController(text: p.address);
    _wilaya = p.wilaya;
    _city = p.city;
  }

  @override
  void dispose() {
    _ownerController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _storeNameController.dispose();
    _descController.dispose();
    _categoryController.dispose();
    _websiteController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final repo = context.read<SellerPromotionRepository>();
      final updated = repo.businessProfile.copyWith(
        ownerName: _ownerController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        storeName: _storeNameController.text.trim(),
        description: _descController.text.trim(),
        category: _categoryController.text.trim(),
        website: _websiteController.text.trim(),
        address: _addressController.text.trim(),
        wilaya: _wilaya,
        city: _city,
      );
      await repo.updateBusinessProfile(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.sellerProfileStoreSaved),
          backgroundColor: BuyingGroupColors.green,
        ),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString()),
          backgroundColor: BuyingGroupColors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.sellerEditProfileAndStore,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerWorkspaceHeader,
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          Text(
            l10n.sellerPersonalDetails,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.fullNameLabel,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _ownerController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.emailLabel,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.phoneNumber,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text(
            l10n.sellerStoreDetails,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sellerStoreName,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _storeNameController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.sellerDescription,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.sellerCategory,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _categoryController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.sellerWebsite,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _websiteController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.sellerStoreAddress,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.wilayaLabel,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _wilaya.isEmpty ? null : _wilaya,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  items:
                      [
                            'Alger',
                            'Oran',
                            'Constantine',
                            'Blida',
                            'Sétif',
                            if (_wilaya.isNotEmpty &&
                                ![
                                  'Alger',
                                  'Oran',
                                  'Constantine',
                                  'Blida',
                                  'Sétif',
                                ].contains(_wilaya))
                              _wilaya,
                          ]
                          .map(
                            (w) => DropdownMenuItem(value: w, child: Text(w)),
                          )
                          .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _wilaya = v);
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.sellerCityCommune,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _city.isEmpty ? null : _city,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  items:
                      [
                            'Alger Centre',
                            'Bab Ezzouar',
                            'Kouba',
                            'Chéraga',
                            'Oran Centre',
                            if (_city.isNotEmpty &&
                                ![
                                  'Alger Centre',
                                  'Bab Ezzouar',
                                  'Kouba',
                                  'Chéraga',
                                  'Oran Centre',
                                ].contains(_city))
                              _city,
                          ]
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _city = v);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      l10n.sellerSaveChanges,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.cancel,
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BusinessVerifiedScreen extends StatelessWidget {
  const BusinessVerifiedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = context.watch<SellerPromotionRepository>().businessProfile;
    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.sellerBusinessVerified,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerWorkspaceHeader,
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            backgroundColor: BuyingGroupColors.greenTint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sellerVerifiedBadge,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.green,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  l10n.sellerBusinessIsVerified,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  l10n.sellerApprovedDescription(l10n.sellerApprovalDate),
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.ink,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.storeName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.sellerApplicationDetails(
                    profile.applicationId,
                    profile.address,
                    profile.email,
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.sellerDocumentsVerified,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.ink,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.sellerWhatHappensNext,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.sellerVerifiedNextSteps,
            style: TextStyle(
              fontSize: 12,
              color: BuyingGroupColors.muted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(
                  builder: (_) => const SellerWorkspaceShell(initialTab: 0),
                ),
                (route) => false,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.sellerGoToDashboard,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const BusinessVerificationFormScreen(),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.sellerUpdateVerificationDetails,
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class UpdateDocumentsScreen extends StatelessWidget {
  const UpdateDocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = context.watch<SellerPromotionRepository>().businessProfile;
    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.sellerUpdateDocuments,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerWorkspaceHeader,
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            backgroundColor: BuyingGroupColors.amberTint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sellerChangesRequired,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.amber,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  l10n.sellerDocumentNeedsAttention,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  l10n.sellerAddressDocumentUnreadable,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.ink,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.storeName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.sellerApplicationDetails(
                    profile.applicationId,
                    profile.address,
                    profile.email,
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.sellerDocumentsAcceptedWithAddressIssue,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.ink,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const BusinessDocumentsScreen(),
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.sellerReplaceAddressProof,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.sellerVerificationSupportContacted),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.sellerContactVerificationSupport,
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BusinessVerificationFormScreen extends StatefulWidget {
  const BusinessVerificationFormScreen({super.key});

  @override
  State<BusinessVerificationFormScreen> createState() =>
      _BusinessVerificationFormScreenState();
}

class _BusinessVerificationFormScreenState
    extends State<BusinessVerificationFormScreen> {
  late TextEditingController _nameController;
  late TextEditingController _regController;
  late TextEditingController _taxController;
  late TextEditingController _addrController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late String _businessType;

  @override
  void initState() {
    super.initState();
    final p = context.read<SellerPromotionRepository>().businessProfile;
    _nameController = TextEditingController(text: p.storeName);
    _regController = TextEditingController(text: p.registrationNumber);
    _taxController = TextEditingController(text: p.taxId);
    _addrController = TextEditingController(text: p.address);
    _emailController = TextEditingController(text: p.email);
    _phoneController = TextEditingController(text: p.phone);
    _businessType = p.businessType;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _regController.dispose();
    _taxController.dispose();
    _addrController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.sellerBusinessVerification,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerWorkspaceHeader,
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          Text(
            l10n.sellerVerificationStepsDetails,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: BuyingGroupColors.green,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.sellerBuildTrust,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.sellerVerificationIntro,
            style: TextStyle(fontSize: 12, color: BuyingGroupColors.muted),
          ),
          const SizedBox(height: 16),

          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sellerLegalBusinessName,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.sellerBusinessType,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _businessType,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  items:
                      [
                            ('Registered retailer', l10n.sellerRetailer),
                            ('Wholesaler', l10n.sellerWholesaler),
                            ('Manufacturer', l10n.sellerManufacturer),
                          ]
                          .map(
                            (item) => DropdownMenuItem(
                              value: item.$1,
                              child: Text(item.$2),
                            ),
                          )
                          .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _businessType = v);
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.sellerRegistrationNumber,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _regController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.sellerTaxId,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _taxController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.sellerRegisteredAddress,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _addrController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.sellerBusinessEmail,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.sellerBusinessPhone,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _phoneController,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BusinessDocumentsScreen(
                      businessName: _nameController.text.trim(),
                      businessType: _businessType,
                      registrationNumber: _regController.text.trim(),
                      taxId: _taxController.text.trim(),
                      address: _addrController.text.trim(),
                      email: _emailController.text.trim(),
                      phone: _phoneController.text.trim(),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.sellerContinueToDocuments,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.sellerSaveAndFinishLater,
                style: TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BusinessDocumentsScreen extends StatefulWidget {
  const BusinessDocumentsScreen({
    super.key,
    this.businessName,
    this.businessType,
    this.registrationNumber,
    this.taxId,
    this.address,
    this.email,
    this.phone,
  });

  final String? businessName;
  final String? businessType;
  final String? registrationNumber;
  final String? taxId;
  final String? address;
  final String? email;
  final String? phone;

  @override
  State<BusinessDocumentsScreen> createState() =>
      _BusinessDocumentsScreenState();
}

class _BusinessDocumentsScreenState extends State<BusinessDocumentsScreen> {
  bool _confirmed = false;
  bool _addressUploaded = false;

  /// True while the submission is being saved. Prevents a second tap from
  /// sending a second submission, which firestore.rules refuses once the
  /// profile is already in review.
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final promoRepo = context.watch<SellerPromotionRepository>();
    final profile = promoRepo.businessProfile;
    final canSubmit = _confirmed && _addressUploaded;

    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.sellerBusinessDocuments,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerWorkspaceHeader,
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          Text(
            l10n.sellerVerificationStepsDocuments,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: BuyingGroupColors.green,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.sellerVerifyBusiness,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.sellerDocumentsIntro,
            style: TextStyle(fontSize: 12, color: BuyingGroupColors.muted),
          ),
          const SizedBox(height: 16),

          _DocCard(
            title: l10n.sellerBusinessRegistrationDocument,
            status: l10n.sellerUploadedFileSummary('PDF', '1.2 MB'),
            subtitle: l10n.sellerCommercialRegisterHelp,
            buttonLabel: l10n.sellerReplaceDocument,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.sellerRegistrationFileSelected)),
            ),
          ),
          const SizedBox(height: 10),
          _DocCard(
            title: l10n.sellerRepresentativeIdentity,
            status: l10n.sellerUploadedFileSummary('JPG', '2.1 MB'),
            subtitle: l10n.sellerGovernmentIdHelp,
            buttonLabel: l10n.sellerReplaceDocument,
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(l10n.sellerRepresentativeFileSelected)),
            ),
          ),
          const SizedBox(height: 10),
          _DocCard(
            title: l10n.sellerAddressProof,
            status: _addressUploaded
                ? l10n.sellerAddressProofUploaded
                : l10n.sellerUploadRequired,
            subtitle: l10n.sellerAddressProofHelp,
            buttonLabel: _addressUploaded
                ? l10n.sellerReplaceAddressDocument
                : l10n.sellerUploadAddressDocument,
            uploaded: _addressUploaded,
            onPressed: () async {
              await promoRepo.markDocumentUploaded('address');
              if (!mounted) return;
              setState(() => _addressUploaded = true);
            },
          ),
          const SizedBox(height: 10),
          Text(
            l10n.sellerAcceptedFileTypes,
            style: TextStyle(fontSize: 11, color: BuyingGroupColors.muted),
          ),
          const SizedBox(height: 12),

          SurfaceCard(
            backgroundColor: BuyingGroupColors.greenTint,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              activeColor: BuyingGroupColors.green,
              value: _confirmed,
              onChanged: (v) => setState(() => _confirmed = v ?? false),
              title: Text(
                l10n.sellerConfirmDetailsAccurate,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: BuyingGroupColors.ink,
                ),
              ),
              subtitle: Text(
                l10n.sellerDocumentPrivacy,
                style: TextStyle(fontSize: 11, color: BuyingGroupColors.muted),
              ),
            ),
          ),
          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: canSubmit && !_submitting
                  ? () async {
                      setState(() => _submitting = true);
                      try {
                        await promoRepo.submitVerification(
                          businessName:
                              widget.businessName ?? profile.storeName,
                          businessType:
                              widget.businessType ?? profile.businessType,
                          registrationNumber:
                              widget.registrationNumber ??
                              profile.registrationNumber,
                          taxId: widget.taxId ?? profile.taxId,
                          address: widget.address ?? profile.address,
                          email: widget.email ?? profile.email,
                          phone: widget.phone ?? profile.phone,
                        );
                      } catch (error) {
                        if (!context.mounted) return;
                        setState(() => _submitting = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(error.toString()),
                            backgroundColor: BuyingGroupColors.red,
                          ),
                        );
                        return;
                      }
                      if (!context.mounted) return;
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => const VerificationStatusScreen(),
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                _addressUploaded
                    ? l10n.sellerSubmitForVerification
                    : l10n.sellerUploadAddressProofToContinue,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocCard extends StatelessWidget {
  const _DocCard({
    required this.title,
    required this.status,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
    this.uploaded = true,
  });

  final String title;
  final String status;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;
  final bool uploaded;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: uploaded
                  ? BuyingGroupColors.green
                  : BuyingGroupColors.amber,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: BuyingGroupColors.muted,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 40,
            child: OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: BuyingGroupColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                buttonLabel,
                style: const TextStyle(
                  color: BuyingGroupColors.ink,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class VerificationStatusScreen extends StatelessWidget {
  const VerificationStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = context.watch<SellerPromotionRepository>().businessProfile;
    return Scaffold(
      backgroundColor: BuyingGroupColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: BuyingGroupColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.sellerVerificationStatus,
              style: TextStyle(
                color: BuyingGroupColors.ink,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              l10n.sellerWorkspaceHeader,
              style: TextStyle(
                color: BuyingGroupColors.green,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SurfaceCard(
            backgroundColor: BuyingGroupColors.greenTint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.sellerInReview,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.green,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  l10n.sellerApplicationInReview,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: BuyingGroupColors.greenDark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  l10n.sellerSubmittedReviewPending,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.ink,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.storeName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.sellerApplicationDetails(
                    profile.applicationId,
                    profile.address,
                    profile.email,
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.muted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.sellerDocumentsReceived,
                  style: TextStyle(
                    fontSize: 12,
                    color: BuyingGroupColors.ink,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.sellerWhatHappensNext,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: BuyingGroupColors.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.sellerReviewCompletedNextSteps,
            style: TextStyle(
              fontSize: 12,
              color: BuyingGroupColors.muted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(
                  builder: (_) => const SellerWorkspaceShell(initialTab: 4),
                ),
                (route) => false,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: BuyingGroupColors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                l10n.sellerBackToBusinessProfile,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
