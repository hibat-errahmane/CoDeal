import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';

import 'support/dummy_buying_group_repository.dart';
import 'support/dummy_seller_promotion_repository.dart';

import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_groups_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_business_profile_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_create_promotion_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_groups_screen.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_manage_promotion_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_orders_screens.dart';
import 'package:codeal/features/promotions/presentation/screens/seller_buying_group_promotions_screen.dart';
import 'package:codeal/features/seller/presentation/screens/seller_workspace_shell.dart';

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

  Widget buildApp(Widget home) {
    return MultiProvider(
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
          child: MaterialApp(home: home),
        ),
      ),
    );
  }

  test(
    'seller promotion repository publishes promotions and updates stock',
    () async {
      final beforeCount = promotions
          .promotionsForSeller('seller_verdant_market')
          .length;
      expect(beforeCount, 3);

      final created = await promotions.publishPromotion(
        sellerId: 'seller_verdant_market',
        sellerName: 'Verdant Market',
        productName: 'Mechanical Keyboard K8',
        description: 'Compact wireless mechanical keyboard.',
        condition: 'New',
        category: 'Electronics',
        totalStock: 25,
        image: 'assets/images/headphones.png',
        tiers: const [
          PriceTier(minQuantity: 1, unitPrice: 18000),
          PriceTier(minQuantity: 5, unitPrice: 14500),
          PriceTier(minQuantity: 10, unitPrice: 12000),
        ],
        minGroupTarget: 5,
        maxGroupTarget: 10,
        allowBuyerCreatedGroups: true,
        deliveryAvailable: true,
        location: 'Alger Centre, Alger',
      );

      expect(created.isLive, isTrue);
      expect(created.lowestPrice, 12000);
      expect(created.tiers.last.savings, 6000);
      expect(
        promotions.promotionsForSeller('seller_verdant_market').length,
        beforeCount + 1,
      );
      expect(promotions.findById(created.id), isNotNull);

      await expectLater(
        promotions.updateStock(
          promotionId: created.id,
          newTotalStock: 4,
          committedUnits: 5,
        ),
        throwsA(isA<GroupActionException>()),
      );

      final updated = await promotions.updateStock(
        promotionId: created.id,
        newTotalStock: 30,
        committedUnits: 5,
      );
      expect(updated.totalStock, 30);
      expect(updated.availableStock, 25);
    },
  );

  test(
    'seller can approve or reject groups and advance order phases',
    () async {
      final awaiting = groups.findById('group_noahs_listening_crew')!;
      expect(
        awaiting.currentPhase(groups.currentTime),
        GroupLifecyclePhase.awaitingSeller,
      );

      final approved = await groups.approveGroup(groupId: awaiting.id);
      expect(
        approved.currentPhase(groups.currentTime),
        GroupLifecyclePhase.sellerConfirmed,
      );

      final completed = await groups.advanceOrderPhase(
        groupId: awaiting.id,
        nextPhase: GroupLifecyclePhase.completed,
      );
      expect(
        completed.currentPhase(groups.currentTime),
        GroupLifecyclePhase.completed,
      );
    },
  );

  testWidgets('buying groups screen has no role switch control', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(buildApp(const BuyingGroupsScreen()));

    expect(find.text('Buying groups'), findsOneWidget);
    expect(find.text('Seller'), findsNothing);
    expect(find.text('Buyer'), findsNothing);
  });

  testWidgets(
    'seller workspace navigates between promotions, groups and business',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        buildApp(const SellerWorkspaceShell(initialTab: 1)),
      );

      expect(find.byType(SellerPromotionsScreen), findsOneWidget);
      expect(find.text('Your storefront, live.'), findsOneWidget);
      expect(find.text('Barista Mini Espresso Machine'), findsOneWidget);

      await tester.tap(find.text('Groups'));
      await tester.pumpAndSettle();
      expect(find.byType(SellerGroupsScreen), findsOneWidget);
      expect(find.text('Better deals, your people.'), findsOneWidget);
      expect(find.text("Noah's listening crew"), findsOneWidget);

      await tester.tap(find.text('Business'));
      await tester.pumpAndSettle();
      expect(find.byType(SellerBusinessProfileScreen), findsOneWidget);
      expect(find.text('Business details'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              (w.data ?? '').contains('Business verification') &&
              (w.data ?? '').contains('VERIFIED'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('seller can save profile details outside the default locations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      buildApp(const SellerWorkspaceShell(initialTab: 4)),
    );
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Edit profile & store'), findsOneWidget);
    final wilayaDropdown = find.byType(DropdownButtonFormField<String>).first;
    await tester.scrollUntilVisible(
      wilayaDropdown,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(wilayaDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oran').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(promotions.businessProfile.wilaya, 'Oran');
  });

  testWidgets(
    'seller group details hide buyer joining and membership actions',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildApp(const SellerGroupsScreen()));
      await tester.tap(find.text('Algiers Headphone Crew').first);
      await tester.pumpAndSettle();

      expect(find.text('Seller group details'), findsOneWidget);
      expect(find.text('Back to Seller Groups'), findsOneWidget);
      expect(find.text('Join Group'), findsNothing);
      expect(find.textContaining('Increase my quantity'), findsNothing);
      expect(find.text('Leave group...'), findsNothing);
      expect(find.text('Share Group'), findsNothing);
      expect(find.text('Open Chat'), findsNothing);
    },
  );

  testWidgets(
    'seller groups screen supports embedding and seller-specific data scope',
    (tester) async {
      await tester.pumpWidget(
        buildApp(
          const SellerGroupsScreen(
            embedded: true,
            sellerId: 'seller_not_configured',
          ),
        ),
      );

      expect(find.byType(AppBar), findsNothing);
      expect(find.text('SELLER WORKSPACE'), findsNothing);
      expect(
        find.text('0 groups · 0 participating buyers · 0 promotions'),
        findsOneWidget,
      );
      expect(find.text('All promotions'), findsOneWidget);
      expect(find.text('Algiers Headphone Crew'), findsNothing);
    },
  );

  testWidgets(
    'Seller Create -> Review -> Published promotion flow publishes live deal',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildApp(const SellerCreatePromotionScreen()));

      expect(find.text('A good deal starts here.'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).first,
        'Studio Monitor Pro',
      );

      final stockField = find.byType(TextFormField).at(2);
      await tester.scrollUntilVisible(
        stockField,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.enterText(stockField, '20');

      final baseTierEditButton = find.text('Edit tier');
      await tester.scrollUntilVisible(
        baseTierEditButton,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(baseTierEditButton.first);
      await tester.pumpAndSettle();
      final baseTierDialogFields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(baseTierDialogFields.last, '12000');
      await tester.tap(find.text('Save tier'));
      await tester.pumpAndSettle();

      final addTierButton = find.text('Add price tier');
      await tester.scrollUntilVisible(
        addTierButton,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(addTierButton);
      await tester.pumpAndSettle();

      final groupTierEditButton = find.text('Edit tier').last;
      await tester.scrollUntilVisible(
        groupTierEditButton,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(groupTierEditButton);
      await tester.pumpAndSettle();
      final groupTierDialogFields = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(groupTierDialogFields.at(0), '5');
      await tester.enterText(groupTierDialogFields.at(1), '10000');
      await tester.tap(find.text('Save tier'));
      await tester.pumpAndSettle();

      final reviewButton = find.text('Review seller promotion');
      await tester.scrollUntilVisible(
        reviewButton,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(reviewButton);
      await tester.pumpAndSettle();

      expect(find.byType(SellerReviewPromotionScreen), findsOneWidget);
      expect(find.text('Review your product offer'), findsOneWidget);
      expect(find.text('Studio Monitor Pro'), findsOneWidget);

      final publishButton = find.widgetWithText(
        ElevatedButton,
        'Publish seller promotion',
      );
      await tester.scrollUntilVisible(
        publishButton,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(publishButton, findsOneWidget);
      await tester.tap(publishButton);
      await tester.pumpAndSettle();

      expect(find.byType(SellerPromotionPublishedScreen), findsOneWidget);
      expect(find.text('Your promotion is live.'), findsOneWidget);
      expect(
        promotions.activePromotions.any(
          (p) => p.productName == 'Studio Monitor Pro',
        ),
        isTrue,
      );
    },
  );

  testWidgets(
    'Seller Manage Promotion, Order Management, Approve Group & Verification render',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        buildApp(
          const SellerManagePromotionScreen(promotionId: 'promo_soundcore_q45'),
        ),
      );
      expect(find.text('Manage Promotion'), findsOneWidget);
      expect(find.text('Inventory & stock'), findsOneWidget);

      await tester.pumpWidget(buildApp(const SellerOrderManagementScreen()));
      expect(find.text('Order management'), findsOneWidget);
      expect(find.text('Your orders, without checkout'), findsOneWidget);

      await tester.pumpWidget(
        buildApp(
          const SellerApproveGroupScreen(groupId: 'group_noahs_listening_crew'),
        ),
      );
      expect(find.text('Approve group'), findsOneWidget);
      expect(find.text('Accept and create buyer orders'), findsOneWidget);

      await tester.pumpWidget(buildApp(const BusinessVerifiedScreen()));
      expect(find.text('Your business is verified'), findsOneWidget);

      await tester.pumpWidget(buildApp(const BusinessVerificationFormScreen()));
      expect(find.text('Build trust with every group.'), findsOneWidget);
    },
  );
}
