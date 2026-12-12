
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_create_promotion_screen.dart';

import 'support/dummy_buying_group_repository.dart';
import 'support/dummy_seller_promotion_repository.dart';

void main() {
  testWidgets('seller can add and edit multiple price tiers', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final promotions = DummySellerPromotionRepository();
    final groups = DummyBuyingGroupRepository(promotions: promotions);
    addTearDown(() {
      groups.dispose();
      promotions.dispose();
    });

    Widget buildApp(Widget home) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider<SellerPromotionRepository>.value(value: promotions),
          ChangeNotifierProvider<BuyingGroupRepository>.value(value: groups),
        ],
        child: Builder(
          builder: (context) => BlocProvider<BuyingGroupCubit>(
            create: (_) => BuyingGroupCubit(repository: context.read<BuyingGroupRepository>()),
            child: MaterialApp(home: home),
          ),
        ),
      );
    }

    await tester.pumpWidget(buildApp(const SellerCreatePromotionScreen()));

    final stockField = find.byType(TextFormField).at(2);
    await tester.scrollUntilVisible(stockField, 250, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.enterText(stockField, '20');

    final editTier = find.text('Edit tier');
    await tester.scrollUntilVisible(editTier, 250, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(editTier.first);
    await tester.pumpAndSettle();
    final dialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(dialogFields.last, '12000');
    await tester.tap(find.text('Save tier'));
    await tester.pumpAndSettle();

    final addTierButton = find.text('Add price tier');
    await tester.scrollUntilVisible(addTierButton, 250, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(addTierButton);
    await tester.pumpAndSettle();

    final secondEdit = find.text('Edit tier').last;
    await tester.scrollUntilVisible(secondEdit, 250, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(secondEdit);
    await tester.pumpAndSettle();
    final groupDialogFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(groupDialogFields.at(0), '5');
    await tester.enterText(groupDialogFields.at(1), '10000');
    await tester.tap(find.text('Save tier'));
    await tester.pumpAndSettle();

    expect(find.text('Edit tier'), findsNWidgets(2));
    expect(find.textContaining('5+'), findsOneWidget);
  });
}
