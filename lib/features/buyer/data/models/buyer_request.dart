
import 'package:cloud_firestore/cloud_firestore.dart';

class BuyerRequest {
  const BuyerRequest({
    required this.id,
    required this.buyerId,
    required this.buyerName,
    required this.productName,
    required this.description,
    required this.category,
    required this.condition,
    required this.participantGoal,
    required this.initialQuantity,
    required this.targetQuantity,
    required this.wilaya,
    required this.city,
    required this.deliveryAvailable,
    required this.deadline,
    required this.createdAt,
    this.status = 'active',
    this.moderationStatus = 'visible',
  });

  final String id;
  final String buyerId;
  final String buyerName;

  final String productName;
  final String description;
  final String category;
  final String condition;

  final int participantGoal;
  final int initialQuantity;
  final int targetQuantity;

  final String wilaya;
  final String city;

  final bool deliveryAvailable;

  final DateTime? deadline;
  final DateTime? createdAt;

  final String status;
  final String moderationStatus;

  factory BuyerRequest.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? {};

    return BuyerRequest(
      id: document.id,
      buyerId: _stringValue(data['buyerId']),
      buyerName: _stringValue(
        data['buyerName'],
        fallback: 'Buyer',
      ),
      productName: _stringValue(
        data['productName'],
        fallback: 'Untitled request',
      ),
      description: _stringValue(data['description']),
      category: _stringValue(data['category']),
      condition: _stringValue(data['condition']),
      participantGoal: _intValue(
        data['participantGoal'],
        fallback: 2,
      ),
      initialQuantity: _intValue(
        data['initialQuantity'],
        fallback: 1,
      ),
      targetQuantity: _intValue(
        data['targetQuantity'],
        fallback: 1,
      ),
      wilaya: _stringValue(data['wilaya']),
      city: _stringValue(data['city']),
      deliveryAvailable: data['deliveryAvailable'] == true,
      deadline: _dateValue(data['deadline']),
      createdAt: _dateValue(data['createdAt']),
      status: _stringValue(
        data['status'],
        fallback: 'active',
      ),
      moderationStatus: _stringValue(
        data['moderationStatus'],
        fallback: 'visible',
      ),
    );
  }
}

String _stringValue(
  dynamic value, {
  String fallback = '',
}) {
  if (value == null) return fallback;

  final result = value.toString().trim();

  return result.isEmpty ? fallback : result;
}

int _intValue(
  dynamic value, {
  int fallback = 0,
}) {
  if (value is num) return value.toInt();

  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

DateTime? _dateValue(dynamic value) {
  if (value is Timestamp) return value.toDate();

  if (value is DateTime) return value;

  if (value is String) return DateTime.tryParse(value);

  return null;
}
