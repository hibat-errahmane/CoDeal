import 'package:flutter/material.dart';

import 'package:codeal/features/promotions/presentation/widgets/promotion_image_provider.dart';
import 'package:codeal/l10n/l10n.dart';

/// Lets sellers choose a bundled product image without requiring cloud storage.
class PromotionAssetPicker extends StatelessWidget {
  const PromotionAssetPicker({
    super.key,
    required this.selectedAsset,
    required this.onSelected,
    this.enabled = true,
  });

  static const assets = <String>[
    'assets/images/AdjustableDumbbell.png',
    'assets/images/bag.png',
    'assets/images/bottle.png',
    'assets/images/CasualBackpack.png',
    'assets/images/ceramic_coffee_mug.png',
    'assets/images/Classic Sunglasses.png',
    'assets/images/ClassicWristwatch.png',
    "assets/images/Capture d'écran 2026-12-01 090721.png",
    'assets/images/headphones.png',
    'assets/images/coffee.png',
    'assets/images/Elegant_Silver_Ring.png',
    'assets/images/honey_jar.png',
    'assets/images/iphone_13.png',
    'assets/images/modern_table_lamp.png',
    'assets/images/sportif_sneakers.png',
    'assets/images/tote.png',
    'assets/images/serum.png',
    'assets/images/white_shirt.png',
    'assets/images/WirelessGamingController.png',
  ];

  final String? selectedAsset;
  final ValueChanged<String> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 150,
            width: double.infinity,
            child: selectedAsset == null || selectedAsset!.isEmpty
                ? DecoratedBox(
                    decoration: const BoxDecoration(color: Color(0xFFE8F2EB)),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.image_outlined,
                            size: 36,
                            color: Color(0xFF146348),
                          ),
                          SizedBox(height: 6),
                          Text(l10n.noProductPhotoSelected),
                        ],
                      ),
                    ),
                  )
                : Image(
                    image: promotionImageProvider(selectedAsset!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const ColoredBox(
                      color: Color(0xFFE8F2EB),
                      child: Center(child: Icon(Icons.broken_image_outlined)),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final asset in assets)
              Semantics(
                button: true,
                selected: selectedAsset == asset,
                label: l10n.chooseAssetPhoto(_assetLabel(asset, l10n)),
                child: InkWell(
                  onTap: enabled ? () => onSelected(asset) : null,
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: selectedAsset == asset
                            ? const Color(0xFF146348)
                            : const Color(0xFFE1E8E1),
                        width: selectedAsset == asset ? 2 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        asset,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
            if (selectedAsset != null && selectedAsset!.isNotEmpty)
              OutlinedButton.icon(
                onPressed: enabled ? () => onSelected('') : null,
                icon: const Icon(Icons.close, size: 16),
                label: Text(l10n.clear),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          l10n.optionalBundledImageHelp,
          style: TextStyle(fontSize: 11, color: Color(0xFF718077)),
        ),
      ],
    );
  }

  static String _assetLabel(String path, AppLocalizations l10n) {
    final filename = path.split('/').last;
    return switch (filename) {
      'AdjustableDumbbell.png' => l10n.assetAdjustableDumbbell,
      'bag.png' => l10n.assetBag,
      'bottle.png' => l10n.assetBottle,
      'CasualBackpack.png' => l10n.assetCasualBackpack,
      'ceramic_coffee_mug.png' => l10n.assetCoffeeMug,
      'Classic Sunglasses.png' => l10n.assetSunglasses,
      'ClassicWristwatch.png' => l10n.assetWristwatch,
      "Capture d'écran 2026-12-01 090721.png" => l10n.assetWoodenChair,
      'headphones.png' => l10n.assetHeadphones,
      'coffee.png' => l10n.assetCoffee,
      'Elegant_Silver_Ring.png' => l10n.assetSilverRing,
      'honey_jar.png' => l10n.assetHoneyJar,
      'iphone_13.png' => l10n.assetPhone,
      'modern_table_lamp.png' => l10n.assetTableLamp,
      'sportif_sneakers.png' => l10n.assetSneakers,
      'tote.png' => l10n.assetToteBag,
      'serum.png' => l10n.assetSerum,
      'white_shirt.png' => l10n.assetWhiteShirt,
      'WirelessGamingController.png' => l10n.assetGamingController,
      _ => filename,
    };
  }
}
