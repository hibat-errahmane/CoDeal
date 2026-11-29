import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/repositories/buying_group_repository.dart';
import 'package:codeal/features/buying_groups/repositories/dummy_buying_group_repository.dart';
import 'package:codeal/features/buying_groups/repositories/dummy_seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buying_groups/screens/groups/buying_groups_screen.dart';
import 'package:codeal/features/buying_groups/screens/groups/group_chat_screen.dart';
import 'package:codeal/features/buying_groups/screens/groups/group_status_screens.dart';
import 'package:codeal/features/buying_groups/screens/groups/invite_group_screen.dart';
import 'package:codeal/features/buying_groups/screens/groups/join_group_screen.dart';
import 'package:codeal/features/buying_groups/screens/groups/publish_buyer_request_screen.dart';
import 'package:codeal/features/buying_groups/widgets/buying_group_dialogs.dart';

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
      child: MaterialApp(home: home),
    );
  }

  testWidgets(
    'My Groups screen shows filter chips, publish button and switches tabs',
    (tester) async {
      await tester.pumpWidget(buildApp(const BuyingGroupsScreen()));

      expect(find.text('Buying groups'), findsOneWidget);
      expect(find.text('Better deals, your people.'), findsOneWidget);
      expect(find.text('Publish a buyer request'), findsOneWidget);
      expect(
        find.text(
          '10 groups joined by Demo Buyer · 16 community deals forming',
        ),
        findsOneWidget,
      );
      expect(find.text('Algiers Headphone Crew'), findsOneWidget);
      expect(find.text('Oran Reusable Bag Group'), findsNothing);

      // Filter chips
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Nearly'), findsOneWidget);
      expect(find.text('Expired'), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);

      // Switch to Completed tab
      await tester.tap(find.text('Completed'));
      await tester.pumpAndSettle();
      expect(find.byType(BuyingGroupsScreen), findsOneWidget);
      expect(find.text('Setif Trail Bottle Buyers'), findsOneWidget);

      // Expired and cancelled groups have separate filters.
      await tester.tap(find.text('Expired'));
      await tester.pumpAndSettle();
      expect(find.text('Previous Serum Group'), findsOneWidget);

      await tester.tap(find.text('Cancelled'));
      await tester.pumpAndSettle();
      expect(find.text('Coastal Speaker Group'), findsOneWidget);
    },
  );

  testWidgets('buyer groups screen can embed in the main buyer navigation', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(const BuyingGroupsScreen(embedded: true)));

    expect(find.text('Algiers Headphone Crew'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(find.text('Explore'), findsNothing);
    expect(find.text('Profile'), findsNothing);
  });

  test('lifecycle status selects the screen for the current phase', () {
    Widget screenFor(String groupId) => groupLifecycleScreenFor(
      groups.groups.firstWhere((group) => group.id == groupId),
      groups.currentTime,
    );

    expect(screenFor('group_algiers_headphones'), isA<FormingGroupScreen>());
    expect(screenFor('group_setif_bottles'), isA<TargetReachedScreen>());
    expect(screenFor('group_expired_serum'), isA<ExpiredGroupScreen>());
    expect(screenFor('group_cancelled_speaker'), isA<CancelledGroupScreen>());
  });

  testWidgets(
    'Leave group confirmation dialog renders exactly as in PDF Page 1 and triggers confirm',
    (tester) async {
      final group = groups.groups.first;
      bool leaveConfirmed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => LeaveGroupConfirmationDialog.show(
                context,
                group: group,
                userQuantity: 2,
                onConfirmLeave: () => leaveConfirmed = true,
              ),
              child: const Text('Open Leave Dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Leave Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Leave this group?'), findsOneWidget);
      expect(
        find.text(
          'Your 2 committed units will be released. Your place and agreed price will not be reserved. You can leave only while the group is Forming.',
        ),
        findsOneWidget,
      );
      expect(find.text('After leaving ${group.name}'), findsOneWidget);
      expect(find.text('Stay in group'), findsOneWidget);
      expect(find.text('Leave and release 2 units'), findsOneWidget);

      await tester.tap(find.text('Leave and release 2 units'));
      await tester.pumpAndSettle();

      expect(leaveConfirmed, isTrue);
    },
  );

  testWidgets(
    'Increase quantity dialog renders exactly as in PDF Page 65 and triggers confirm',
    (tester) async {
      final group = groups.groups.first;
      bool increaseConfirmed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => IncreaseQuantityDialog.show(
                context,
                group: group,
                userCurrentQuantity: 2,
                additionalQuantity: 2,
                onConfirmIncrease: () => increaseConfirmed = true,
              ),
              child: const Text('Open Increase Dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Increase Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Increase your quantity?'), findsOneWidget);
      expect(find.text('Your quantity: 2 → 4 units'), findsOneWidget);
      expect(
        find.text('Confirm 4 units · both targets reached'),
        findsOneWidget,
      );
      expect(find.text('Keep 2 units'), findsOneWidget);

      await tester.tap(find.text('Confirm 4 units · both targets reached'));
      await tester.pumpAndSettle();

      expect(increaseConfirmed, isTrue);
    },
  );

  testWidgets(
    'Connection lost dialog renders exactly as in PDF Page 23 and retries',
    (tester) async {
      bool retried = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => ConnectionLostDialog.show(
                context,
                onRetry: () => retried = true,
              ),
              child: const Text('Open Connection Dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Connection Dialog'));
      await tester.pumpAndSettle();

      expect(find.text('Connection lost'), findsOneWidget);
      expect(find.text('No duplicate requests'), findsOneWidget);
      expect(find.text('Retry group refresh'), findsOneWidget);
      expect(find.text('Keep last saved view'), findsOneWidget);

      await tester.tap(find.text('Retry group refresh'));
      await tester.pumpAndSettle();

      expect(retried, isTrue);
    },
  );

  testWidgets(
    'Group chat screen sends message and renders conversation thread',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final group = groups.groups.first;
      await tester.pumpWidget(buildApp(GroupChatScreen(groupId: group.id)));

      expect(find.byType(GroupChatScreen), findsOneWidget);
      expect(find.text('OCTOBER 21, 2026'), findsOneWidget);
      expect(find.text('Welcome to ${group.name}'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Testing message send!');
      await tester.tap(find.byIcon(Icons.send));
      await tester.pumpAndSettle();

      expect(find.text('Testing message send!'), findsOneWidget);
    },
  );

  testWidgets('non-members cannot open a group chat', (tester) async {
    final group = groups.groups.firstWhere((g) => g.id == 'group_oran_totes');
    await tester.pumpWidget(buildApp(GroupChatScreen(groupId: group.id)));

    expect(find.text('Join this group to access its chat.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('Invite group screen shows preview and copy button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final group = groups.groups.first;
    await tester.pumpWidget(buildApp(InviteGroupScreen(group: group)));

    expect(find.text('Invite your people'), findsOneWidget);
    expect(find.text('Great sound is\nbetter shared.'), findsOneWidget);
    expect(find.text('Copy Link'), findsOneWidget);
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
  });

  testWidgets(
    'Join group multi-step screen flows from location selection to review commitment',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final group = groups.groups.firstWhere(
        (g) => g.id == 'group_blida_serum',
      );
      await tester.pumpWidget(buildApp(JoinGroupScreen(group: group)));

      expect(find.text('Join this group'), findsOneWidget);
      expect(find.text('Choose location for this group'), findsOneWidget);
      expect(find.text('Select location to continue'), findsOneWidget);

      await tester.tap(find.text('Select location to continue'));
      await tester.pumpAndSettle();

      expect(find.text('Review your commitment'), findsOneWidget);
      expect(find.text('Confirm and join group'), findsOneWidget);
    },
  );

  testWidgets('Group commitment rules and lifecycle screens render correctly', (
    tester,
  ) async {
    final group = groups.groups.first;

    // Rules screen
    await tester.pumpWidget(const MaterialApp(home: GroupRulesScreen()));
    expect(find.text('Group rules'), findsOneWidget);
    expect(find.text('Two targets. One clear commitment.'), findsOneWidget);

    // Target Reached screen
    await tester.pumpWidget(
      MaterialApp(home: TargetReachedScreen(group: group)),
    );
    expect(find.text('Target reached'), findsOneWidget);
    expect(find.text('View seller response status'), findsOneWidget);

    // Awaiting seller screen
    await tester.pumpWidget(
      MaterialApp(home: AwaitingSellerScreen(group: group)),
    );
    expect(find.text('Awaiting seller'), findsOneWidget);
    expect(find.text('Refresh seller response'), findsOneWidget);

    // Seller confirmed screen
    await tester.pumpWidget(
      MaterialApp(home: SellerConfirmedScreen(group: group)),
    );
    expect(find.text('Seller confirmed'), findsOneWidget);
    expect(find.text('Open my confirmed order'), findsOneWidget);

    // Order tracking screen
    await tester.pumpWidget(
      MaterialApp(home: OrderTrackingScreen(group: group)),
    );
    expect(find.text('Order tracking'), findsOneWidget);
    expect(find.text('Order timeline'), findsOneWidget);
  });

  testWidgets('cancelled group screen identifies who cancelled it', (
    tester,
  ) async {
    final sellerCancelled = groups.findById('group_cancelled_speaker')!;
    await tester.pumpWidget(
      MaterialApp(home: CancelledGroupScreen(group: sellerCancelled)),
    );
    expect(find.textContaining('Cancelled by the seller.'), findsOneWidget);

    final creatorCancelled = groups.findById('group_annaba_tote_cancelled')!;
    await tester.pumpWidget(
      MaterialApp(home: CancelledGroupScreen(group: creatorCancelled)),
    );
    expect(
      find.textContaining('Cancelled by the group creator.'),
      findsOneWidget,
    );
  });

  testWidgets('Publish buyer request multi-step form completes successfully', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(buildApp(const PublishBuyerRequestScreen()));

    expect(find.text('Publish a request'), findsOneWidget);
    expect(find.text('Bring buyers together.'), findsOneWidget);

    // Step 1 -> Step 2
    await tester.tap(find.text('Continue to group setup'));
    await tester.pumpAndSettle();

    expect(find.text('Group setup'), findsOneWidget);
    expect(find.text('Set an exact group size.'), findsOneWidget);
    expect(find.text('Set a group deadline'), findsOneWidget);
    expect(find.text('Deadline date and time'), findsOneWidget);

    // Step 2 -> Step 3
    await tester.tap(find.text('Review request'));
    await tester.pumpAndSettle();

    expect(find.text('Review request'), findsOneWidget);
    expect(find.text('Ready to coordinate?'), findsOneWidget);

    // Step 3 -> Publish
    await tester.tap(find.text('Publish buyer request'));
    await tester.pumpAndSettle();

    expect(find.text('Your group is published.'), findsOneWidget);
  });
}
