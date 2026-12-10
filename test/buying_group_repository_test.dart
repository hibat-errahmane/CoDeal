import 'package:flutter_test/flutter_test.dart';

import 'package:codeal/features/buying_groups/logic/buying_group_cubit.dart';
import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';

import 'support/dummy_buying_group_repository.dart';
import 'support/dummy_seller_promotion_repository.dart';

void main() {
  late DateTime now;
  late DummySellerPromotionRepository promotions;
  late DummyBuyingGroupRepository repository;

  setUp(() {
    now = DateTime(2026, 11, 28, 12);
    promotions = DummySellerPromotionRepository();
    repository = DummyBuyingGroupRepository(
      promotions: promotions,
      clock: () => now,
      initialGroups: const [],
    );
  });

  tearDown(() {
    repository.dispose();
    promotions.dispose();
  });

  test('Firestore group maps preserve member and lifecycle data', () {
    final joinedAt = now.subtract(const Duration(minutes: 5));
    final group = BuyingGroup.fromMap('group-live-1', {
      'promotionId': 'promotion-live-1',
      'name': 'Live group',
      'creatorId': 'buyer-1',
      'creatorName': 'Buyer One',
      'targetUnits': 8,
      'participantGoal': 4,
      'members': {
        'buyer-1': {'userName': 'Buyer One', 'qty': 2, 'joinedAt': joinedAt},
        'buyer-2': {'userName': 'Buyer Two', 'qty': 1, 'joinedAt': joinedAt},
      },
      'totalUnits': 3,
      'status': 'forming',
      'unitPrice': 15000,
      'basePrice': 22500,
      'lifecyclePhase': 'sellerConfirmed',
    });

    expect(group.id, 'group-live-1');
    expect(group.activeParticipantCount, 2);
    expect(group.committedQuantity, 3);
    expect(group.creatorName, 'Buyer One');
    expect(group.currentPhase(now), GroupLifecyclePhase.sellerConfirmed);

    final serialized = group.toMap();
    expect(serialized['promotionId'], 'promotion-live-1');
    expect(serialized['memberIds'], ['buyer-1', 'buyer-2']);
    expect(serialized['totalUnits'], 3);
  });

  test('buying group Cubit tracks repository changes', () async {
    final cubit = BuyingGroupCubit(repository: repository);
    addTearDown(cubit.close);

    final created = await cubit.createGroup(
      promotionId: 'promo_soundcore_q45',
      name: 'Cubit group',
      targetQuantity: 10,
      initialQuantity: 1,
      deadline: now.add(const Duration(days: 1)),
    );

    expect(cubit.findById(created.id), same(created));
    expect(cubit.state.groups, contains(same(created)));
  });

  test('Firestore promotion maps expose stock and group price tiers', () {
    final promotion = SellerPromotion.fromFirestore('promo-live-1', {
      'sellerId': 'seller-1',
      'title': 'Live headphones',
      'seller': 'Seller One',
      'basePrice': 20000,
      'tiers': [
        {'minQuantity': 1, 'pricePerUnit': 20000},
        {'minQuantity': 5, 'pricePerUnit': 15000},
      ],
      'stock': 12,
      'reservedUnits': 3,
      'isActive': true,
      'delivery': 'Available',
      'minGroupTarget': 4,
      'maxGroupTarget': 10,
      'allowBuyerCreatedGroups': false,
    });

    expect(promotion.id, 'promo-live-1');
    expect(promotion.availableStock, 9);
    expect(promotion.quantityThresholds, [5]);
    expect(promotion.lowestPrice, 15000);
    expect(promotion.deliveryAvailable, isTrue);
    expect(promotion.minGroupTarget, 4);
    expect(promotion.maxGroupTarget, 10);
    expect(promotion.allowBuyerCreatedGroups, isFalse);
  });

  test('demo repositories provide varied groups and promotion options', () {
    final demoPromotions = DummySellerPromotionRepository();
    final demoRepository = DummyBuyingGroupRepository(
      promotions: demoPromotions,
      clock: () => now,
    );
    addTearDown(demoRepository.dispose);
    addTearDown(demoPromotions.dispose);

    expect(demoPromotions.activePromotions, hasLength(8));
    expect(demoRepository.groups, hasLength(16));
    expect(
      demoRepository.groups.map((group) => group.statusAt(now)).toSet(),
      containsAll({
        BuyingGroupStatus.open,
        BuyingGroupStatus.targetReached,
        BuyingGroupStatus.expired,
        BuyingGroupStatus.cancelled,
      }),
    );
    final demoBuyerGroups = demoRepository.groups
        .where(
          (group) =>
              group.participantFor(demoRepository.currentActor.id) != null,
        )
        .toList();
    expect(demoBuyerGroups, hasLength(10));
    expect(
      demoBuyerGroups.map((group) => group.statusAt(now)).toSet(),
      containsAll({
        BuyingGroupStatus.open,
        BuyingGroupStatus.targetReached,
        BuyingGroupStatus.expired,
        BuyingGroupStatus.cancelled,
      }),
    );
    expect(demoBuyerGroups.any((group) => group.deadline == null), isTrue);
    expect(
      demoBuyerGroups.where(
        (group) => group.statusAt(now) == BuyingGroupStatus.open,
      ),
      hasLength(4),
    );
    expect(
      demoBuyerGroups.where(
        (group) => group.statusAt(now) == BuyingGroupStatus.targetReached,
      ),
      hasLength(2),
    );
    expect(
      demoBuyerGroups.where(
        (group) => group.statusAt(now) == BuyingGroupStatus.expired,
      ),
      hasLength(2),
    );
    expect(
      demoBuyerGroups.where(
        (group) => group.statusAt(now) == BuyingGroupStatus.cancelled,
      ),
      hasLength(2),
    );
    expect(
      demoRepository.findById('group_cancelled_speaker')?.cancelledBy,
      GroupCancellationSource.seller,
    );
    expect(
      demoRepository.findById('group_annaba_tote_cancelled')?.cancelledBy,
      GroupCancellationSource.creator,
    );
  });

  test(
    'creates a group tied to a live promotion and counts its creator',
    () async {
      final group = await repository.createGroup(
        promotionId: 'promo_soundcore_q45',
        name: 'Algiers Headphone Crew',
        targetQuantity: 10,
        initialQuantity: 2,
        deadline: now.add(const Duration(days: 1)),
      );

      expect(group.promotionId, 'promo_soundcore_q45');
      expect(group.committedQuantity, 2);
      expect(
        group.activeParticipants.single.userId,
        repository.currentActor.id,
      );
    },
  );

  test('group creator can cancel and the source is recorded', () async {
    final group = await _createGroup(repository, now);

    final cancelled = await repository.cancelGroup(groupId: group.id);

    expect(cancelled.isCancelled, isTrue);
    expect(cancelled.cancelledBy, GroupCancellationSource.creator);
    expect(cancelled.statusAt(now), BuyingGroupStatus.cancelled);
  });

  test('promotion seller can cancel the group', () async {
    final group = await _createGroup(repository, now);
    final promotion = promotions.findById(group.promotionId)!;
    final sellerRepository = DummyBuyingGroupRepository(
      promotions: promotions,
      clock: () => now,
      initialGroups: [group],
      actor: GroupActor(id: promotion.sellerId, name: promotion.sellerName),
    );
    addTearDown(sellerRepository.dispose);

    final cancelled = await sellerRepository.cancelGroup(groupId: group.id);

    expect(cancelled.cancelledBy, GroupCancellationSource.seller);
    expect(cancelled.statusAt(now), BuyingGroupStatus.cancelled);
  });

  test('unrelated buyers cannot cancel a group', () async {
    final group = await _createGroup(repository, now);
    final otherBuyerRepository = DummyBuyingGroupRepository(
      promotions: promotions,
      clock: () => now,
      initialGroups: [group],
      actor: const GroupActor(id: 'buyer_other', name: 'Other buyer'),
    );
    addTearDown(otherBuyerRepository.dispose);

    await expectLater(
      otherBuyerRepository.cancelGroup(groupId: group.id),
      throwsA(isA<GroupActionException>()),
    );
    expect(otherBuyerRepository.findById(group.id)?.isCancelled, isFalse);
  });

  test('expired groups cannot be cancelled', () async {
    final group = await _createGroup(repository, now);
    now = now.add(const Duration(days: 2));

    await expectLater(
      repository.cancelGroup(groupId: group.id),
      throwsA(isA<GroupActionException>()),
    );
    expect(repository.findById(group.id)?.isCancelled, isFalse);
  });

  test(
    'joining and leaving selected quantities keeps committed total accurate',
    () async {
      final group = await _createGroup(repository, now);
      final joined = await repository.joinGroup(groupId: group.id, quantity: 3);
      expect(joined.committedQuantity, 4);
      expect(joined.participantFor(repository.currentActor.id)?.quantity, 4);

      final partialLeave = await repository.leaveGroup(
        groupId: group.id,
        quantity: 1,
      );
      expect(partialLeave.committedQuantity, 3);
      expect(
        partialLeave.participantFor(repository.currentActor.id)?.quantity,
        3,
      );

      final fullLeave = await repository.leaveGroup(
        groupId: group.id,
        quantity: 3,
      );
      expect(fullLeave.committedQuantity, 0);
      expect(fullLeave.participantFor(repository.currentActor.id), isNull);
      expect(fullLeave.participants.single.status, ParticipantStatus.left);
    },
  );

  test('rejects quantity beyond the group threshold', () async {
    final group = await _createGroup(repository, now, initialQuantity: 9);

    await expectLater(
      repository.joinGroup(groupId: group.id, quantity: 2),
      throwsA(isA<GroupActionException>()),
    );
    expect(repository.findById(group.id)?.committedQuantity, 9);
  });

  test(
    'active commitments across groups cannot exceed promotion stock',
    () async {
      for (var i = 0; i < 3; i++) {
        await repository.createGroup(
          promotionId: 'promo_soundcore_q45',
          name: 'Group $i',
          targetQuantity: 10,
          initialQuantity: 8,
          deadline: now.add(const Duration(days: 1)),
        );
      }

      await expectLater(
        repository.createGroup(
          promotionId: 'promo_soundcore_q45',
          name: 'Out of stock group',
          targetQuantity: 10,
          initialQuantity: 1,
          deadline: now.add(const Duration(days: 1)),
        ),
        throwsA(isA<GroupActionException>()),
      );
    },
  );

  test('expired groups reject new joins and membership changes', () async {
    final group = await _createGroup(repository, now);
    now = now.add(const Duration(days: 2));

    expect(
      repository.findById(group.id)?.statusAt(now),
      BuyingGroupStatus.expired,
    );
    await expectLater(
      repository.joinGroup(groupId: group.id, quantity: 1),
      throwsA(isA<GroupActionException>()),
    );

    await expectLater(
      repository.leaveGroup(groupId: group.id, quantity: 1),
      throwsA(isA<GroupActionException>()),
    );
    expect(repository.findById(group.id)?.committedQuantity, 1);
  });

  test('rejects a deadline that has already passed', () async {
    await expectLater(
      repository.createGroup(
        promotionId: 'promo_soundcore_q45',
        name: 'Past deadline',
        targetQuantity: 10,
        initialQuantity: 1,
        deadline: now,
      ),
      throwsA(isA<GroupActionException>()),
    );
  });

  test('a group without a deadline does not expire', () async {
    final group = await repository.createGroup(
      promotionId: 'promo_soundcore_q45',
      name: 'No deadline group',
      targetQuantity: 10,
      initialQuantity: 1,
      deadline: null,
    );

    expect(group.deadline, isNull);
    expect(
      group.statusAt(now.add(const Duration(days: 365))),
      BuyingGroupStatus.open,
    );
  });

  test('only active group members can send chat messages', () async {
    final group = await _createGroup(repository, now);
    await repository.leaveGroup(groupId: group.id, quantity: 1);

    await expectLater(
      repository.sendChatMessage(
        groupId: group.id,
        text: 'Can I still message this group?',
      ),
      throwsA(isA<GroupActionException>()),
    );
    expect(repository.findById(group.id)?.messages, isEmpty);
  });
}

Future<BuyingGroup> _createGroup(
  DummyBuyingGroupRepository repository,
  DateTime now, {
  int initialQuantity = 1,
}) => repository.createGroup(
  promotionId: 'promo_soundcore_q45',
  name: 'Test group',
  targetQuantity: 10,
  initialQuantity: initialQuantity,
  deadline: now.add(const Duration(days: 1)),
);
