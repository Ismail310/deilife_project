import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/coupon_model.dart';

/// Service for handling coupon operations
class CouponService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  // ==================== COUPON OPERATIONS ====================

  /// Get all active coupons
  Future<List<CouponModel>> getActiveCoupons() async {
    try {
      final now = Timestamp.now();
      
      final snapshot = await _firestore
          .collection('coupons')
          .where('isActive', isEqualTo: true)
          .where('validUntil', isGreaterThan: now)
          .orderBy('validUntil')
          .get();

      return snapshot.docs
          .map((doc) => CouponModel.fromSnapshot(doc))
          .where((coupon) => coupon.validFrom.isBefore(DateTime.now()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get active coupons: $e');
    }
  }

  /// Get coupon by code
  Future<CouponModel?> getCouponByCode(String code) async {
    try {
      final snapshot = await _firestore
          .collection('coupons')
          .where('code', isEqualTo: code.toUpperCase())
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      return CouponModel.fromSnapshot(snapshot.docs.first);
    } catch (e) {
      return null;
    }
  }

  /// Validate coupon for order
  Future<Map<String, dynamic>> validateCoupon({
    required String code,
    required double orderAmount,
    String? marketId,
    String? customerId,
  }) async {
    try {
      final coupon = await getCouponByCode(code);

      if (coupon == null) {
        return {
          'valid': false,
          'message': 'Invalid coupon code',
        };
      }

      // Check if valid
      if (!coupon.isValid(orderAmount: orderAmount, marketId: marketId)) {
        // Determine specific reason
        if (!coupon.isActive) {
          return {'valid': false, 'message': 'This coupon is no longer active'};
        }

        final now = DateTime.now();
        if (now.isBefore(coupon.validFrom)) {
          return {'valid': false, 'message': 'This coupon is not yet valid'};
        }

        if (now.isAfter(coupon.validUntil)) {
          return {'valid': false, 'message': 'This coupon has expired'};
        }

        if (coupon.usageLimit != null && coupon.usedCount >= coupon.usageLimit!) {
          return {'valid': false, 'message': 'This coupon has reached its usage limit'};
        }

        if (orderAmount < coupon.minOrderAmount) {
          return {
            'valid': false,
            'message': 'Minimum order amount is \$${coupon.minOrderAmount.toStringAsFixed(2)}'
          };
        }

        if (coupon.applicableMarkets != null &&
            coupon.applicableMarkets!.isNotEmpty &&
            marketId != null &&
            !coupon.applicableMarkets!.contains(marketId)) {
          return {
            'valid': false,
            'message': 'This coupon is not applicable to this market'
          };
        }

        return {'valid': false, 'message': 'Invalid coupon'};
      }

      // Check if customer has already used this coupon (if single-use)
      if (customerId != null && coupon.usageLimit == 1) {
        final hasUsed = await hasCustomerUsedCoupon(customerId, coupon.couponId);
        if (hasUsed) {
          return {
            'valid': false,
            'message': 'You have already used this coupon'
          };
        }
      }

      // Calculate discount
      final discount = coupon.calculateDiscount(orderAmount);

      return {
        'valid': true,
        'coupon': coupon,
        'discount': discount,
        'message': 'Coupon applied successfully!',
      };
    } catch (e) {
      return {
        'valid': false,
        'message': 'Error validating coupon: $e',
      };
    }
  }

  /// Apply coupon to order (increment usage count)
  Future<void> applyCoupon({
    required String couponId,
    required String customerId,
    required String orderId,
    required double discountAmount,
  }) async {
    try {
      // Increment usage count
      await _firestore.collection('coupons').doc(couponId).update({
        'usedCount': FieldValue.increment(1),
      });

      // Record coupon usage
      await _firestore.collection('coupon_usage').add({
        'couponId': couponId,
        'customerId': customerId,
        'orderId': orderId,
        'discountAmount': discountAmount,
        'usedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to apply coupon: $e');
    }
  }

  /// Check if customer has used a coupon
  Future<bool> hasCustomerUsedCoupon(String customerId, String couponId) async {
    try {
      final snapshot = await _firestore
          .collection('coupon_usage')
          .where('customerId', isEqualTo: customerId)
          .where('couponId', isEqualTo: couponId)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Get customer's coupon usage history
  Future<List<Map<String, dynamic>>> getCustomerCouponHistory(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('coupon_usage')
          .where('customerId', isEqualTo: customerId)
          .orderBy('usedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get coupons applicable to a specific market
  Future<List<CouponModel>> getMarketCoupons(String marketId) async {
    try {
      final allCoupons = await getActiveCoupons();
      
      return allCoupons.where((coupon) {
        // Include coupons with no market restriction or those that include this market
        return coupon.applicableMarkets == null ||
            coupon.applicableMarkets!.isEmpty ||
            coupon.applicableMarkets!.contains(marketId);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get best coupon for order
  Future<CouponModel?> getBestCoupon({
    required double orderAmount,
    String? marketId,
    String? customerId,
  }) async {
    try {
      final coupons = marketId != null
          ? await getMarketCoupons(marketId)
          : await getActiveCoupons();

      CouponModel? bestCoupon;
      double maxDiscount = 0;

      for (var coupon in coupons) {
        if (coupon.isValid(orderAmount: orderAmount, marketId: marketId)) {
          // Check if customer hasn't used it (for single-use coupons)
          if (customerId != null && coupon.usageLimit == 1) {
            final hasUsed = await hasCustomerUsedCoupon(customerId, coupon.couponId);
            if (hasUsed) continue;
          }

          final discount = coupon.calculateDiscount(orderAmount);
          if (discount > maxDiscount) {
            maxDiscount = discount;
            bestCoupon = coupon;
          }
        }
      }

      return bestCoupon;
    } catch (e) {
      return null;
    }
  }

  /// Create a new coupon (admin function)
  Future<void> createCoupon(CouponModel coupon) async {
    try {
      await _firestore.collection('coupons').doc(coupon.couponId).set(coupon.toMap());
    } catch (e) {
      throw Exception('Failed to create coupon: $e');
    }
  }

  /// Update coupon
  Future<void> updateCoupon(String couponId, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('coupons').doc(couponId).update(updates);
    } catch (e) {
      throw Exception('Failed to update coupon: $e');
    }
  }

  /// Delete coupon
  Future<void> deleteCoupon(String couponId) async {
    try {
      await _firestore.collection('coupons').doc(couponId).delete();
    } catch (e) {
      throw Exception('Failed to delete coupon: $e');
    }
  }

  /// Get coupon statistics
  Future<Map<String, dynamic>> getCouponStats(String couponId) async {
    try {
      final coupon = await _firestore.collection('coupons').doc(couponId).get();
      if (!coupon.exists) {
        throw Exception('Coupon not found');
      }

      final usageSnapshot = await _firestore
          .collection('coupon_usage')
          .where('couponId', isEqualTo: couponId)
          .get();

      final totalDiscount = usageSnapshot.docs.fold<double>(
        0,
        (sum, doc) => sum + (doc.data()['discountAmount'] ?? 0),
      );

      return {
        'totalUsage': usageSnapshot.docs.length,
        'totalDiscount': totalDiscount,
        'averageDiscount': usageSnapshot.docs.isNotEmpty
            ? totalDiscount / usageSnapshot.docs.length
            : 0,
      };
    } catch (e) {
      return {
        'totalUsage': 0,
        'totalDiscount': 0,
        'averageDiscount': 0,
      };
    }
  }
}
