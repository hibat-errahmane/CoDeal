import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:codeal/core/models/return_result.dart';
import 'package:codeal/core/widgets/my_confirmation_dialog.dart';
import 'package:codeal/core/widgets/my_snack_bar.dart';
import 'package:codeal/features/saved_promotions/logic/saved_promotions_cubit.dart';
import 'package:codeal/features/saved_promotions/logic/saved_promotions_state.dart';

class SavedPromotionsScreen extends StatefulWidget {
  final String userId;

  const SavedPromotionsScreen({super.key, required this.userId});

  @override
  State<SavedPromotionsScreen> createState() => _SavedPromotionsScreenState();
}

class _SavedPromotionsScreenState extends State<SavedPromotionsScreen> {
  @override
  void initState() {
    super.initState();

    context.read<SavedPromotionsCubit>().loadSavedPromotions(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Promotions'),
        backgroundColor: const Color(0xFFF4F6F3),
      ),

      body: BlocBuilder<SavedPromotionsCubit, SavedPromotionsState>(
        builder: (context, state) {
          // Loading state
          if (state is SavedPromotionsLoading ||
              state is SavedPromotionsInitial) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error state
          if (state is SavedPromotionsError) {
            return Center(
              child: Text(
                'Error: ${state.message}',
                textAlign: TextAlign.center,
              ),
            );
          }

          // Loaded state
          if (state is SavedPromotionsLoaded) {
            final promotions = state.promotions;

            // Empty list
            if (promotions.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bookmark_border, size: 70, color: Colors.grey),
                    SizedBox(height: 12),
                    Text(
                      'No saved promotions yet.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            // Display saved promotions
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: promotions.length,

              itemBuilder: (context, index) {
                final promotion = promotions[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),

                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),

                    leading: const CircleAvatar(
                      radius: 28,
                      child: Icon(Icons.shopping_bag),
                    ),

                    title: Text(
                      promotion['title']?.toString() ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),

                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${promotion['seller'] ?? ''}\n'
                        '${promotion['city'] ?? ''}\n'
                        '${promotion['base_price'] ?? 0} DZD',
                      ),
                    ),

                    isThreeLine: true,

                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => _confirmRemove(context, promotion),
                    ),
                  ),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Future<void> _confirmRemove(
    BuildContext context,
    Map<String, dynamic> promotion,
  ) async {
    final cubit = context.read<SavedPromotionsCubit>();
    final title = promotion['title']?.toString() ?? 'This promotion';

    await showDialog<ReturnResult>(
      context: context,
      builder: (dialogContext) => MyConfirmationDialog(
        dialogType: 'delete',
        title: 'Remove saved promotion?',
        message: '$title will be removed from your saved list.',
        confirmLabel: 'Remove',
        onConfirm: () async {
          final result = await cubit.removePromotion(
            promotion['promotion_id'].toString(),
            widget.userId,
          );

          if (dialogContext.mounted) {
            if (result.state) {
              MySnackBar.success(dialogContext, result.message);
            } else {
              MySnackBar.error(dialogContext, result.message);
            }
          }

          return result;
        },
      ),
    );
  }
}
