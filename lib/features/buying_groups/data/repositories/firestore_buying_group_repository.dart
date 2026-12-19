import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:codeal/features/buying_groups/data/models/buying_group.dart';
import 'package:codeal/features/notifications/data/models/app_notification.dart';
import 'package:codeal/features/notifications/data/repositories/notification_repository.dart';
import 'package:codeal/features/promotions/data/models/seller_promotion.dart';
import 'package:codeal/features/buying_groups/data/repositories/buying_group_repository.dart';
import 'package:codeal/features/promotions/data/repositories/seller_promotion_repository.dart';

class FirestoreBuyingGroupRepository extends BuyingGroupRepository {
  FirestoreBuyingGroupRepository({
    required GroupActor actor,
    required SellerPromotionRepository promotions,
    FirebaseFirestore? firestore,
    NotificationRepository? notifications,
  }) : _actor = actor,
       _promotions = promotions,
       _db = firestore ?? FirebaseFirestore.instance,
       _notifications =
           notifications ?? NotificationRepository(firestore: firestore) {
    _groupsSubscription = _groupsRef.snapshots().listen(
      _handleGroupSnapshot,
      onError: (Object error, StackTrace stackTrace) {
        _loadError = error.toString();
        _isLoading = false;
        notifyListeners();
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'buying groups',
            context: ErrorDescription('while listening to Firestore groups'),
          ),
        );
      },
    );
    _expiryTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!_isDisposed) _expireOverdueGroups(_groups);
    });
  }

  final FirebaseFirestore _db;
  final NotificationRepository _notifications;
  final GroupActor _actor;
  final SellerPromotionRepository _promotions;
  final List<BuyingGroup> _groups = [];
  late final StreamSubscription<QuerySnapshot<Map<String, dynamic>>>
  _groupsSubscription;
  late final Timer _expiryTimer;
  final Set<String> _expiringGroupIds = {};
  String? _loadError;
  bool _isDisposed = false;
  bool _isLoading = true;

  CollectionReference<Map<String, dynamic>> get _groupsRef =>
      _db.collection('groups');

  @override
  GroupActor get currentActor => _actor;

  @override
  DateTime get currentTime => DateTime.now();

  @override
  List<BuyingGroup> get groups => List.unmodifiable(_groups);

  @override
  String? get loadError => _loadError;

  @override
  bool get isLoading => _isLoading;

  @override
  BuyingGroup? findById(String groupId) {
    for (final group in _groups) {
      if (group.id == groupId) return group;
    }
    return null;
  }

  @override
  int maxJoinQuantity(String groupId) {
    final group = findById(groupId);
    if (group == null ||
        group.statusAt(currentTime) != BuyingGroupStatus.open ||
        group.currentPhase(currentTime) != GroupLifecyclePhase.forming) {
      return 0;
    }
    if (group.participantFor(_actor.id) == null && group.isCapacityFull) {
      return 0;
    }
    final promotion = _promotions.findById(group.promotionId);
    if (promotion == null) return 0;
    final remainingTarget = group.targetQuantity - group.committedQuantity;
    return remainingTarget < promotion.availableStock
        ? remainingTarget
        : promotion.availableStock;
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
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw const GroupActionException('Enter a name for this group.');
    }
    final cleanLocation = location?.trim();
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

    final groupRef = _groupsRef.doc();
    final promotionRef = _db.collection('promotions').doc(promotionId);
    final userRef = _db.collection('users').doc(_actor.id);

    final result = await _runAction(
      () => _db.runTransaction((transaction) async {
        final promotionSnapshot = await transaction.get(promotionRef);
        final userSnapshot = await transaction.get(userRef);
        if (!promotionSnapshot.exists || promotionSnapshot.data() == null) {
          throw const GroupActionException('This promotion is unavailable.');
        }
        final userData = userSnapshot.data();
        final creatorName = userData?['fullName']?.toString().trim() ?? '';
        if (!userSnapshot.exists || creatorName.isEmpty) {
          throw const GroupActionException(
            'Complete your profile name before creating a group.',
          );
        }

        final promotionData = promotionSnapshot.data()!;
        final promotion = SellerPromotion.fromFirestore(
          promotionId,
          promotionData,
        );
        if (!promotion.isLive) {
          throw const GroupActionException('This promotion is not active.');
        }
        if (!promotion.allowBuyerCreatedGroups &&
            promotion.sellerId != _actor.id) {
          throw const GroupActionException(
            'The seller does not allow buyer-created groups for this promotion.',
          );
        }
        if (!promotion.quantityThresholds.contains(targetQuantity)) {
          throw const GroupActionException(
            'Choose a quantity threshold offered by this promotion.',
          );
        }
        final reservedUnits = _readInt(
          promotionData['reservedUnits'],
          fallback: 0,
        );
        final availableStock = _availablePromotionStock(promotionData);
        if (targetQuantity > availableStock ||
            initialQuantity > availableStock) {
          throw const GroupActionException(
            'The promotion does not have enough uncommitted stock.',
          );
        }
        final promotionDeadline = promotion.deadline;
        final groupDeadline =
            promotionDeadline != null &&
                (deadline == null || promotionDeadline.isBefore(deadline))
            ? promotionDeadline
            : deadline;
        final targetTier = promotion.getUnlockedTier(targetQuantity);
        final group = BuyingGroup(
          id: groupRef.id,
          promotionId: promotionId,
          name: cleanName,
          creatorId: _actor.id,
          creatorName: creatorName,
          targetQuantity: targetQuantity,
          targetParticipants: targetParticipants,
          deadline: groupDeadline,
          location: cleanLocation != null && cleanLocation.isNotEmpty
              ? cleanLocation
              : promotion.location,
          deliveryAvailable: deliveryAvailable ?? promotion.deliveryAvailable,
          unitPrice: targetTier?.unitPrice ?? promotion.lowestPrice,
          originalPrice: promotion.basePrice,
          participants: [
            GroupParticipant(
              userId: _actor.id,
              userName: creatorName,
              quantity: initialQuantity,
              joinedAt: currentTime,
              isCreator: true,
            ),
          ],
        );
        final groupData = <String, dynamic>{
          ...group.toMap(),
          'tiers': promotionData['tiers'],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        };

        transaction.set(groupRef, groupData);
        transaction.update(promotionRef, {
          'reservedUnits': reservedUnits + initialQuantity,
          'lastGroupId': groupRef.id,
        });

        return group;
      }),
    );
    _notifyAfterSuccess(result.id, const [
      NotificationType.groupCreated,
      NotificationType.targetReached,
    ]);
    return result;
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
    final cleanWilaya = deliveryWilaya?.trim();
    final cleanCity = deliveryCity?.trim();
    if ((cleanWilaya == null) != (cleanCity == null) ||
        (cleanWilaya != null && cleanWilaya.isEmpty) ||
        (cleanCity != null && cleanCity.isEmpty)) {
      throw const GroupActionException(
        'Choose both a wilaya and city for your delivery location.',
      );
    }
    final groupRef = _groupsRef.doc(groupId);
    final deliveryRef = groupRef.collection('delivery').doc(_actor.id);
    var joinedAsNewMember = false;

    final result = await _runAction(
      () => _db.runTransaction((transaction) async {
        final groupSnapshot = await transaction.get(groupRef);
        if (!groupSnapshot.exists || groupSnapshot.data() == null) {
          throw const GroupActionException('Buying group not found.');
        }
        final groupData = groupSnapshot.data()!;
        final group = BuyingGroup.fromMap(groupId, groupData);
        if (group.statusAt(currentTime) != BuyingGroupStatus.open ||
            group.currentPhase(currentTime) != GroupLifecyclePhase.forming) {
          throw const GroupActionException(
            'This group is no longer accepting new commitments.',
          );
        }

        final promotionRef = _db
            .collection('promotions')
            .doc(group.promotionId);
        final promotionSnapshot = await transaction.get(promotionRef);
        if (!promotionSnapshot.exists || promotionSnapshot.data() == null) {
          throw const GroupActionException('This promotion is unavailable.');
        }
        final promotionData = promotionSnapshot.data()!;
        final promotion = SellerPromotion.fromFirestore(
          group.promotionId,
          promotionData,
        );
        if (!promotion.isLive) {
          throw const GroupActionException(
            'This promotion is no longer active.',
          );
        }
        final userSnapshot = await transaction.get(
          _db.collection('users').doc(_actor.id),
        );
        final profileName = userSnapshot.data()?['fullName'];
        if (!userSnapshot.exists ||
            profileName is! String ||
            profileName.trim().isEmpty) {
          throw const GroupActionException(
            'Complete your profile name before joining a group.',
          );
        }
        final members = _readMembers(groupData['members']);
        final existing = members[_actor.id];
        final existingQuantity = _readInt(existing?['qty'], fallback: 0);
        final isNewMember = existingQuantity == 0;
        joinedAsNewMember = isNewMember;
        if (isNewMember &&
            group.activeParticipantCount >= group.targetParticipants) {
          throw const GroupActionException('This group is full.');
        }
        if (group.committedQuantity + quantity > group.targetQuantity) {
          throw const GroupActionException(
            'That quantity is more than the remaining group target.',
          );
        }
        final availableStock = _availablePromotionStock(promotionData);
        if (quantity > availableStock) {
          throw const GroupActionException(
            'That quantity exceeds the promotion stock still available.',
          );
        }

        members[_actor.id] = {
          'userName': profileName,
          'qty': existingQuantity + quantity,
          'joinedAt': existingQuantity > 0 && existing != null
              ? existing['joinedAt']
              : Timestamp.fromDate(currentTime),
        };
        final memberIds = members.keys.toList(growable: false);
        final totalUnits = group.committedQuantity + quantity;
        final status = totalUnits >= group.targetQuantity
            ? 'targetReached'
            : 'forming';

        transaction.update(groupRef, {
          'members': members,
          'memberIds': memberIds,
          'targetUnits': group.targetQuantity,
          'participantGoal': group.targetParticipants,
          'totalUnits': totalUnits,
          'status': status,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        transaction.update(promotionRef, {
          'reservedUnits': _readInt(promotionData['reservedUnits']) + quantity,
          'lastGroupId': groupId,
        });
        if (cleanWilaya != null && cleanCity != null) {
          transaction.set(deliveryRef, {
            'wilaya': cleanWilaya,
            'city': cleanCity,
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        }

        return BuyingGroup.fromMap(groupId, {
          ...groupData,
          'members': members,
          'memberIds': memberIds,
          'totalUnits': totalUnits,
          'status': status,
        });
      }),
    );
    _notifyAfterSuccess(groupId, [
      if (joinedAsNewMember) NotificationType.memberJoined,
      NotificationType.targetReached,
    ]);
    return result;
  }

  @override
  Future<BuyingGroup> leaveGroup({
    required String groupId,
    required int quantity,
  }) async {
    if (quantity < 1) {
      throw const GroupActionException('Choose at least one unit to leave.');
    }
    final groupRef = _groupsRef.doc(groupId);

    return _runAction(
      () => _db.runTransaction((transaction) async {
        final groupSnapshot = await transaction.get(groupRef);
        if (!groupSnapshot.exists || groupSnapshot.data() == null) {
          throw const GroupActionException('Buying group not found.');
        }
        final groupData = groupSnapshot.data()!;
        final group = BuyingGroup.fromMap(groupId, groupData);
        final phase = group.currentPhase(currentTime);
        if (group.statusAt(currentTime) == BuyingGroupStatus.expired ||
            group.statusAt(currentTime) == BuyingGroupStatus.cancelled ||
            !const {
              GroupLifecyclePhase.forming,
              GroupLifecyclePhase.targetReached,
              GroupLifecyclePhase.awaitingSeller,
            }.contains(phase)) {
          throw const GroupActionException(
            'You can no longer leave this group after it has closed or the order process has started.',
          );
        }
        final members = _readMembers(groupData['members']);
        final member = members[_actor.id];
        final memberQuantity = _readInt(member?['qty'], fallback: 0);
        if (memberQuantity == 0) {
          throw const GroupActionException(
            'You do not have an active membership in this group.',
          );
        }
        if (quantity > memberQuantity) {
          throw GroupActionException(
            'You can leave up to $memberQuantity committed units.',
          );
        }

        final promotionRef = _db
            .collection('promotions')
            .doc(group.promotionId);
        final promotionSnapshot = await transaction.get(promotionRef);
        if (!promotionSnapshot.exists || promotionSnapshot.data() == null) {
          throw const GroupActionException('This promotion is unavailable.');
        }
        final promotionData = promotionSnapshot.data()!;
        final remaining = memberQuantity - quantity;
        final otherActiveMembers = members.entries
            .where(
              (entry) =>
                  entry.key != _actor.id &&
                  _readInt(entry.value['qty'], fallback: 0) > 0,
            )
            .toList(growable: false);
        if (remaining == 0 && otherActiveMembers.isEmpty) {
          throw const GroupActionException(
            'You are the last member. Cancel the group instead of leaving it.',
          );
        }
        final reservedUnits = _readInt(
          promotionData['reservedUnits'],
          fallback: 0,
        );
        if (reservedUnits < quantity) {
          throw const GroupActionException(
            'Promotion stock reservations are inconsistent. The group was not changed.',
          );
        }
        if (remaining == 0) {
          members.remove(_actor.id);
        } else {
          members[_actor.id] = {...member!, 'qty': remaining};
        }

        var creatorId = group.creatorId;
        var creatorName = group.creatorName;
        if (creatorId == _actor.id && remaining == 0 && members.isNotEmpty) {
          creatorId = otherActiveMembers.first.key;
          creatorName =
              members[creatorId]?['userName']?.toString() ?? 'Group member';
        }

        final totalUnits = group.committedQuantity - quantity;
        final status = totalUnits >= group.targetQuantity
            ? 'targetReached'
            : 'forming';
        final updates = <String, dynamic>{
          'members': members,
          'memberIds': members.keys.toList(growable: false),
          'targetUnits': group.targetQuantity,
          'participantGoal': group.targetParticipants,
          'totalUnits': totalUnits,
          'creatorId': creatorId,
          'creatorName': creatorName,
          'status': status,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        if (status == 'forming' && phase != GroupLifecyclePhase.forming) {
          updates['lifecyclePhase'] = GroupLifecyclePhase.forming.name;
        }
        transaction.update(groupRef, updates);
        transaction.update(promotionRef, {
          'reservedUnits': reservedUnits - quantity,
          'lastGroupId': groupId,
        });
        if (remaining == 0) {
          transaction.delete(groupRef.collection('delivery').doc(_actor.id));
        }

        return BuyingGroup.fromMap(groupId, {
          ...groupData,
          'members': members,
          'memberIds': members.keys.toList(growable: false),
          'targetUnits': group.targetQuantity,
          'participantGoal': group.targetParticipants,
          'totalUnits': totalUnits,
          'creatorId': creatorId,
          'creatorName': creatorName,
          'status': status,
          if (updates.containsKey('lifecyclePhase'))
            'lifecyclePhase': updates['lifecyclePhase'],
        });
      }),
    );
  }

  @override
  Future<BuyingGroup> cancelGroup({required String groupId}) {
    return _cancelGroup(groupId: groupId);
  }

  @override
  Future<BuyingGroup> approveGroup({required String groupId}) async {
    final groupRef = _groupsRef.doc(groupId);
    final result = await _runAction(
      () => _db.runTransaction((transaction) async {
        final groupSnapshot = await transaction.get(groupRef);
        if (!groupSnapshot.exists || groupSnapshot.data() == null) {
          throw const GroupActionException('Buying group not found.');
        }
        final groupData = groupSnapshot.data()!;
        final group = BuyingGroup.fromMap(groupId, groupData);
        final promotionRef = _db
            .collection('promotions')
            .doc(group.promotionId);
        final promotionSnapshot = await transaction.get(promotionRef);
        if (!promotionSnapshot.exists || promotionSnapshot.data() == null) {
          throw const GroupActionException('This promotion is unavailable.');
        }
        final promotionData = promotionSnapshot.data()!;
        _requireSeller(promotionData);
        if (group.statusAt(currentTime) != BuyingGroupStatus.targetReached) {
          throw const GroupActionException(
            'Only a group that reached its target can be approved.',
          );
        }
        final updated = {
          ...groupData,
          'lifecyclePhase': GroupLifecyclePhase.sellerConfirmed.name,
          'updatedAt': FieldValue.serverTimestamp(),
        };
        transaction.update(groupRef, {
          'lifecyclePhase': GroupLifecyclePhase.sellerConfirmed.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        transaction.update(promotionRef, {'lastGroupId': groupId});
        return BuyingGroup.fromMap(groupId, {
          ...updated,
          'updatedAt': Timestamp.fromDate(currentTime),
        });
      }),
    );
    _notifyAfterSuccess(groupId, const [NotificationType.sellerConfirmed]);
    return result;
  }

  @override
  Future<BuyingGroup> rejectGroup({
    required String groupId,
    String reason = 'supplier shortage',
  }) {
    return _cancelGroup(
      groupId: groupId,
      source: GroupCancellationSource.seller,
      phase: GroupLifecyclePhase.sellerRejected,
    );
  }

  @override
  Future<BuyingGroup> advanceOrderPhase({
    required String groupId,
    required GroupLifecyclePhase nextPhase,
  }) async {
    if (!_isAllowedOrderPhase(nextPhase)) {
      throw const GroupActionException('This is not a valid order phase.');
    }
    final groupRef = _groupsRef.doc(groupId);
    final result = await _runAction(
      () => _db.runTransaction((transaction) async {
        final groupSnapshot = await transaction.get(groupRef);
        if (!groupSnapshot.exists || groupSnapshot.data() == null) {
          throw const GroupActionException('Buying group not found.');
        }
        final groupData = groupSnapshot.data()!;
        final group = BuyingGroup.fromMap(groupId, groupData);
        final promotionRef = _db
            .collection('promotions')
            .doc(group.promotionId);
        final promotionSnapshot = await transaction.get(promotionRef);
        if (!promotionSnapshot.exists || promotionSnapshot.data() == null) {
          throw const GroupActionException('This promotion is unavailable.');
        }
        _requireSeller(promotionSnapshot.data()!);
        if (!_isValidTransition(group.currentPhase(currentTime), nextPhase)) {
          throw const GroupActionException(
            'This group cannot move to the requested order phase.',
          );
        }
        transaction.update(groupRef, {
          'lifecyclePhase': nextPhase.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        transaction.update(promotionRef, {'lastGroupId': groupId});
        return group.copyWith(lifecyclePhase: nextPhase);
      }),
    );
    _notifyAfterSuccess(groupId, [NotificationType.fromName(nextPhase.name)]);
    return result;
  }

  @override
  Future<void> sendChatMessage({
    required String groupId,
    required String text,
  }) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;
    final index = _groups.indexWhere((g) => g.id == groupId);
    if (index != -1) {
      final updatedMessages =
          List<GroupChatMessage>.from(_groups[index].messages)..add(
            GroupChatMessage(
              id: 'local_${DateTime.now().millisecondsSinceEpoch}',
              senderId: _actor.id,
              senderName: _actor.name,
              text: cleanText,
              timestamp: DateTime.now(),
              isSystem: false,
            ),
          );
      _groups[index] = _groups[index].copyWith(messages: updatedMessages);
      notifyListeners();
    }
  }

  Future<BuyingGroup> _cancelGroup({
    required String groupId,
    GroupCancellationSource? source,
    GroupLifecyclePhase phase = GroupLifecyclePhase.cancelled,
  }) async {
    final groupRef = _groupsRef.doc(groupId);
    final result = await _runAction(
      () => _db.runTransaction((transaction) async {
        final groupSnapshot = await transaction.get(groupRef);
        if (!groupSnapshot.exists || groupSnapshot.data() == null) {
          throw const GroupActionException('Buying group not found.');
        }
        final groupData = groupSnapshot.data()!;
        final group = BuyingGroup.fromMap(groupId, groupData);
        final promotionRef = _db
            .collection('promotions')
            .doc(group.promotionId);
        final promotionSnapshot = await transaction.get(promotionRef);
        if (!promotionSnapshot.exists || promotionSnapshot.data() == null) {
          throw const GroupActionException('This promotion is unavailable.');
        }
        final promotionData = promotionSnapshot.data()!;
        final reservedUnits = _readInt(
          promotionData['reservedUnits'],
          fallback: 0,
        );
        if (reservedUnits < group.committedQuantity) {
          throw const GroupActionException(
            'Promotion stock reservations are inconsistent. The group was not cancelled.',
          );
        }
        final isCreator = group.creatorId == _actor.id;
        final isSeller = promotionData['sellerId'] == _actor.id;
        final cancellationSource =
            source ??
            (isCreator
                ? GroupCancellationSource.creator
                : isSeller
                ? GroupCancellationSource.seller
                : null);
        if (cancellationSource == null ||
            (cancellationSource == GroupCancellationSource.creator &&
                !isCreator) ||
            (cancellationSource == GroupCancellationSource.seller &&
                !isSeller)) {
          throw const GroupActionException(
            'Only the group creator or promotion seller can cancel this group.',
          );
        }
        if (!group.canBeCancelledAt(currentTime)) {
          throw const GroupActionException(
            'This group can no longer be cancelled.',
          );
        }
        if (phase == GroupLifecyclePhase.sellerRejected &&
            group.statusAt(currentTime) != BuyingGroupStatus.targetReached) {
          throw const GroupActionException(
            'Only a group that reached its target can be rejected.',
          );
        }

        final sourceValue = cancellationSource.name;
        transaction.update(groupRef, {
          'status': 'cancelled',
          'cancelledBy': sourceValue,
          'lifecyclePhase': phase.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        transaction.update(promotionRef, {
          'reservedUnits': reservedUnits - group.committedQuantity,
          'lastGroupId': groupId,
        });
        return group.copyWith(
          cancelledBy: cancellationSource,
          lifecyclePhase: phase,
        );
      }),
    );
    _notifyAfterSuccess(groupId, [
      phase == GroupLifecyclePhase.sellerRejected
          ? NotificationType.sellerRejected
          : NotificationType.groupCancelled,
    ]);
    return result;
  }

  void _handleGroupSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) {
    if (_isDisposed) return;
    try {
      final cachedMessages = {
        for (final group in _groups) group.id: group.messages,
      };
      final updatedGroups = <BuyingGroup>[];
      final invalidDocs = <String>[];
      for (final document in snapshot.docs) {
        try {
          final group = BuyingGroup.fromMap(document.id, document.data());
          updatedGroups.add(
            group.copyWith(
              messages: cachedMessages[document.id] ?? group.messages,
            ),
          );
        } catch (error, stackTrace) {
          invalidDocs.add('${document.id}: $error');
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stackTrace,
              library: 'buying groups',
              context: ErrorDescription(
                'while decoding Firestore group ${document.id}',
              ),
            ),
          );
        }
      }
      _groups
        ..clear()
        ..addAll(updatedGroups);
      _loadError = updatedGroups.isEmpty && invalidDocs.isNotEmpty
          ? 'Some groups could not be read: ${invalidDocs.join('; ')}'
          : null;
      _isLoading = false;
      notifyListeners();
      _expireOverdueGroups(updatedGroups);
    } catch (error, stackTrace) {
      _loadError = error.toString();
      _isLoading = false;
      notifyListeners();
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'buying groups',
          context: ErrorDescription('while decoding Firestore groups'),
        ),
      );
    }
  }

  void _expireOverdueGroups(Iterable<BuyingGroup> groups) {
    for (final group in groups) {
      if (group.deadline != null &&
          !currentTime.isBefore(group.deadline!) &&
          !group.isCancelled &&
          group.committedQuantity < group.targetQuantity &&
          _expiringGroupIds.add(group.id)) {
        unawaited(
          _expireGroup(group.id).then<void>(
            (_) {
              _expiringGroupIds.remove(group.id);
            },
            onError: (Object error, StackTrace stackTrace) {
              _expiringGroupIds.remove(group.id);
              FlutterError.reportError(
                FlutterErrorDetails(
                  exception: error,
                  stack: stackTrace,
                  library: 'buying groups',
                  context: ErrorDescription(
                    'while releasing stock for an expired group',
                  ),
                ),
              );
            },
          ),
        );
      }
    }
  }

  Future<void> _expireGroup(String groupId) async {
    final groupRef = _groupsRef.doc(groupId);
    final expired = await _db.runTransaction<bool>((transaction) async {
      final groupSnapshot = await transaction.get(groupRef);
      if (!groupSnapshot.exists || groupSnapshot.data() == null) return false;
      final groupData = groupSnapshot.data()!;
      final group = BuyingGroup.fromMap(groupId, groupData);
      if (group.deadline == null ||
          currentTime.isBefore(group.deadline!) ||
          group.committedQuantity >= group.targetQuantity ||
          groupData['status'] == 'expired' ||
          groupData['status'] == 'cancelled') {
        return false;
      }
      final promotionRef = _db.collection('promotions').doc(group.promotionId);
      final promotionSnapshot = await transaction.get(promotionRef);
      if (!promotionSnapshot.exists || promotionSnapshot.data() == null) {
        throw const GroupActionException('This promotion is unavailable.');
      }
      final promotionData = promotionSnapshot.data()!;
      final reservedUnits = _readInt(
        promotionData['reservedUnits'],
        fallback: 0,
      );
      if (reservedUnits < group.committedQuantity) {
        throw const GroupActionException(
          'Promotion stock reservations are inconsistent. The group was not expired.',
        );
      }
      transaction.update(groupRef, {'status': 'expired'});
      transaction.update(promotionRef, {
        'reservedUnits': reservedUnits - group.committedQuantity,
        'lastGroupId': groupId,
      });
      return true;
    });
    if (expired) {
      _notifyAfterSuccess(groupId, const [NotificationType.groupExpired]);
    }
  }

  /// Writes notifications for [types]. Called only after the Firestore
  /// transaction above it has completed successfully. It is not awaited and
  /// never throws, so a notification problem can never block, delay or undo
  /// the group action itself.
  void _notifyAfterSuccess(String groupId, List<NotificationType> types) {
    if (types.isEmpty) return;
    unawaited(
      _notifications.notifyGroupEvents(
        groupId: groupId,
        actorId: _actor.id,
        types: types,
      ),
    );
  }

  void _requireSeller(Map<String, dynamic> promotionData) {
    if (promotionData['sellerId'] != _actor.id) {
      throw const GroupActionException(
        'Only the promotion seller can manage this group order.',
      );
    }
  }

  static bool _isAllowedOrderPhase(GroupLifecyclePhase phase) =>
      phase == GroupLifecyclePhase.orderConfirmed ||
      phase == GroupLifecyclePhase.preparing ||
      phase == GroupLifecyclePhase.delivered ||
      phase == GroupLifecyclePhase.completed;

  static bool _isValidTransition(
    GroupLifecyclePhase current,
    GroupLifecyclePhase next,
  ) {
    return switch ((current, next)) {
      (
        GroupLifecyclePhase.sellerConfirmed,
        GroupLifecyclePhase.orderConfirmed,
      ) ||
      (GroupLifecyclePhase.orderConfirmed, GroupLifecyclePhase.preparing) ||
      (GroupLifecyclePhase.preparing, GroupLifecyclePhase.delivered) ||
      (GroupLifecyclePhase.delivered, GroupLifecyclePhase.completed) => true,
      _ => false,
    };
  }

  static Map<String, Map<String, dynamic>> _readMembers(dynamic value) {
    if (value is! Map) {
      throw const GroupActionException('Group member data is invalid.');
    }
    final members = <String, Map<String, dynamic>>{};
    for (final entry in value.entries) {
      if (entry.value is! Map) {
        throw const GroupActionException('Group member data is invalid.');
      }
      final member = Map<String, dynamic>.from(entry.value as Map);
      if (_readInt(member['qty'], fallback: 0) < 0) {
        throw const GroupActionException('Group member quantity is invalid.');
      }
      members[entry.key.toString()] = member;
    }
    return members;
  }

  static int _readInt(dynamic value, {int? fallback}) {
    if (value == null && fallback != null) return fallback;
    if (value is int) return value;
    if (value is num && value.isFinite && value == value.toInt()) {
      return value.toInt();
    }
    throw const GroupActionException(
      'Live group or promotion data is invalid. Refresh and try again.',
    );
  }

  static int _availablePromotionStock(Map<String, dynamic> promotionData) {
    final stock = _readInt(promotionData['stock']);
    final reserved = _readInt(promotionData['reservedUnits'], fallback: 0);
    if (stock < 1 || reserved < 0 || reserved > stock) {
      throw const GroupActionException(
        'Promotion stock data is inconsistent. The group was not changed.',
      );
    }
    return stock - reserved;
  }

  Future<T> _runAction<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on GroupActionException {
      rethrow;
    } on FirebaseException catch (error) {
      final message = switch (error.code) {
        'permission-denied' =>
          'Firestore denied this action. Check the deployed security rules.',
        'unavailable' =>
          'Firestore is unavailable. Check your connection and try again.',
        _ => 'Could not complete the group action (${error.code}).',
      };
      throw GroupActionException(message);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _expiryTimer.cancel();
    unawaited(_groupsSubscription.cancel());
    super.dispose();
  }
}
