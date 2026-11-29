import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  // Account information
  final String uid;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String role;
  final String? photoUrl;

  // Location
  final String? wilaya;
  final String? commune;

  // Seller store information
  final String? storeName;
  final String? storeLogoUrl;
  final String? storeDescription;
  final String? storeCategory;
  final String? storeWebsite;
  final String? storeAddress;

  // Account metadata
  final bool termsAccepted;
  final DateTime? termsAcceptedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.role,
    this.photoUrl,
    this.wilaya,
    this.commune,
    this.storeName,
    this.storeLogoUrl,
    this.storeDescription,
    this.storeCategory,
    this.storeWebsite,
    this.storeAddress,
    required this.termsAccepted,
    this.termsAcceptedAt,
    this.createdAt,
    this.updatedAt,
  });

  // Account type helpers
  bool get isCustomer => role.toLowerCase() == 'customer';

  bool get isSeller => role.toLowerCase() == 'seller';

  // Convert the user model into a Firestore document.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'role': role,
      'photoUrl': photoUrl,

      'wilaya': wilaya,
      'commune': commune,

      'storeName': storeName,
      'storeLogoUrl': storeLogoUrl,
      'storeDescription': storeDescription,
      'storeCategory': storeCategory,
      'storeWebsite': storeWebsite,
      'storeAddress': storeAddress,

      'termsAccepted': termsAccepted,

      'termsAcceptedAt': termsAcceptedAt == null
          ? null
          : Timestamp.fromDate(termsAcceptedAt!),

      'createdAt': createdAt == null ? null : Timestamp.fromDate(createdAt!),

      'updatedAt': updatedAt == null ? null : Timestamp.fromDate(updatedAt!),
    };
  }

  // Create a UserModel from a Firestore document.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      phoneNumber: map['phoneNumber'] as String? ?? '',
      role: map['role'] as String? ?? '',
      photoUrl: map['photoUrl'] as String?,

      wilaya: map['wilaya'] as String?,
      commune: map['commune'] as String?,

      storeName: map['storeName'] as String?,
      storeLogoUrl: map['storeLogoUrl'] as String?,
      storeDescription: map['storeDescription'] as String?,
      storeCategory: map['storeCategory'] as String?,
      storeWebsite: map['storeWebsite'] as String?,
      storeAddress: map['storeAddress'] as String?,

      termsAccepted: map['termsAccepted'] as bool? ?? false,

      termsAcceptedAt: _parseDate(map['termsAcceptedAt']),
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  // Safely convert Firestore timestamps.
  static DateTime? _parseDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return null;
  }
}
