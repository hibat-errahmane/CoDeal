import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';

class DummyBuyingGroupRepository extends BuyingGroupRepository {
  DummyBuyingGroupRepository({
    required SellerPromotionRepository promotions,
    DateTime Function()? clock,
    List<BuyingGroup>? initialGroups,
    GroupActor? actor,
  }) : _promotions = promotions,
       _clock = clock ?? DateTime.now,
       _actor = actor ?? _currentActor {
    final now = _clock();
    _groups = List<BuyingGroup>.of(
      initialGroups ??
          [
            BuyingGroup(
              id: 'group_algiers_headphones',
              promotionId: 'promo_soundcore_q45',
              name: 'Algiers Headphone Crew',
              creatorId: 'buyer_sara',
              creatorName: 'Sara',
              targetQuantity: 10,
              targetParticipants: 6,
              location: 'Alger Centre, Alger',
              deliveryAvailable: true,
              unitPrice: 15000,
              originalPrice: 22500,
              deadline: now.add(const Duration(days: 2)),
              messages: [
                GroupChatMessage(
                  id: 'msg_1',
                  senderId: 'buyer_sara',
                  senderName: 'Sara',
                  text: 'Starting a little listening crew 🎧 I will share the invite with friends!',
                  timestamp: now.subtract(const Duration(hours: 6)),
                ),
                GroupChatMessage(
                  id: 'msg_2',
                  senderId: _currentActor.id,
                  senderName: _currentActor.name,
                  text: 'Awesome! Joined for 2 units.',
                  timestamp: now.subtract(const Duration(hours: 2)),
                ),
              ],
              participants: [
                GroupParticipant(
                  userId: 'buyer_sara',
                  userName: 'Sara',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 7)),
                  isCreator: true,
                ),
                GroupParticipant(
                  userId: _currentActor.id,
                  userName: _currentActor.name,
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 2)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_oran_totes',
              promotionId: 'promo_canvas_tote',
              name: 'Oran Reusable Bag Group',
              creatorId: 'buyer_samir',
              targetQuantity: 8,
              deadline: now.add(const Duration(days: 4)),
              participants: [
                GroupParticipant(
                  userId: 'buyer_samir',
                  userName: 'Samir',
                  quantity: 3,
                  joinedAt: now.subtract(const Duration(days: 1)),
                ),
                GroupParticipant(
                  userId: 'buyer_amina',
                  userName: 'Amina',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 9)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_blida_serum',
              promotionId: 'promo_glow_serum',
              name: 'Blida Skincare Circle',
              creatorId: 'buyer_lina',
              targetQuantity: 10,
              deadline: now.add(const Duration(hours: 20)),
              participants: [
                GroupParticipant(
                  userId: 'buyer_lina',
                  userName: 'Lina',
                  quantity: 4,
                  joinedAt: now.subtract(const Duration(hours: 12)),
                ),
                GroupParticipant(
                  userId: 'buyer_nadia',
                  userName: 'Nadia',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 6)),
                ),
                GroupParticipant(
                  userId: 'buyer_yacine',
                  userName: 'Yacine',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 2)),
                ),
                GroupParticipant(
                  userId: _currentActor.id,
                  userName: _currentActor.name,
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(hours: 1)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_setif_bottles',
              promotionId: 'promo_thermal_bottle',
              name: 'Setif Trail Bottle Buyers',
              creatorId: 'buyer_karim',
              targetQuantity: 12,
              deadline: now.add(const Duration(days: 3)),
              participants: [
                GroupParticipant(
                  userId: 'buyer_karim',
                  userName: 'Karim',
                  quantity: 4,
                  joinedAt: now.subtract(const Duration(days: 1)),
                ),
                GroupParticipant(
                  userId: 'buyer_amel',
                  userName: 'Amel',
                  quantity: 3,
                  joinedAt: now.subtract(const Duration(hours: 10)),
                ),
                GroupParticipant(
                  userId: 'buyer_riad',
                  userName: 'Riad',
                  quantity: 3,
                  joinedAt: now.subtract(const Duration(hours: 4)),
                ),
                GroupParticipant(
                  userId: _currentActor.id,
                  userName: _currentActor.name,
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 1)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_tipaza_honey',
              promotionId: 'promo_local_honey',
              name: 'Tipaza Local Honey Group',
              creatorId: 'buyer_meriem',
              targetQuantity: 12,
              deadline: null,
              participants: [
                GroupParticipant(
                  userId: 'buyer_meriem',
                  userName: 'Meriem',
                  quantity: 4,
                  joinedAt: now.subtract(const Duration(hours: 8)),
                ),
                GroupParticipant(
                  userId: 'buyer_ilyes',
                  userName: 'Ilyes',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 3)),
                ),
                GroupParticipant(
                  userId: _currentActor.id,
                  userName: _currentActor.name,
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 1)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_expired_serum',
              promotionId: 'promo_glow_serum',
              name: 'Previous Serum Group',
              creatorId: 'buyer_salma',
              targetQuantity: 6,
              deadline: now.subtract(const Duration(days: 1)),
              participants: [
                GroupParticipant(
                  userId: 'buyer_salma',
                  userName: 'Salma',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(days: 3)),
                ),
                GroupParticipant(
                  userId: _currentActor.id,
                  userName: _currentActor.name,
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(days: 2)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_cancelled_speaker',
              promotionId: 'promo_portable_speaker',
              name: 'Coastal Speaker Group',
              creatorId: 'buyer_amine',
              targetQuantity: 8,
              deadline: now.add(const Duration(days: 2)),
              cancelledBy: GroupCancellationSource.seller,
              participants: [
                GroupParticipant(
                  userId: 'buyer_amine',
                  userName: 'Amine',
                  quantity: 3,
                  joinedAt: now.subtract(const Duration(hours: 14)),
                ),
                GroupParticipant(
                  userId: 'buyer_hana',
                  userName: 'Hana',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 5)),
                ),
                GroupParticipant(
                  userId: _currentActor.id,
                  userName: _currentActor.name,
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(hours: 1)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_tizi_tote_reached',
              promotionId: 'promo_canvas_tote',
              name: 'Tizi Ouzou Tote Buyers',
              creatorId: 'buyer_nadir',
              creatorName: 'Nadir',
              targetQuantity: 4,
              deadline: now.add(const Duration(days: 1)),
              participants: [
                GroupParticipant(
                  userId: 'buyer_nadir',
                  userName: 'Nadir',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 6)),
                ),
                GroupParticipant(
                  userId: _currentActor.id,
                  userName: _currentActor.name,
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 3)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_ouargla_speaker_expired',
              promotionId: 'promo_portable_speaker',
              name: 'Ouargla Speaker Group',
              creatorId: 'buyer_lyes',
              creatorName: 'Lyes',
              targetQuantity: 12,
              deadline: now.subtract(const Duration(hours: 12)),
              participants: [
                GroupParticipant(
                  userId: 'buyer_lyes',
                  userName: 'Lyes',
                  quantity: 3,
                  joinedAt: now.subtract(const Duration(days: 2)),
                ),
                GroupParticipant(
                  userId: _currentActor.id,
                  userName: _currentActor.name,
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(days: 1)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_annaba_tote_cancelled',
              promotionId: 'promo_canvas_tote',
              name: 'Annaba Tote Group',
              creatorId: 'buyer_nour',
              creatorName: 'Nour',
              targetQuantity: 8,
              deadline: now.add(const Duration(days: 2)),
              cancelledBy: GroupCancellationSource.creator,
              participants: [
                GroupParticipant(
                  userId: 'buyer_nour',
                  userName: 'Nour',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 10)),
                ),
                GroupParticipant(
                  userId: _currentActor.id,
                  userName: _currentActor.name,
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(hours: 4)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_constantine_honey',
              promotionId: 'promo_local_honey',
              name: 'Constantine Honey Co-op',
              creatorId: 'buyer_fatiha',
              creatorName: 'Fatiha',
              targetQuantity: 12,
              deadline: now.add(const Duration(days: 1)),
              participants: [
                GroupParticipant(
                  userId: 'buyer_fatiha',
                  userName: 'Fatiha',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 7)),
                ),
                GroupParticipant(
                  userId: _currentActor.id,
                  userName: _currentActor.name,
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 3)),
                ),
                GroupParticipant(
                  userId: 'buyer_rachid',
                  userName: 'Rachid',
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(hours: 1)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_bejaia_headphones',
              promotionId: 'promo_soundcore_q45',
              name: 'Bejaia Headphone Group',
              creatorId: 'buyer_yasmine',
              creatorName: 'Yasmine',
              targetQuantity: 8,
              deadline: now.add(const Duration(days: 5)),
              participants: [
                GroupParticipant(
                  userId: 'buyer_yasmine',
                  userName: 'Yasmine',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 4)),
                ),
                GroupParticipant(
                  userId: 'buyer_bilal',
                  userName: 'Bilal',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 2)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_mayas_audio_circle',
              promotionId: 'promo_soundcore_q45',
              name: "Maya's audio circle",
              creatorId: 'buyer_maya',
              creatorName: 'Maya Chen',
              targetQuantity: 8,
              targetParticipants: 8,
              location: 'Alger Centre, Alger',
              unitPrice: 17250,
              originalPrice: 22500,
              deadline: null,
              participants: [
                GroupParticipant(
                  userId: 'buyer_maya',
                  userName: 'Maya Chen',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 3)),
                  isCreator: true,
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_noahs_listening_crew',
              promotionId: 'promo_soundcore_q45',
              name: "Noah's listening crew",
              creatorId: 'buyer_noah',
              creatorName: 'Noah Williams',
              targetQuantity: 10,
              targetParticipants: 6,
              location: 'Alger Centre, Alger',
              unitPrice: 15000,
              originalPrice: 22500,
              deadline: now.add(const Duration(days: 3)),
              lifecyclePhase: GroupLifecyclePhase.awaitingSeller,
              messages: [
                GroupChatMessage(
                  id: 'msg_noah_1',
                  senderId: 'buyer_noah',
                  senderName: 'Noah Williams',
                  text: 'We hit 6/6 participants and 10/10 units! Awaiting Verdant Market confirmation.',
                  timestamp: now.subtract(const Duration(hours: 2)),
                ),
              ],
              participants: [
                GroupParticipant(
                  userId: 'buyer_noah',
                  userName: 'Noah Williams',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 12)),
                  isCreator: true,
                ),
                GroupParticipant(
                  userId: 'buyer_maya',
                  userName: 'Maya Chen',
                  quantity: 4,
                  joinedAt: now.subtract(const Duration(hours: 10)),
                ),
                GroupParticipant(
                  userId: 'buyer_ethan',
                  userName: 'Ethan Davis',
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(hours: 8)),
                ),
                GroupParticipant(
                  userId: 'buyer_sofia',
                  userName: 'Sofia Patel',
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(hours: 6)),
                ),
                GroupParticipant(
                  userId: 'buyer_lucas',
                  userName: 'Lucas Reed',
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(hours: 4)),
                ),
                GroupParticipant(
                  userId: 'buyer_amara',
                  userName: 'Amara James',
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(hours: 2)),
                ),
              ],
            ),
            BuyingGroup(
              id: 'group_morning_brew_club',
              promotionId: 'promo_barista_espresso',
              name: 'Morning brew club',
              creatorId: 'buyer_ava',
              creatorName: 'Ava Brooks',
              targetQuantity: 10,
              targetParticipants: 10,
              location: 'Alger Centre, Alger',
              unitPrice: 22350,
              originalPrice: 29850,
              deadline: now.add(const Duration(days: 4)),
              lifecyclePhase: GroupLifecyclePhase.preparing,
              participants: [
                for (var i = 0; i < 10; i++)
                  GroupParticipant(
                    userId: 'buyer_brew_$i',
                    userName: i == 0 ? 'Ava Brooks' : 'Buyer ${i + 1}',
                    quantity: 1,
                    joinedAt: now.subtract(Duration(hours: 10 - i)),
                    isCreator: i == 0,
                  ),
              ],
            ),
            BuyingGroup(
              id: 'group_better_desk_club',
              promotionId: 'promo_halo_lamp',
              name: 'Better desk club',
              creatorId: 'buyer_lou',
              creatorName: 'Lou Martin',
              targetQuantity: 8,
              targetParticipants: 8,
              location: 'Alger Centre, Alger',
              unitPrice: 5850,
              originalPrice: 8850,
              deadline: now.add(const Duration(days: 6)),
              participants: [
                GroupParticipant(
                  userId: 'buyer_lou',
                  userName: 'Lou Martin',
                  quantity: 2,
                  joinedAt: now.subtract(const Duration(hours: 9)),
                  isCreator: true,
                ),
                GroupParticipant(
                  userId: 'buyer_ines',
                  userName: 'Ines Kaci',
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(hours: 6)),
                ),
                GroupParticipant(
                  userId: 'buyer_omar',
                  userName: 'Omar Ziani',
                  quantity: 1,
                  joinedAt: now.subtract(const Duration(hours: 4)),
                ),
              ],
            ),
          ],
    );
  }

  static const GroupActor _currentActor = GroupActor(
    id: 'demo_buyer',
    name: 'Demo Buyer',
  );

  final SellerPromotionRepository _promotions;
  final DateTime Function() _clock;
  final GroupActor _actor;
  late final List<BuyingGroup> _groups;
  final Map<String, Map<String, Map<String, String>>> _deliveryLocations = {};
  int _nextGroupId = 0;

  @override
  GroupActor get currentActor => _actor;

  @override
  DateTime get currentTime => _clock();

  @override
  bool get isLoading => false;

  @override
  String? get loadError => null;

  @override
  List<BuyingGroup> get groups => List.unmodifiable(_groups);

  @override
  BuyingGroup? findById(String groupId) {
    for (final group in _groups) {
      if (group.id == groupId) return group;
    }
    return null;
  }

  Map<String, String>? deliveryLocationFor(String groupId, String userId) {
    final location = _deliveryLocations[groupId]?[userId];
    return location == null ? null : Map.unmodifiable(location);
  }

  @override
  int maxJoinQuantity(String groupId) {
    final group = findById(groupId);
    if (group == null ||
        group.statusAt(currentTime) != BuyingGroupStatus.open ||
        group.currentPhase(currentTime) != GroupLifecyclePhase.forming ||
        (group.participantFor(currentActor.id) == null &&
            group.isCapacityFull)) {
      return 0;
    }
    final promotion = _promotions.findById(group.promotionId);
    if (promotion == null) return 0;
    final remainingGroupUnits = group.targetQuantity - group.committedQuantity;
    final remainingStock =
        promotion.availableStock -
        _reservedQuantity(group.promotionId, excludingGroupId: group.id) -
        group.committedQuantity;
    return remainingGroupUnits < remainingStock
        ? remainingGroupUnits
        : remainingStock.clamp(0, promotion.availableStock).toInt();
  }

  @override
  Future<BuyingGroup> createGroup({
    required String promotionId,
    required String name,
    required int targetQuantity,
    required int initialQuantity,
    required DateTime? deadline,
    int targetParticipants = 6,
    String? location,
    bool? deliveryAvailable,
  }) async {
    final promotion = _requirePromotion(promotionId);
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw const GroupActionException('Enter a name for this group.');
    }
    if (!promotion.quantityThresholds.contains(targetQuantity)) {
      throw const GroupActionException(
        'Choose a quantity threshold offered by this promotion.',
      );
    }
    if (targetQuantity > promotion.availableStock) {
      throw const GroupActionException(
        'The promotion does not have enough stock for this target.',
      );
    }
    if (initialQuantity < 1 || initialQuantity > targetQuantity) {
      throw const GroupActionException(
        'Your starting quantity must be between 1 and the group target.',
      );
    }
    if (targetParticipants < 2) {
      throw const GroupActionException(
        'A group must have a target of at least two participants.',
      );
    }
    if (deadline != null && !deadline.isAfter(currentTime)) {
      throw const GroupActionException('Choose a future deadline.');
    }
    if (_reservedQuantity(promotionId) + initialQuantity >
        promotion.availableStock) {
      throw const GroupActionException(
        'There is not enough uncommitted promotion stock for this group.',
      );
    }

    final targetTier = promotion.getUnlockedTier(targetQuantity);
    final group = BuyingGroup(
      id: 'group_${currentTime.microsecondsSinceEpoch}_${_nextGroupId++}',
      promotionId: promotionId,
      name: cleanName,
      creatorId: currentActor.id,
      creatorName: currentActor.name,
      targetQuantity: targetQuantity,
      targetParticipants: targetParticipants,
      location: location ?? promotion.location,
      deliveryAvailable: deliveryAvailable ?? promotion.deliveryAvailable,
      unitPrice: targetTier?.unitPrice ?? promotion.lowestPrice,
      originalPrice: promotion.basePrice,
      deadline: deadline,
      participants: [
        GroupParticipant(
          userId: currentActor.id,
          userName: currentActor.name,
          quantity: initialQuantity,
          joinedAt: currentTime,
          isCreator: true,
        ),
      ],
    );
    _groups.insert(0, group);
    notifyListeners();
    return group;
  }

  @override
  Future<BuyingGroup> approveGroup({required String groupId}) async {
    final index = _indexOf(groupId);
    final group = _groups[index];
    final updated = group.copyWith(
      lifecyclePhase: GroupLifecyclePhase.sellerConfirmed,
    );
    _groups[index] = updated;
    notifyListeners();
    return updated;
  }

  @override
  Future<BuyingGroup> rejectGroup({
    required String groupId,
    String reason = 'supplier shortage',
  }) async {
    final index = _indexOf(groupId);
    final group = _groups[index];
    final updated = group.copyWith(
      cancelledBy: GroupCancellationSource.seller,
      lifecyclePhase: GroupLifecyclePhase.sellerRejected,
    );
    _groups[index] = updated;
    notifyListeners();
    return updated;
  }

  @override
  Future<BuyingGroup> advanceOrderPhase({
    required String groupId,
    required GroupLifecyclePhase nextPhase,
  }) async {
    final index = _indexOf(groupId);
    final group = _groups[index];
    final updated = group.copyWith(lifecyclePhase: nextPhase);
    _groups[index] = updated;
    notifyListeners();
    return updated;
  }

  @override
  Future<BuyingGroup> cancelGroup({required String groupId}) async {
    final index = _indexOf(groupId);
    final group = _groups[index];
    final promotion = _requirePromotion(group.promotionId);
    final actorId = currentActor.id;
    final GroupCancellationSource source;

    if (actorId == group.creatorId) {
      source = GroupCancellationSource.creator;
    } else if (actorId == promotion.sellerId) {
      source = GroupCancellationSource.seller;
    } else {
      throw const GroupActionException(
        'Only the group creator or promotion seller can cancel this group.',
      );
    }

    if (!group.canBeCancelledAt(currentTime)) {
      throw const GroupActionException(
        'This group can no longer be cancelled.',
      );
    }

    final updated = group.copyWith(cancelledBy: source);
    _groups[index] = updated;
    notifyListeners();
    return updated;
  }

  @override
  Future<BuyingGroup> joinGroup({
    required String groupId,
    required int quantity,
    String? deliveryWilaya,
    String? deliveryCity,
  }) async {
    if (quantity < 1) {
      throw const GroupActionException('Choose at least one unit to join.');
    }
    final wilaya = deliveryWilaya?.trim();
    final city = deliveryCity?.trim();
    if ((wilaya == null) != (city == null) ||
        (wilaya != null && wilaya.isEmpty) ||
        (city != null && city.isEmpty)) {
      throw const GroupActionException(
        'Choose both a wilaya and city for your delivery location.',
      );
    }
    final index = _indexOf(groupId);
    final group = _groups[index];
    if (group.statusAt(currentTime) != BuyingGroupStatus.open ||
        group.currentPhase(currentTime) != GroupLifecyclePhase.forming) {
      throw const GroupActionException(
        'This group is closed, expired, or has already reached its target.',
      );
    }
    final existingParticipant = group.participantFor(currentActor.id);
    if (existingParticipant == null && group.isCapacityFull) {
      throw const GroupActionException('This group is full.');
    }
    final promotion = _requirePromotion(group.promotionId);
    if (group.committedQuantity + quantity > group.targetQuantity) {
      throw const GroupActionException(
        'That quantity is more than the remaining group target.',
      );
    }
    final otherReservations = _reservedQuantity(
      group.promotionId,
      excludingGroupId: group.id,
    );
    if (otherReservations + group.committedQuantity + quantity >
        promotion.availableStock) {
      throw const GroupActionException(
        'That quantity exceeds the promotion stock still available.',
      );
    }

    final participants = List<GroupParticipant>.from(group.participants);
    final existingIndex = participants.indexWhere(
      (participant) => participant.userId == currentActor.id,
    );
    if (existingIndex == -1) {
      participants.add(
        GroupParticipant(
          userId: currentActor.id,
          userName: currentActor.name,
          quantity: quantity,
          joinedAt: currentTime,
        ),
      );
    } else {
      final existing = participants[existingIndex];
      participants[existingIndex] = GroupParticipant(
        userId: existing.userId,
        userName: existing.userName,
        quantity:
            (existing.status == ParticipantStatus.active
                ? existing.quantity
                : 0) +
            quantity,
        joinedAt: existing.status == ParticipantStatus.active
            ? existing.joinedAt
            : currentTime,
      );
    }

    final updated = group.copyWith(participants: participants);
    _groups[index] = updated;
    if (wilaya != null && city != null) {
      _deliveryLocations.putIfAbsent(groupId, () => {})[currentActor.id] = {
        'wilaya': wilaya,
        'city': city,
      };
    }
    notifyListeners();
    return updated;
  }

  @override
  Future<BuyingGroup> leaveGroup({
    required String groupId,
    required int quantity,
  }) async {
    if (quantity < 1) {
      throw const GroupActionException('Choose at least one unit to leave.');
    }
    final index = _indexOf(groupId);
    final group = _groups[index];
    if (group.statusAt(currentTime) == BuyingGroupStatus.expired ||
        group.statusAt(currentTime) == BuyingGroupStatus.cancelled ||
        !const {
          GroupLifecyclePhase.forming,
          GroupLifecyclePhase.targetReached,
          GroupLifecyclePhase.awaitingSeller,
        }.contains(group.currentPhase(currentTime))) {
      throw const GroupActionException(
        'You can no longer leave this group after it has closed or the order process has started.',
      );
    }
    final participants = List<GroupParticipant>.from(group.participants);
    final participantIndex = participants.indexWhere(
      (participant) =>
          participant.userId == currentActor.id &&
          participant.status == ParticipantStatus.active,
    );
    if (participantIndex == -1) {
      throw const GroupActionException(
        'You do not have an active membership in this group.',
      );
    }
    final participant = participants[participantIndex];
    if (quantity > participant.quantity) {
      throw GroupActionException(
        'You can leave up to ${participant.quantity} committed units.',
      );
    }
    final remaining = participant.quantity - quantity;
    participants[participantIndex] = participant.copyWith(
      quantity: remaining,
      status: remaining == 0
          ? ParticipantStatus.left
          : ParticipantStatus.active,
    );
    if (remaining == 0) {
      _deliveryLocations[groupId]?.remove(currentActor.id);
    }

    final updated = group.copyWith(participants: participants);
    _groups[index] = updated;
    notifyListeners();
    return updated;
  }

  @override
  Future<void> sendChatMessage({
    required String groupId,
    required String text,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    final index = _indexOf(groupId);
    final group = _groups[index];
    final promotion = _promotions.findById(group.promotionId);
    final isSeller = promotion?.sellerId == currentActor.id;
    if (group.participantFor(currentActor.id) == null && !isSeller) {
      throw const GroupActionException(
        'Join this group to send messages in its chat.',
      );
    }
    final message = GroupChatMessage(
      id: 'msg_${DateTime.now().microsecondsSinceEpoch}',
      senderId: currentActor.id,
      senderName: currentActor.name,
      text: clean,
      timestamp: currentTime,
    );
    final updatedMessages = List<GroupChatMessage>.from(group.messages)
      ..add(message);
    _groups[index] = group.copyWith(messages: updatedMessages);
    notifyListeners();
  }

  int _indexOf(String groupId) {
    final index = _groups.indexWhere((group) => group.id == groupId);
    if (index == -1) {
      throw const GroupActionException('Buying group not found.');
    }
    return index;
  }

  SellerPromotion _requirePromotion(String promotionId) {
    final promotion = _promotions.findById(promotionId);
    if (promotion == null) {
      throw const GroupActionException('This seller promotion is unavailable.');
    }
    return promotion;
  }

  int _reservedQuantity(String promotionId, {String? excludingGroupId}) {
    final now = currentTime;
    return _groups
        .where(
          (group) =>
              group.promotionId == promotionId &&
              group.id != excludingGroupId &&
              group.statusAt(now) != BuyingGroupStatus.expired &&
              group.statusAt(now) != BuyingGroupStatus.cancelled,
        )
        .fold(0, (total, group) => total + group.committedQuantity);
  }
}
