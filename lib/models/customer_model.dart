import 'package:cloud_firestore/cloud_firestore.dart';

class CustomerModel {
  final String customerId;
  final String userId;
  final String fullName;
  final String email;
  final String phone;
  final String? photoURL;
  final String? defaultAddressId;
  final int loyaltyPoints;
  final int totalOrders;
  final String referralCode;
  final double totalSpent;
  final DateTime createdAt;
  final DateTime? lastOrderAt;

  CustomerModel({
    required this.customerId,
    required this.userId,
    required this.fullName,
    required this.email,
    required this.phone,
    this.photoURL,
    this.defaultAddressId,
    this.loyaltyPoints = 0,
    this.totalOrders = 0,
    required this.referralCode,
    this.totalSpent = 0.0,
    required this.createdAt,
    this.lastOrderAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'userId': userId,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'photoURL': photoURL,
      'defaultAddressId': defaultAddressId,
      'loyaltyPoints': loyaltyPoints,
      'totalOrders': totalOrders,
      'referralCode': referralCode,
      'totalSpent': totalSpent,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastOrderAt': lastOrderAt != null
          ? Timestamp.fromDate(lastOrderAt!)
          : null,
    };
  }

  // Create from Map
  factory CustomerModel.fromMap(Map<String, dynamic> map) {
    return CustomerModel(
      customerId: map['customerId'] ?? '',
      userId: map['userId'] ?? '',
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      photoURL: map['photoURL'],
      defaultAddressId: map['defaultAddressId'],
      loyaltyPoints: map['loyaltyPoints'] ?? 0,
      totalOrders: map['totalOrders'] ?? 0,
      referralCode: map['referralCode'] ?? '',
      totalSpent: (map['totalSpent'] ?? 0.0).toDouble(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastOrderAt: (map['lastOrderAt'] as Timestamp?)?.toDate(),
    );
  }

  // Create from DocumentSnapshot
  factory CustomerModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return CustomerModel.fromMap(data);
  }

  // Copy with
  CustomerModel copyWith({
    String? customerId,
    String? userId,
    String? fullName,
    String? email,
    String? phone,
    String? photoURL,
    String? defaultAddressId,
    int? loyaltyPoints,
    int? totalOrders,
    String? referralCode,
    double? totalSpent,
    DateTime? createdAt,
    DateTime? lastOrderAt,
  }) {
    return CustomerModel(
      customerId: customerId ?? this.customerId,
      userId: userId ?? this.userId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      photoURL: photoURL ?? this.photoURL,
      defaultAddressId: defaultAddressId ?? this.defaultAddressId,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      totalOrders: totalOrders ?? this.totalOrders,
      referralCode: referralCode ?? this.referralCode,
      totalSpent: totalSpent ?? this.totalSpent,
      createdAt: createdAt ?? this.createdAt,
      lastOrderAt: lastOrderAt ?? this.lastOrderAt,
    );
  }

  @override
  String toString() {
    return 'CustomerModel(customerId: $customerId, fullName: $fullName, email: $email)';
  }
}
