import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/promotions/data/models/promotion_model.dart';

import 'package:codeal/features/promotions/logic/promotion_cubit.dart';
import 'package:codeal/features/promotions/logic/promotion_state.dart';
import 'package:codeal/features/buying_groups/presentation/providers/buying_groups_repository_scope.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/l10n/l10n.dart';
import 'package:codeal/features/notifications/presentation/notification_bell.dart';

import 'package:codeal/features/promotions/presentation/widgets/featured_deal_card.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_card.dart';
import 'package:codeal/features/promotions/presentation/screens/deal_details_screen.dart';

class BuyerHomeScreen extends StatefulWidget {
  final UserModel user;
  final VoidCallback onOpenExplore;

  const BuyerHomeScreen({
    super.key,
    required this.user,
    required this.onOpenExplore,
  });

  @override
  State<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends State<BuyerHomeScreen> {
  static const Color lightGreen = Color(0xFFE6F1EB);

  final _searchController = TextEditingController();

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Electronics', 'icon': Icons.headphones_outlined},
    {'name': 'Fashion', 'icon': Icons.checkroom_outlined},
    {'name': 'Beauty', 'icon': Icons.auto_awesome_outlined},
    {'name': 'Food', 'icon': Icons.restaurant_outlined},
    {'name': 'Home', 'icon': Icons.chair_outlined},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _firstName() {
    final name = widget.user.fullName.trim();
    if (name.isEmpty) return '';
    return name.split(RegExp(r'\s+')).first;
  }

  String _greeting(BuildContext context) {
    final l10n = context.l10n;
    final hour = DateTime.now().hour;
    if (hour < 12) return l10n.goodMorning;
    if (hour < 18) return l10n.goodAfternoon;
    return l10n.goodEvening;
  }

  void _openPromotion(PromotionModel promotion) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BuyingGroupsRepositoryNavigator(
          user: widget.user,
          child: DealDetailsScreen(promotion: promotion),
        ),
      ),
    );
  }

  String _localizedCategoryName(BuildContext context, String name) {
    final l10n = context.l10n;
    switch (name.toLowerCase()) {
      case 'electronics':
        return l10n.catElectronics;
      case 'fashion':
        return l10n.catFashion;
      case 'beauty':
        return l10n.catBeauty;
      case 'food':
        return l10n.catFood;
      case 'home':
        return l10n.catHome;
      case 'other':
        return l10n.catOther;
      default:
        return name;
    }
  }

  String? _localizedCategoryLabel(BuildContext context, String? value) {
    if (value == null) return null;
    return _localizedCategoryName(context, value);
  }

  String? _localizedConditionLabel(BuildContext context, String? value) {
    if (value == null) return null;
    final l10n = context.l10n;
    switch (value.toLowerCase()) {
      case 'new':
        return l10n.conditionNew;
      case 'used':
        return l10n.conditionUsed;
      case 'refurbished':
        return l10n.conditionRefurbished;
      default:
        return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: _buildAppBar(),

      body: SafeArea(
        child: BlocBuilder<PromotionCubit, PromotionState>(
          builder: (context, state) {
            if (state is PromotionInitial || state is PromotionLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (state is PromotionError) {
              return _buildErrorState(state.message);
            }

            if (state is PromotionLoaded) {
              return RefreshIndicator(
                color: AppColors.primary,

                onRefresh: () {
                  return context.read<PromotionCubit>().refreshPromotions();
                },

                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),

                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),

                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 650),

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          _buildGreeting(),

                          const SizedBox(height: 18),

                          _buildSearchBar(),

                          const SizedBox(height: 20),

                          _buildCategories(state),

                          const SizedBox(height: 20),

                          const SizedBox(height: 16),

                          _buildCommunityBanner(),

                          const SizedBox(height: 24),

                          if (!state.hasSearchQuery &&
                              !state.hasActiveFilters) ...[
                            _buildFeaturedSection(state),

                            const SizedBox(height: 22),
                          ],

                          _buildFilterBar(state),

                          const SizedBox(height: 22),

                          _buildPopularSection(state),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      elevation: 0,
      toolbarHeight: 72,
      titleSpacing: 20,
      title: Row(
        children: [
          Image.asset(
            'assets/images/logo.png',
            height: 34,
            fit: BoxFit.contain,
          ),
        ],
      ),
      actions: [
        NotificationBell(userId: widget.user.uid),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildGreeting() {
    final l10n = context.l10n;
    final name = _firstName();
    final greeting = name.isEmpty
        ? _greeting(context)
        : '${_greeting(context)}, $name';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting 👋',
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textGrey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.buyerHomeHeroTitle,
          style: const TextStyle(
            fontSize: 27,
            height: 1.15,
            letterSpacing: -0.6,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildSearchBar() {
    return SizedBox(
      height: 52,
      child: TextField(
        controller: _searchController,
        readOnly: true,
        onTap: widget.onOpenExplore,
        decoration: InputDecoration(
          hintText: context.l10n.searchNextGreatDeal,
          hintStyle: const TextStyle(fontSize: 14, color: AppColors.textGrey),
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.textGrey,
            size: 24,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
          ),
        ),
      ),
    );
  }

  Widget _buildCategories(PromotionLoaded state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,

      children: _categories.map((category) {
        final name = category['name'] as String;

        final icon = category['icon'] as IconData;

        final isSelected =
            state.selectedCategory?.toLowerCase() == name.toLowerCase();

        return Expanded(
          child: GestureDetector(
            onTap: () {
              context.read<PromotionCubit>().selectCategory(
                isSelected ? null : name,
              );
              widget.onOpenExplore();
            },

            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 23,
                    color: isSelected ? Colors.white : AppColors.primary,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  _localizedCategoryName(context, name),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: isSelected ? AppColors.primary : AppColors.textGrey,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCommunityBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F1EB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.handshake_outlined, color: AppColors.primary, size: 28),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'More people. Less to pay.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Join a group. Unlock the price. Save together.',
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedSection(PromotionLoaded state) {
    if (state.featuredPromotions.isEmpty) {
      return const SizedBox.shrink();
    }

    final promotion = state.featuredPromotions.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Text(
          'The deal to get together for',

          style: TextStyle(
            fontSize: 19,
            color: AppColors.textDark,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 5),

        const Text(
          'Better prices when we buy together.',

          style: TextStyle(fontSize: 12, color: AppColors.textGrey),
        ),

        const SizedBox(height: 13),

        FeaturedDealCard(
          promotion: promotion,

          onTap: () {
            _openPromotion(promotion);
          },

          onTierSelected: (tier) {
            _openPromotion(promotion);
          },
        ),
      ],
    );
  }

  void _showLocationFilter(PromotionLoaded state) {
    final cubit = context.read<PromotionCubit>();
    final locations = <String>{};
    for (final promo in state.allPromotions) {
      if (promo.wilaya != null && promo.wilaya!.isNotEmpty) {
        locations.add(promo.wilaya!);
      }
      if (promo.city.isNotEmpty) {
        locations.add(promo.city);
      }
    }
    final sortedLocations = locations.toList()..sort();

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Text(
                  context.l10n.selectLocation,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ListTile(
                title: Text(context.l10n.allLocations),
                trailing:
                    (state.selectedCity == null && state.selectedWilaya == null)
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  cubit.selectLocation(wilaya: null, city: null);
                  Navigator.pop(bottomSheetContext);
                },
              ),
              ...sortedLocations.map(
                (loc) => ListTile(
                  title: Text(loc),
                  trailing:
                      (state.selectedCity == loc || state.selectedWilaya == loc)
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    cubit.selectLocation(wilaya: loc, city: loc);
                    Navigator.pop(bottomSheetContext);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPriceFilter(PromotionLoaded state) {
    final cubit = context.read<PromotionCubit>();
    final options = [
      {'label': 'Any price', 'min': null, 'max': null},
      {'label': 'Under 5,000 DZD', 'min': null, 'max': 5000.0},
      {'label': '5,000 - 15,000 DZD', 'min': 5000.0, 'max': 15000.0},
      {'label': '15,000 - 30,000 DZD', 'min': 15000.0, 'max': 30000.0},
      {'label': 'Over 30,000 DZD', 'min': 30000.0, 'max': null},
    ];

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Text(
                  'Select Price Range',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              ...options.map((opt) {
                final min = opt['min'] as double?;
                final max = opt['max'] as double?;
                final isSelected =
                    state.minPrice == min && state.maxPrice == max;
                return ListTile(
                  title: Text(opt['label'] as String),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    if (min == null && max == null) {
                      cubit.clearPriceRange();
                    } else {
                      cubit.setPriceRange(minPrice: min, maxPrice: max);
                    }
                    Navigator.pop(bottomSheetContext);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showConditionFilter(PromotionLoaded state) {
    final cubit = context.read<PromotionCubit>();
    final l10n = context.l10n;
    final conditions = <({String label, String? value})>[
      (label: l10n.allConditions, value: null),
      (label: l10n.conditionNew, value: 'New'),
      (label: l10n.conditionUsed, value: 'Used'),
      (label: l10n.conditionRefurbished, value: 'Refurbished'),
    ];

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (bottomSheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                child: Text(
                  l10n.selectCondition,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ...conditions.map((cond) {
                final isSelected =
                    state.selectedCondition?.toLowerCase() ==
                        cond.value?.toLowerCase() ||
                    (cond.value == null && state.selectedCondition == null);
                return ListTile(
                  title: Text(cond.label),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () {
                    cubit.selectCondition(cond.value);
                    Navigator.pop(bottomSheetContext);
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar(PromotionLoaded state) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterButton(
            label: state.selectedCity ?? state.selectedWilaya ?? l10n.location,
            icon: Icons.location_on_outlined,
            selected:
                state.selectedCity != null || state.selectedWilaya != null,
            onTap: () => _showLocationFilter(state),
          ),
          const SizedBox(width: 7),
          _buildFilterButton(
            label:
                _localizedCategoryLabel(context, state.selectedCategory) ??
                l10n.categoryLabel,
            icon: Icons.grid_view_outlined,
            selected: state.selectedCategory != null,
            onTap: widget.onOpenExplore,
          ),
          const SizedBox(width: 7),
          _buildFilterButton(
            label: state.minPrice != null || state.maxPrice != null
                ? '${l10n.priceLabel}: ${state.minPrice?.toInt() ?? 0} - ${state.maxPrice?.toInt() ?? '...'}'
                : l10n.priceLabel,
            icon: Icons.sell_outlined,
            selected: state.minPrice != null || state.maxPrice != null,
            onTap: () => _showPriceFilter(state),
          ),
          const SizedBox(width: 7),
          _buildFilterButton(
            label:
                _localizedConditionLabel(context, state.selectedCondition) ??
                l10n.conditionLabel,
            icon: Icons.check_circle_outline,
            selected: state.selectedCondition != null,
            onTap: () => _showConditionFilter(state),
          ),
          if (state.hasActiveFilters) ...[
            const SizedBox(width: 7),
            _buildFilterButton(
              label: l10n.reset,
              icon: Icons.close,
              selected: false,
              onTap: () => context.read<PromotionCubit>().clearFilters(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,

      borderRadius: BorderRadius.circular(9),

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),

        decoration: BoxDecoration(
          color: selected ? lightGreen : Colors.white,

          borderRadius: BorderRadius.circular(9),

          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),

        child: Row(
          children: [
            Icon(icon, size: 14, color: AppColors.primary),

            const SizedBox(width: 5),

            Text(
              label,

              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(width: 3),

            const Icon(
              Icons.keyboard_arrow_down,
              size: 15,
              color: AppColors.textGrey,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularSection(PromotionLoaded state) {
    final l10n = context.l10n;
    final isSearching = state.hasSearchQuery || state.hasActiveFilters;

    final promotions = isSearching
        ? state.filteredPromotions
        : state.popularPromotions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isSearching ? l10n.searchResults : l10n.popularRightNow,

                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
            ),

            if (isSearching)
              TextButton(
                onPressed: () {
                  _searchController.clear();

                  context.read<PromotionCubit>().resetSearchAndFilters();
                },

                child: Text(
                  l10n.clear,
                  style: const TextStyle(color: AppColors.primary),
                ),
              )
            else
              TextButton(
                onPressed: () {
                  _searchController.clear();
                  context.read<PromotionCubit>().resetSearchAndFilters();
                  widget.onOpenExplore();
                },

                child: Text(
                  l10n.viewAll,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),

        if (isSearching) ...[
          Text(
            l10n.dealsFoundCount(promotions.length),

            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),

          const SizedBox(height: 10),
        ],

        if (promotions.isEmpty)
          _buildEmptyState()
        else
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 10.0;

              final columns = constraints.maxWidth < 320 ? 1 : 2;

              final cardWidth =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,

                children: promotions.map((promotion) {
                  return SizedBox(
                    width: cardWidth,

                    child: PromotionCard(
                      promotion: promotion,

                      onTap: () {
                        _openPromotion(promotion);
                      },

                      onTierSelected: (tier) {
                        _openPromotion(promotion);
                      },
                    ),
                  );
                }).toList(),
              );
            },
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),

        child: Column(
          children: [
            const Icon(
              Icons.search_off_outlined,
              size: 58,
              color: AppColors.textGrey,
            ),

            const SizedBox(height: 15),

            Text(
              l10n.buyerNoDealsFound,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              l10n.tryDifferentSearchOrFilters,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
            ),

            const SizedBox(height: 15),

            OutlinedButton(
              onPressed: () {
                _searchController.clear();

                context.read<PromotionCubit>().resetSearchAndFilters();
              },

              child: Text(context.l10n.clearFilters),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),

            const SizedBox(height: 15),

            Text(
              l10n.buyerUnableToLoadDeals,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              message,
              textAlign: TextAlign.center,

              style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                context.read<PromotionCubit>().loadPromotions();
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),

              child: Text(context.l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
