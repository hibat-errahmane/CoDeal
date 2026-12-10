import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/promotions/logic/seller_promotion_cubit.dart';
import 'package:codeal/features/promotions/logic/seller_promotion_state.dart';
import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/l10n/l10n.dart';
import 'package:codeal/features/promotions/presentation/widgets/price_tier_card.dart';

enum SellerPromotionFilter { all, active, paused, expired, outOfStock }

class SellerPromotionsScreen extends StatefulWidget {
  final VoidCallback? onCreatePromotion;
  final ValueChanged<PromotionModel>? onEditPromotion;

  const SellerPromotionsScreen({
    super.key,
    this.onCreatePromotion,
    this.onEditPromotion,
  });

  @override
  State<SellerPromotionsScreen> createState() => _SellerPromotionsScreenState();
}

class _SellerPromotionsScreenState extends State<SellerPromotionsScreen> {
  final TextEditingController _searchController = TextEditingController();

  SellerPromotionFilter _selectedFilter = SellerPromotionFilter.all;

  String _searchQuery = '';

  List<PromotionModel> _filterPromotions(List<PromotionModel> promotions) {
    return promotions.where((promotion) {
      final query = _searchQuery.trim().toLowerCase();

      final matchesSearch =
          query.isEmpty ||
          promotion.title.toLowerCase().contains(query) ||
          promotion.category.toLowerCase().contains(query);

      if (!matchesSearch) return false;

      switch (_selectedFilter) {
        case SellerPromotionFilter.all:
          return true;
        case SellerPromotionFilter.active:
          return promotion.isAvailable;
        case SellerPromotionFilter.paused:
          return !promotion.isActive && !promotion.isExpired;
        case SellerPromotionFilter.expired:
          return promotion.isExpired;
        case SellerPromotionFilter.outOfStock:
          return promotion.isOutOfStock;
      }
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SellerPromotionCubit, SellerPromotionState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.l10n.sellerPromotionMessage(state.errorMessage!),
              ),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }

        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                context.l10n.sellerPromotionMessage(state.successMessage!),
              ),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      },
      builder: (context, state) {
        final promotions = _filterPromotions(state.promotions);

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(state),
              _buildSearch(),
              _buildFilters(),
              Expanded(child: _buildPromotionList(state, promotions)),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: widget.onCreatePromotion,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: Text(
              context.l10n.createPromotion,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // HEADER
  // ==========================================

  Widget _buildHeader(SellerPromotionState state) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.myPromotions,
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.manageProductsGroupOffers,
            style: TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _buildStat(
                l10n.total,
                state.totalPromotions.toString(),
                Icons.inventory_2_outlined,
              ),
              const SizedBox(width: 10),
              _buildStat(
                l10n.active,
                state.activePromotions.toString(),
                Icons.check_circle_outline,
              ),
              const SizedBox(width: 10),
              _buildStat(
                l10n.paused,
                state.pausedPromotions.toString(),
                Icons.pause_circle_outline,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 19, color: AppColors.primary),
            const SizedBox(height: 9),
            Text(
              value,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // SEARCH
  // ==========================================

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: context.l10n.searchYourPromotionsHint,
          hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 13),
          prefixIcon: const Icon(Icons.search, color: AppColors.textGrey),
          suffixIcon: _searchQuery.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                  icon: const Icon(Icons.close),
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    );
  }

  // ==========================================
  // FILTERS
  // ==========================================

  Widget _buildFilters() {
    final l10n = context.l10n;
    final filters = [
      (SellerPromotionFilter.all, l10n.all),
      (SellerPromotionFilter.active, l10n.active),
      (SellerPromotionFilter.paused, l10n.paused),
      (SellerPromotionFilter.expired, l10n.expired),
      (SellerPromotionFilter.outOfStock, l10n.outOfStock),
    ];

    return SizedBox(
      height: 62,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index].$1;
          final label = filters[index].$2;
          final selected = _selectedFilter == filter;

          return ChoiceChip(
            label: Text(label),
            selected: selected,
            showCheckmark: false,
            selectedColor: AppColors.primary,
            backgroundColor: Colors.white,
            labelStyle: TextStyle(
              color: selected ? Colors.white : AppColors.textGrey,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.border,
            ),
            onSelected: (_) {
              setState(() {
                _selectedFilter = filter;
              });
            },
          );
        },
      ),
    );
  }

  // ==========================================
  // PROMOTION LIST
  // ==========================================

  Widget _buildPromotionList(
    SellerPromotionState state,
    List<PromotionModel> promotions,
  ) {
    if (state.isLoading && state.promotions.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (state.errorMessage != null && state.promotions.isEmpty) {
      return _buildEmptyState(
        Icons.cloud_off_outlined,
        context.l10n.unableToLoadPromotions,
        context.l10n.checkConnectionTryAgain,
      );
    }

    if (promotions.isEmpty) {
      return _buildEmptyState(
        Icons.inventory_2_outlined,
        _searchQuery.isNotEmpty || _selectedFilter != SellerPromotionFilter.all
            ? context.l10n.noMatchingPromotions
            : context.l10n.noPromotionsYet,
        _searchQuery.isNotEmpty
            ? context.l10n.tryAnotherSearchOrFilter
            : context.l10n.createFirstPromotion,
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        await context.read<SellerPromotionCubit>().loadPromotions();
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        itemCount: promotions.length,
        itemBuilder: (context, index) {
          return _buildPromotionCard(promotions[index]);
        },
      ),
    );
  }

  // ==========================================
  // PROMOTION CARD
  // ==========================================

  Widget _buildPromotionCard(PromotionModel promotion) {
    final l10n = context.l10n;
    final status = _status(promotion);

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  bottomRight: Radius.circular(13),
                ),
                child: SizedBox(
                  width: 112,
                  height: 125,
                  child: _buildProductImage(promotion),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 13, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              promotion.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          _buildMoreMenu(promotion),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        promotion.category,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textGrey,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        formatPrice(promotion.basePrice, l10n.dzdCurrency),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        l10n.fromPricePerUnit(
                          formatPrice(promotion.lowestPrice, l10n.dzdCurrency),
                        ),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.textGrey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildStatus(status),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            child: Row(
              children: [
                const Icon(
                  Icons.inventory_outlined,
                  size: 17,
                  color: AppColors.textGrey,
                ),
                const SizedBox(width: 5),
                Text(
                  l10n.stockAvailabilitySummary(
                    promotion.availableStock,
                    promotion.stock,
                  ),
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textGrey,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: widget.onEditPromotion == null
                      ? null
                      : () => widget.onEditPromotion!(promotion),
                  child: Text(
                    l10n.manage,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage(PromotionModel promotion) {
    if (promotion.isNetworkImage) {
      return Image.network(
        promotion.image,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _imagePlaceholder(),
      );
    }

    if (promotion.isAssetImage) {
      return Image.asset(
        promotion.image,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _imagePlaceholder(),
      );
    }

    return _imagePlaceholder();
  }

  Widget _imagePlaceholder() {
    return Container(
      color: const Color(0xFFE6F1EB),
      child: const Center(
        child: Icon(Icons.image_outlined, color: AppColors.primary, size: 36),
      ),
    );
  }

  // ==========================================
  // STATUS
  // ==========================================

  String _status(PromotionModel promotion) {
    if (promotion.isExpired) return 'Expired';
    if (promotion.isOutOfStock) return 'Out of stock';
    if (!promotion.isActive) return 'Paused';
    return 'Active';
  }

  Widget _buildStatus(String status) {
    final l10n = context.l10n;
    Color color;

    switch (status) {
      case 'Active':
        color = Colors.green;
        break;
      case 'Paused':
        color = Colors.orange;
        break;
      case 'Expired':
        color = Colors.red;
        break;
      default:
        color = AppColors.textGrey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        switch (status) {
          'Active' => l10n.active,
          'Paused' => l10n.paused,
          'Expired' => l10n.expired,
          'Out of stock' => l10n.outOfStock,
          _ => status,
        },
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  // ==========================================
  // MORE MENU
  // ==========================================

  Widget _buildMoreMenu(PromotionModel promotion) {
    final l10n = context.l10n;
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert, color: AppColors.textGrey, size: 20),
      onSelected: (value) async {
        final cubit = context.read<SellerPromotionCubit>();

        if (value == 'edit') {
          widget.onEditPromotion?.call(promotion);
        } else if (value == 'pause') {
          await cubit.setPromotionActive(promotion.id, false);
        } else if (value == 'activate') {
          await cubit.setPromotionActive(promotion.id, true);
        } else if (value == 'delete') {
          _confirmDelete(promotion);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 18),
              SizedBox(width: 10),
              Text(l10n.editPromotion),
            ],
          ),
        ),
        if (promotion.isActive && !promotion.isExpired)
          PopupMenuItem(
            value: 'pause',
            child: Row(
              children: [
                Icon(Icons.pause_circle_outline, size: 18),
                SizedBox(width: 10),
                Text(l10n.pausePromotion),
              ],
            ),
          ),
        if (!promotion.isActive && !promotion.isExpired)
          PopupMenuItem(
            value: 'activate',
            child: Row(
              children: [
                Icon(Icons.play_circle_outline, size: 18),
                SizedBox(width: 10),
                Text(l10n.reactivatePromotion),
              ],
            ),
          ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red, size: 18),
              SizedBox(width: 10),
              Text(l10n.deletePromotion, style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(PromotionModel promotion) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.deletePromotionQuestion),
        content: Text(
          dialogContext.l10n.confirmDeletePromotion(promotion.title),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              dialogContext.l10n.delete,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<SellerPromotionCubit>().deletePromotion(promotion.id);
    }
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget _buildEmptyState(IconData icon, String title, String description) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 65,
              color: AppColors.primary.withValues(alpha: 0.55),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textGrey, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
