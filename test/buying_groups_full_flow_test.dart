import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';

import 'support/dummy_buying_group_repository.dart';
import 'support/dummy_seller_promotion_repository.dart';

import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';
import 'package:codeal/features/buyer/data/repositories/firestore_buyer_request_repository.dart';
import 'package:codeal/features/buying_groups/presentation/screens/buying_groups_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/create_buying_group_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/group_chat_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/group_status_screens.dart';
import 'package:codeal/features/buying_groups/presentation/screens/invite_group_screen.dart';
import 'package:codeal/features/buying_groups/presentation/screens/join_group_screen.dart';
import 'package:codeal/features/buyer/presentation/screens/publish_buyer_request_screen.dart';
import 'package:codeal/features/buying_groups/presentation/widgets/buying_group_dialogs.dart';

class _FakeBuyerRequestRepository extends FirestoreBuyerRequestRepository {
  _FakeBuyerRequestRepository() : super();

  @override
  Future<String> publishRequest({
    required String productName,
    required String description,
    required String category,
    required String condition,
    required int participantGoal,
    required int initialQuantity,
    required int targetQuantity,
    required String wilaya,
    required String city,
    required bool deliveryAvailable,
    required DateTime? deadline,
  }) async {
    return 'req_test_1';
  }
}

class _LoadingEmptyBuyingGroupRepository extends DummyBuyingGroupRepository {
  _LoadingEmptyBuyingGroupRepository({required super.promotions});

  @override
  List<BuyingGroup> get groups => const [];

  @override
  bool get isLoading => true;
}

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

  Widget buildApp(Widget home, {BuyingGroupRepository? groupRepository}) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SellerPromotionRepository>.value(
          value: promotions,
        ),
        ChangeNotifierProvider<BuyingGroupRepository>.value(
          value: groupRepository ?? groups,
        ),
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

  testWidgets(
    'My Groups screen shows filter chips, publish button and switches tabs',
    (tester) async {
      await tester.pumpWidget(buildApp(const BuyingGroupsScreen()));

      expect(find.text('Buying groups'), findsOneWidget);
      expect(find.text('Better deals, your people.'), findsOneWidget);
      expect(find.text('Publish a buyer request'), findsOneWidget);
      expect(
        find.text(
          '10 groups joined by Demo Buyer · '
          '${groups.groups.where((group) => group.statusAt(groups.currentTime) == BuyingGroupStatus.open).length} '
          'community deals forming',
        ),
        findsOneWidget,
      );
      expect(find.text('Algiers Headphone Crew'), findsOneWidget);
      expect(find.text('Group price: 15000 DZD/u'), findsAtLeastNWidgets(1));
      expect(find.text('Original price: 22500 DZD/u'), findsAtLeastNWidgets(1));
      expect(find.text('Oran Reusable Bag Group'), findsNothing);

      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Nearly'), findsOneWidget);
      expect(find.text('Expired'), findsOneWidget);
      expect(find.text('Cancelled'), findsOneWidget);

      await tester.tap(find.text('Completed'));
      await tester.pumpAndSettle();
      expect(find.byType(BuyingGroupsScreen), findsOneWidget);
      expect(find.text('Setif Trail Bottle Buyers'), findsOneWidget);

      await tester.tap(find.text('Expired'));
      await tester.pumpAndSettle();
      expect(find.text('Previous Serum Group'), findsOneWidget);

      await tester.tap(find.text('Cancelled'));
      await tester.pumpAndSettle();
      expect(find.text('Coastal Speaker Group'), findsOneWidget);
    },
  );

  testWidgets('My Groups screen renders without duplicate navigation tabs', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(const BuyingGroupsScreen()));

    expect(find.text('Algiers Headphone Crew'), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(find.text('Explore'), findsNothing);
    expect(find.text('Profile'), findsNothing);
  });

  testWidgets(
    'promotion group activity includes non-member groups and preserves its promotion when creating',
    (tester) async {
      await tester.pumpWidget(
        buildApp(const BuyingGroupsScreen(promotionId: 'promo_soundcore_q45')),
      );

      await tester.scrollUntilVisible(
        find.text('Bejaia Headphone Group'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Bejaia Headphone Group'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text("Maya's audio circle"),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text("Maya's audio circle"), findsOneWidget);

      await tester.tap(find.text('Create group'));
      await tester.pumpAndSettle();

      expect(find.byType(CreateBuyingGroupScreen), findsOneWidget);
      final selectedPromotionChip = tester.widget<ChoiceChip>(
        find.byKey(const Key('promotion-choice-promo_soundcore_q45')),
      );
      expect(selectedPromotionChip.selected, isTrue);
      expect(
        find.text('Soundcore Q45 Headphones · Verdant Market'),
        findsOneWidget,
      );
    },
  );

  testWidgets('initial filter updates when the screen configuration changes', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp(const BuyingGroupsScreen()));
    expect(find.text('Algiers Headphone Crew'), findsOneWidget);

    await tester.pumpWidget(
      buildApp(const BuyingGroupsScreen(initialFilter: 'Completed')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Setif Trail Bottle Buyers'), findsOneWidget);
    expect(find.text('Algiers Headphone Crew'), findsNothing);
  });

  testWidgets('loading state does not report an empty groups list', (
    tester,
  ) async {
    final loadingGroups = _LoadingEmptyBuyingGroupRepository(
      promotions: promotions,
    );
    addTearDown(loadingGroups.dispose);

    await tester.pumpWidget(
      buildApp(const BuyingGroupsScreen(), groupRepository: loadingGroups),
    );

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('No Active groups right now'), findsNothing);
  });

  testWidgets('create group screen preselects the promotion from Explore', (
    tester,
  ) async {
    final selectedPromotion = promotions.activePromotions.last;

    await tester.pumpWidget(
      buildApp(
        CreateBuyingGroupScreen(initialPromotionId: selectedPromotion.id),
      ),
    );

    expect(find.byType(CreateBuyingGroupScreen), findsOneWidget);
    final selectedPromotionChip = tester.widget<ChoiceChip>(
      find.byKey(Key('promotion-choice-${selectedPromotion.id}')),
    );
    expect(selectedPromotionChip.selected, isTrue);
    expect(
      find.text('${selectedPromotion.productName} · ${selectedPromotion.sellerName}'),
      findsOneWidget,
    );
  });

  testWidgets(
    'create group saves participant goal and location from the form',
    (tester) async {
      final selectedPromotion = promotions.activePromotions.last;
      await tester.pumpWidget(
        buildApp(
          CreateBuyingGroupScreen(initialPromotionId: selectedPromotion.id),
        ),
      );

      final participantGoal = find.byKey(const Key('participant-goal-field'));
      await tester.scrollUntilVisible(
        participantGoal,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(participantGoal, '4');
      final wilaya = find.byKey(const Key('wilaya-field'));
      await tester.scrollUntilVisible(
        wilaya,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(wilaya, 'Oran');
      final city = find.byKey(const Key('city-field'));
      await tester.scrollUntilVisible(
        city,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(city, 'Bir El Djir');
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      final createButton = find.widgetWithText(ElevatedButton, 'Create group');
      if (createButton.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          createButton,
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
      }
      expect(createButton, findsOneWidget);
      expect(
        tester.widget<ElevatedButton>(createButton).onPressed,
        isNotNull,
      );
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      final createdGroup = groups.groups.firstWhere(
        (group) => group.creatorId == groups.currentActor.id,
      );
      expect(createdGroup.targetParticipants, 4);
      expect(createdGroup.location, 'Bir El Djir, Oran');
      expect(
        createdGroup.deliveryAvailable,
        selectedPromotion.deliveryAvailable,
      );
    },
  );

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

  testWidgets('Group chat screen sends messages locally in its UI', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final group = groups.groups.first;
    final savedMessageCount = group.messages.length;
    await tester.pumpWidget(buildApp(GroupChatScreen(group: group)));

    expect(find.byType(GroupChatScreen), findsOneWidget);
    expect(find.textContaining('Welcome to the group chat!'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Testing message send!');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('Testing message send!'), findsOneWidget);
    expect(groups.findById(group.id)!.messages.length, savedMessageCount);
  });

  testWidgets('chat UI is available without a membership check', (
    tester,
  ) async {
    final group = groups.groups.firstWhere((g) => g.id == 'group_oran_totes');
    await tester.pumpWidget(buildApp(GroupChatScreen(group: group)));

    expect(find.text(group.name), findsWidgets);
    expect(find.byType(TextField), findsOneWidget);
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
      expect(find.text('Review commitment'), findsOneWidget);

      await tester.tap(find.text('Review commitment'));
      await tester.pumpAndSettle();

      expect(find.text('Review your commitment'), findsOneWidget);
      expect(find.text('Confirm and join group'), findsOneWidget);
      await tester.tap(find.text('Confirm and join group'));
      await tester.pumpAndSettle();

      expect(
        groups
            .findById(group.id)!
            .participantFor(groups.currentActor.id)!
            .quantity,
        2,
      );
      expect(groups.deliveryLocationFor(group.id, groups.currentActor.id), {
        'wilaya': 'Alger',
        'city': 'Alger Centre',
      });
    },
  );

  testWidgets('Group commitment rules and lifecycle screens render correctly', (
    tester,
  ) async {
    final group = groups.groups.first;

    await tester.pumpWidget(const MaterialApp(home: GroupRulesScreen()));
    expect(find.text('Group rules'), findsOneWidget);
    expect(find.text('Two targets. One clear commitment.'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(home: TargetReachedScreen(group: group)),
    );
    expect(find.text('Target reached'), findsOneWidget);
    expect(find.text('View seller response status'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(home: AwaitingSellerScreen(group: group)),
    );
    expect(find.text('Awaiting seller'), findsOneWidget);
    expect(find.text('Refresh seller response'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(home: SellerConfirmedScreen(group: group)),
    );
    expect(find.text('Seller confirmed'), findsOneWidget);
    expect(find.text('Open my confirmed order'), findsOneWidget);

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
    expect(find.textContaining('Cancelled by Seller.'), findsOneWidget);

    final creatorCancelled = groups.findById('group_annaba_tote_cancelled')!;
    await tester.pumpWidget(
      MaterialApp(home: CancelledGroupScreen(group: creatorCancelled)),
    );
    expect(find.textContaining('Cancelled by group creator.'), findsOneWidget);
  });

  testWidgets('Publish buyer request multi-step form completes successfully', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      buildApp(
        PublishBuyerRequestScreen(
          requestRepository: _FakeBuyerRequestRepository(),
        ),
      ),
    );

    expect(find.text('Publish a request'), findsOneWidget);
    expect(find.text('Bring buyers together.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'USB-C Charger');
    await tester.tap(find.text('Continue to group setup'));
    await tester.pumpAndSettle();

    expect(find.text('Group setup'), findsOneWidget);
    expect(find.text('Set an exact group size.'), findsOneWidget);
    expect(find.text('Set a group deadline'), findsOneWidget);
    expect(find.text('Deadline date and time'), findsOneWidget);

    await tester.tap(find.text('Review request'));
    await tester.pumpAndSettle();

    expect(find.text('Review request'), findsOneWidget);
    expect(find.text('Ready to coordinate?'), findsOneWidget);

    final publishButton = find.text('Publish buyer request');
    await tester.scrollUntilVisible(
      publishButton,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(publishButton);
    await tester.pumpAndSettle();

    expect(find.text('Your request is published!'), findsOneWidget);
  });
}
