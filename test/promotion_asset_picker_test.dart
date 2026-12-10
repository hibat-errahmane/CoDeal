import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:codeal/features/promotions/presentation/widgets/promotion_asset_picker.dart';

void main() {
  testWidgets('new product assets can be selected for a promotion', (
    tester,
  ) async {
    String? selectedAsset;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PromotionAssetPicker(
              selectedAsset: null,
              onSelected: (asset) => selectedAsset = asset,
            ),
          ),
        ),
      ),
    );

    final chairOption = find.bySemanticsLabel('Choose Wooden chair photo');
    final watchOption = find.bySemanticsLabel(
      'Choose Classic Wristwatch photo',
    );
    expect(chairOption, findsOneWidget);
    expect(watchOption, findsOneWidget);

    await tester.ensureVisible(watchOption);
    await tester.tap(watchOption);

    expect(selectedAsset, 'assets/images/ClassicWristwatch.png');
  });
}
