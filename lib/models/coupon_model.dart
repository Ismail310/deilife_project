import 'package:cloud_firestore/cloud_firestore.dart';

class CouponModel {
  final String couponId;
  final String code;
  final String discountType; // 'percentage' or 'fixed'
  final double discountValue;
  final double minOrderAmount;
  final double? maxDiscount;
  final DateTime validFrom;
  final DateTime validUntil;
  final int? usageLimit;
  final int usedCount;
  final List<String>? applicableMarkets;
  final bool isActive;
  final String? description;

  CouponModel({
    required this.couponId,
    required this.code,
    required this.discountType,
    required this.discountValue,
    this.minOrderAmount = 0,
    this.maxDiscount,
    required this.validFrom,
    required this.validUntil,
    this.usageLimit,
    this.usedCount = 0,
    this.applicableMarkets,
    this.isActive = true,
    this.description,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'couponId': couponId,
      'code': code,
      'discountType': discountType,
      'discountValue': discountValue,
      'minOrderAmount': minOrderAmount,
      'maxDiscount': maxDiscount,
      'validFrom': Timestamp.fromDate(validFrom),
      'validUntil': Timestamp.fromDate(validUntil),
      'usageLimit': usageLimit,
      'usedCount': usedCount,
      'applicableMarkets': applicableMarkets,
      'isActive': isActive,
      'description': description,
    };
  }

  // Create from Map
  factory CouponModel.fromMap(Map<String, dynamic> map) {
    return CouponModel(
      couponId: map['couponId'] ?? '',
      code: map['code'] ?? '',
      discountType: map['discountType'] ?? 'percentage',
      discountValue: (map['discountValue'] ?? 0.0).toDouble(),
      minOrderAmount: (map['minOrderAmount'] ?? 0.0).toDouble(),
      maxDiscount: map['maxDiscount'] != null ? (map['maxDiscount'] as num)
          .toDouble() : null,
      validFrom: (map['validFrom'] as Timestamp?)?.toDate() ?? DateTime.now(),
      validUntil: (map['validUntil'] as Timestamp?)?.toDate() ?? DateTime.now(),
      usageLimit: map['usageLimit'],
      usedCount: map['usedCount'] ?? 0,
      applicableMarkets: map['applicableMarkets'] != null
          ? List<String>.from(map['applicableMarkets'])
          : null,
      isActive: map['isActive'] ?? true,
      description: map['description'],
    );
  }

  // Create from DocumentSnapshot
  factory CouponModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return CouponModel.fromMap(data);
  }

  // Copy with
  CouponModel copyWith({
    String? couponId,
    String? code,
    String? discountType,
    double? discountValue,
    double? minOrderAmount,
    double? maxDiscount,
    DateTime? validFrom,
    DateTime? validUntil,
    int? usageLimit,
    int? usedCount,
    List<String>? applicableMarkets,
    bool? isActive,
    String? description,
  }) {
    return CouponModel(
      couponId: couponId ?? this.couponId,
      code: code ?? this.code,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      minOrderAmount: minOrderAmount ?? this.minOrderAmount,
      maxDiscount: maxDiscount ?? this.maxDiscount,
      validFrom: validFrom ?? this.validFrom,
      validUntil: validUntil ?? this.validUntil,
      usageLimit: usageLimit ?? this.usageLimit,
      usedCount: usedCount ?? this.usedCount,
      applicableMarkets: applicableMarkets ?? this.applicableMarkets,
      isActive: isActive ?? this.isActive,
      description: description ?? this.description,
    );
  }

  // Calculate discount for order
  double calculateDiscount(double orderAmount) {
    if (orderAmount < minOrderAmount) return 0;

    if (discountType == 'percentage') {
      double discount = orderAmount * (discountValue / 100);
      if (maxDiscount != null && discount > maxDiscount!) {
        return maxDiscount!;
      }
      return discount;
    } else {
      // fixed discount
      return discountValue;
    }
  }

  // Check if coupon is valid
  bool isValid({required double orderAmount, String? marketId}) {
    // Check if active
    if (!isActive) return false;

    // Check date validity
    final now = DateTime.now();
    if (now.isBefore(validFrom) || now.isAfter(validUntil)) return false;

    // Check usage limit
    if (usageLimit != null && usedCount >= usageLimit!) return false;

    // Check minimum order amount
    if (orderAmount < minOrderAmount) return false;

    // Check applicable markets
    if (applicableMarkets != null &&
        applicableMarkets!.isNotEmpty &&
        marketId != null &&
        !applicableMarkets!.contains(marketId)) {
      return false;
    }

    return true;
  }

  // Get display text
  String get displayText {
    if (discountType == 'percentage') {
      return 'خصم ${discountValue.toInt()}%';
    } else {
      return 'خصم ${discountValue.toStringAsFixed(0)} ر.س';
    }
  }

  @override
  String toString() {
    return 'CouponModel(code: $code, discountType: $discountType, discountValue: $discountValue)';
  }
}
