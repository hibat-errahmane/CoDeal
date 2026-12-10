import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/auth/logic/auth_cubit.dart';
import 'package:codeal/features/promotions/logic/promotion_cubit.dart';
import 'package:codeal/features/promotions/logic/promotion_state.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/promotions/data/models/promotion_model.dart';

import 'package:codeal/core/theme/app_colors.dart';

class SellerDashboardScreen extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onCreatePromotion;

  const SellerDashboardScreen({
    super.key,
    required this.user,
    this.onCreatePromotion,
  });

  static const Color darkGreen = Color(0xFF103F32);
  static const Color lightGreen = Color(0xFFE6F1EB);
  static const Color pageBackground = Color(0xFFF3F6F2);

  String get _storeName {
    final name = user.storeName?.trim();
    return name == null || name.isEmpty ? 'My Store' : name;
  }

  String get _firstName {
    final name = user.fullName.trim();

    if (name.isEmpty) return 'there';

    return name.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(context),

        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              await context.read<PromotionCubit>().refreshPromotions();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              children: [
                _buildStoreInformation(),
                const SizedBox(height: 16),
                _buildWelcomeBanner(),
                const SizedBox(height: 16),
                _buildStatistics(),
                const SizedBox(height: 14),
                _buildCreateButton(context),
                const SizedBox(height: 22),
                _buildRecentActivity(),
                const SizedBox(height: 22),
                _buildPromotionSpotlight(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          // CoDeal logo ONLY
          Image.asset(
            'assets/images/logo.png',
            width: 115,
            height: 45,
            fit: BoxFit.contain,
            alignment: Alignment.centerLeft,
          ),

          const Spacer(),

          // Notifications
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.textDark,
              size: 24,
            ),
          ),

          // Logout
          IconButton(
            tooltip: 'Logout',
            onPressed: () {
              context.read<AuthCubit>().signOut();
            },
            icon: const Icon(
              Icons.logout_rounded,
              color: AppColors.primary,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STORE INFORMATION
  // NO LOGO, NO PLANT, NO ICON
  // ==========================================

  Widget _buildStoreInformation() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _storeName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),

          const SizedBox(height: 5),

          const Row(
            children: [
              Icon(Icons.verified_outlined, size: 14, color: AppColors.primary),
              SizedBox(width: 5),
              Text(
                'Seller account',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // WELCOME BANNER
  // ==========================================

  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: darkGreen,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.storefront_outlined,
                color: Color(0xFFD6E9DE),
                size: 13,
              ),
              SizedBox(width: 6),
              Text(
                'YOUR BUSINESS, GROWING TOGETHER',
                style: TextStyle(
                  fontSize: 9,
                  color: Color(0xFFD6E9DE),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          const Text(
            'Small groups.\nBig possibilities.',
            style: TextStyle(
              fontSize: 21,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            'Welcome back, $_firstName!\nYour business journey starts here.',
            style: const TextStyle(
              fontSize: 11,
              height: 1.5,
              color: Color(0xFFD6E9DE),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // STATISTICS
  // ==========================================

  Widget _buildStatistics() {
    return BlocBuilder<PromotionCubit, PromotionState>(
      builder: (context, state) {
        final promotions = state is PromotionLoaded
            ? _getSellerPromotions(state.allPromotions)
            : <PromotionModel>[];

        final count = state is PromotionLoaded
            ? promotions.where((p) => p.isAvailable).length.toString()
            : '--';

        return Row(
          children: [
            Expanded(child: _statCard(count, 'Active\npromotions')),
            const SizedBox(width: 9),
            Expanded(child: _statCard('--', 'Groups')),
            const SizedBox(width: 9),
            Expanded(child: _statCard('--', 'Participating\nbuyers')),
          ],
        );
      },
    );
  }

  Widget _statCard(String value, String label) {
    return Container(
      height: 82,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              height: 1.3,
              color: AppColors.textGrey,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CREATE PROMOTION
  // ==========================================

  Widget _buildCreateButton(BuildContext context) {
    return SizedBox(
      height: 46,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed:
            onCreatePromotion ??
            () {
              Navigator.of(context)
                  .pushNamed('/seller-workspace', arguments: 1);
            },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: const Icon(Icons.add, size: 19),
        label: const Text(
          'Create Promotion',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
        ),
      ),
    );
  }

  // ==========================================
  // RECENT ACTIVITY
  // ==========================================

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader('Recent activity', 'View groups'),

        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                size: 31,
                color: AppColors.primary,
              ),

              const SizedBox(width: 15),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your activity will appear here',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: AppColors.textDark,
                      ),
                    ),

                    SizedBox(height: 5),

                    Text(
                      'Group creation and promotion updates will be displayed here.',
                      style: TextStyle(
                        fontSize: 10,
                        height: 1.4,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ==========================================
  // SELLER PROMOTIONS
  // ==========================================

  List<PromotionModel> _getSellerPromotions(List<PromotionModel> promotions) {
    final store = _storeName.toLowerCase();
    final sellerName = user.fullName.trim().toLowerCase();

    return promotions.where((promotion) {
      final seller = promotion.seller.trim().toLowerCase();

      return promotion.sellerId == user.uid ||
          seller == store ||
          seller == sellerName ||
          seller == user.uid.toLowerCase();
    }).toList();
  }

  // ==========================================
  // PROMOTION SPOTLIGHT
  // ==========================================

  Widget _buildPromotionSpotlight() {
    return BlocBuilder<PromotionCubit, PromotionState>(
      builder: (context, state) {
        final promotions = state is PromotionLoaded
            ? _getSellerPromotions(state.allPromotions)
            : <PromotionModel>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader('Promotion spotlight', 'Manage'),

            const SizedBox(height: 12),

            if (state is PromotionLoading || state is PromotionInitial)
              const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              )
            else if (state is PromotionError)
              _emptyCard(
                Icons.error_outline,
                'Unable to load promotions',
                state.message,
              )
            else if (promotions.isEmpty)
              _emptyCard(
                Icons.local_offer_outlined,
                'No promotions yet',
                'Your published store promotions will appear here.',
              )
            else
              ...promotions.take(3).map(_promotionCard),
          ],
        );
      },
    );
  }

  // ==========================================
  // PROMOTION CARD
  // ==========================================

  Widget _promotionCard(PromotionModel promotion) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 70,
              height: 70,
              child: _buildPromotionImage(promotion),
            ),
          ),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  promotion.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  promotion.isAvailable
                      ? 'Available promotion'
                      : 'Unavailable promotion',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.primary,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '${promotion.groupTiers.length + 1} pricing options · From ${promotion.lowestPrice.toStringAsFixed(2)} DA',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // PROMOTION IMAGE
  // ==========================================

  Widget _buildPromotionImage(PromotionModel promotion) {
    if (promotion.isNetworkImage) {
      return Image.network(
        promotion.image,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _imagePlaceholder();
        },
      );
    }

    if (promotion.isAssetImage) {
      return Image.asset(
        promotion.image,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _imagePlaceholder();
        },
      );
    }

    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() {
    return Container(
      color: lightGreen,
      child: const Icon(
        Icons.image_outlined,
        color: AppColors.primary,
        size: 28,
      ),
    );
  }

  // ==========================================
  // SECTION HEADER
  // ==========================================

  Widget _sectionHeader(String title, String action) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),

        Text(
          action,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget _emptyCard(IconData icon, String title, String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 30, color: AppColors.primary),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 10,
                    height: 1.4,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
