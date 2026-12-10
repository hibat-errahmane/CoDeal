import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/features/promotions/logic/promotion_cubit.dart';
import 'package:codeal/features/promotions/logic/promotion_state.dart';
import 'package:codeal/l10n/l10n.dart';

import 'package:codeal/features/promotions/data/models/promotion_model.dart';
import 'package:codeal/features/promotions/data/models/price_tier_model.dart';
import 'package:codeal/features/auth/data/models/user_model.dart';
import 'package:codeal/features/buying_groups/presentation/providers/buying_groups_repository_scope.dart';

import 'package:codeal/core/theme/app_colors.dart';
import 'package:codeal/features/promotions/presentation/widgets/promotion_card.dart';

import 'package:codeal/features/promotions/presentation/screens/deal_details_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();

  static const Color lightGreen = Color(0xFFE6F1EB);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openPromotion(
    PromotionModel promotion, {
    PriceTierModel? selectedTier,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BuyingGroupsRepositoryNavigator(
          user: widget.user,
          child: DealDetailsScreen(
            promotion: promotion,
            initialTier: selectedTier,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        elevation: 0,
        toolbarHeight: 72,
        titleSpacing: 20,

        title: Image.asset(
          'assets/images/logo.png',
          height: 34,
          fit: BoxFit.contain,
        ),
      ),

      body: SafeArea(
        child: BlocConsumer<PromotionCubit, PromotionState>(
          listener: (context, state) {
            if (state is PromotionLoaded &&
                _searchController.text.trim() != state.searchQuery) {
              _searchController.value = TextEditingValue(
                text: state.searchQuery,
                selection: TextSelection.collapsed(
                  offset: state.searchQuery.length,
                ),
              );
            }
          },

          builder: (context, state) {
            if (state is PromotionInitial || state is PromotionLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (state is PromotionError) {
              return _buildError(state.message);
            }

            if (state is PromotionLoaded) {
              return _buildContent(state);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildContent(PromotionLoaded state) {
    final l10n = context.l10n;
    return RefreshIndicator(
      color: AppColors.primary,

      onRefresh: () => context.read<PromotionCubit>().refreshPromotions(),

      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  l10n.exploreTitle,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  l10n.exploreSubtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textGrey,
                  ),
                ),

                const SizedBox(height: 20),

                _buildSearchBar(),

                const SizedBox(height: 18),

                _buildCategories(state),

                const SizedBox(height: 16),

                _buildLocationFilter(state),

                const SizedBox(height: 18),

                _buildResultsHeader(state),

                const SizedBox(height: 12),

                if (state.filteredPromotions.isEmpty)
                  _buildEmptyState()
                else
                  _buildProducts(state.filteredPromotions),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // SEARCH BAR

  Widget _buildSearchBar() {
    final l10n = context.l10n;
    return TextField(
      controller: _searchController,

      textInputAction: TextInputAction.search,

      onChanged: (value) {
        context.read<PromotionCubit>().searchPromotions(value);
        setState(() {});
      },

      decoration: InputDecoration(
        hintText: l10n.searchPromotionsHint,

        hintStyle: const TextStyle(fontSize: 13, color: AppColors.textGrey),

        prefixIcon: const Icon(Icons.search, color: AppColors.primary),

        suffixIcon: _searchController.text.isEmpty
            ? null
            : IconButton(
                tooltip: l10n.clearSearch,
                onPressed: () {
                  _searchController.clear();
                  context.read<PromotionCubit>().clearSearch();
                  setState(() {});
                },
                icon: const Icon(
                  Icons.close,
                  size: 20,
                  color: AppColors.textGrey,
                ),
              ),

        filled: true,
        fillColor: Colors.white,

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
    );
  }

  // CATEGORY FILTER

  Widget _buildCategories(PromotionLoaded state) {
    final cubit = context.read<PromotionCubit>();
    final l10n = context.l10n;

    final categories = <String>[
      'All',
      ...cubit.categories.where((category) => category.toLowerCase() != 'all'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,

      child: Row(
        children: categories.map((category) {
          final isSelected = category == 'All'
              ? state.selectedCategory == null
              : state.selectedCategory?.toLowerCase() == category.toLowerCase();

          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),

            child: ChoiceChip(
              label: Text(
                category == 'All' ? l10n.all : l10n.localizeCategory(category),
              ),

              selected: isSelected,

              showCheckmark: false,

              backgroundColor: Colors.white,

              selectedColor: AppColors.primary,

              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textDark,
              ),

              side: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),

              onSelected: (_) {
                cubit.selectCategory(category == 'All' ? null : category);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  // LOCATION FILTER

  Widget _buildLocationFilter(PromotionLoaded state) {
    final l10n = context.l10n;
    return OutlinedButton.icon(
      onPressed: _showLocationPicker,

      icon: const Icon(Icons.location_on_outlined, size: 18),

      label: Text(
        state.selectedCity ?? state.selectedWilaya ?? l10n.filterLocation,
      ),

      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,

        backgroundColor:
            state.selectedCity != null || state.selectedWilaya != null
            ? lightGreen
            : Colors.white,

        side: BorderSide(
          color: state.selectedCity != null || state.selectedWilaya != null
              ? AppColors.primary
              : AppColors.border,
        ),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _showLocationPicker() async {
    final cubit = context.read<PromotionCubit>();

    final cities = cubit.cities;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),

      builder: (sheetContext) {
        final l10n = sheetContext.l10n;
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * 0.55,

            child: Column(
              children: [
                const SizedBox(height: 12),

                Container(
                  width: 40,
                  height: 4,

                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  l10n.selectLocation,

                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: ListView(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.public,
                          color: AppColors.primary,
                        ),

                        title: Text(l10n.allLocations),

                        onTap: () {
                          cubit.selectLocation();

                          Navigator.pop(sheetContext);
                        },
                      ),

                      ...cities.map((city) {
                        return ListTile(
                          leading: const Icon(
                            Icons.location_on_outlined,
                            color: AppColors.primary,
                          ),

                          title: Text(city),

                          onTap: () {
                            cubit.selectLocation(city: city);

                            Navigator.pop(sheetContext);
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // RESULTS HEADER

  Widget _buildResultsHeader(PromotionLoaded state) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.dealsFoundCount(state.resultCount),

            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textGrey,
            ),
          ),
        ),

        if (state.hasActiveFilters || state.hasSearchQuery)
          TextButton(
            onPressed: () {
              _searchController.clear();

              context.read<PromotionCubit>().resetSearchAndFilters();
            },

            child: Text(
              l10n.clearAll,
              style: TextStyle(color: AppColors.primary),
            ),
          ),
      ],
    );
  }

  // PRODUCT CARDS

  Widget _buildProducts(List<PromotionModel> promotions) {
    return LayoutBuilder(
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
                  _openPromotion(promotion, selectedTier: tier);
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // EMPTY STATE

  Widget _buildEmptyState() {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),

        child: Column(
          children: [
            const Icon(Icons.search_off, size: 60, color: AppColors.textGrey),

            const SizedBox(height: 16),

            Text(
              l10n.emptyDealsTitle,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              l10n.changeSearchOrFilters,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textGrey),
            ),

            const SizedBox(height: 16),

            OutlinedButton(
              onPressed: () {
                _searchController.clear();

                context.read<PromotionCubit>().resetSearchAndFilters();
              },

              child: Text(l10n.clearFilters),
            ),
          ],
        ),
      ),
    );
  }

  // ERROR STATE

  Widget _buildError(String message) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(Icons.error_outline, size: 50, color: Colors.red),

            const SizedBox(height: 15),

            Text(message, textAlign: TextAlign.center),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: () {
                context.read<PromotionCubit>().loadPromotions();
              },

              child: Text(l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}
