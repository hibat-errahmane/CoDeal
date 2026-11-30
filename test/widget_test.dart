import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:codeal/bloc/buying_group/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/repositories/buying_group_repository.dart';

import 'support/dummy_buying_group_repository.dart';
import 'support/dummy_seller_promotion_repository.dart';

import 'package:codeal/features/buying_groups/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/screens/groups/buying_groups_screen.dart';

void main() {
  late DummySellerPromotionRepository promotions;
  late DummyBuyingGroupRepository groups;

  setUp(() {
    promotions = DummySellerPromotionRepository();
    groups = DummyBuyingGroupRepository(promotions: promotions);
  });

  tearDown(() {
    groups.dispose();
    promotions.dispose();
  });

  testWidgets('renders demo groups and opens group details', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SellerPromotionRepository>.value(
            value: promotions,
          ),
          ChangeNotifierProvider<BuyingGroupRepository>.value(value: groups),
        ],
        child: Builder(
          builder: (context) => BlocProvider<BuyingGroupCubit>(
            create: (_) => BuyingGroupCubit(
              repository: context.read<BuyingGroupRepository>(),
            ),
            child: const MaterialApp(home: BuyingGroupsScreen()),
          ),
        ),
      ),
    );

    expect(find.text('Buying groups'), findsOneWidget);
    expect(find.text('Algiers Headphone Crew'), findsOneWidget);
    expect(
      find.text('Soundcore Q45 Headphones · Verdant Market'),
      findsOneWidget,
    );

    await tester.tap(find.text('Algiers Headphone Crew'));
    await tester.pumpAndSettle();

    expect(find.text('Group details'), findsOneWidget);
    expect(find.text('Demo Buyer (you)'), findsOneWidget);
    expect(find.text('4 / 10 units committed'), findsOneWidget);
  });
}
