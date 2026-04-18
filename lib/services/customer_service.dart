import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/customer_model.dart';
import '../models/address_model.dart';

class CustomerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ==================== Customer Profile ====================

  // Get current customer ID
  String? getCurrentCustomerId() {
    return _auth.currentUser?.uid;
  }

  // Generate unique referral code
  String _generateReferralCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return String.fromCharCodes(
      Iterable.generate(
        8,
            (_) => chars.codeUnitAt(random.nextInt(chars.length)),
      ),
    );
  }

  // Create customer profile
  Future<void> createCustomerProfile({
    required String userId,
    required String fullName,
    required String email,
    required String phone,
    String? photoURL,
  }) async {
    try {
      final customerId = userId;
      final referralCode = _generateReferralCode();

      final customer = CustomerModel(
        customerId: customerId,
        userId: userId,
        fullName: fullName,
        email: email,
        phone: phone,
        photoURL: photoURL,
        referralCode: referralCode,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('customers')
          .doc(customerId)
          .set(customer.toMap());
    } catch (e) {
      throw Exception('فشل إنشاء ملف العميل: $e');
    }
  }

  // Get customer profile
  Future<CustomerModel?> getCustomerProfile(String customerId) async {
    try {
      final doc =
      await _firestore.collection('customers').doc(customerId).get();

      if (doc.exists) {
        return CustomerModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      throw Exception('فشل تحميل بيانات العميل: $e');
    }
  }

  // Get customer profile stream
  Stream<CustomerModel?> getCustomerProfileStream(String customerId) {
    return _firestore
        .collection('customers')
        .doc(customerId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return CustomerModel.fromSnapshot(doc);
      }
      return null;
    });
  }

  // Update customer profile
  Future<void> updateCustomerProfile({
    required String customerId,
    String? fullName,
    String? phone,
    String? photoURL,
    String? defaultAddressId,
  }) async {
    try {
      final Map<String, dynamic> updates = {};

      if (fullName != null) updates['fullName'] = fullName;
      if (phone != null) updates['phone'] = phone;
      if (photoURL != null) updates['photoURL'] = photoURL;
      if (defaultAddressId != null) {
        updates['defaultAddressId'] = defaultAddressId;
      }

      if (updates.isNotEmpty) {
        await _firestore
            .collection('customers')
            .doc(customerId)
            .update(updates);
      }
    } catch (e) {
      throw Exception('فشل تحديث البيانات: $e');
    }
  }

  // Update loyalty points
  Future<void> updateLoyaltyPoints(String customerId, int points) async {
    try {
      await _firestore.collection('customers').doc(customerId).update({
        'loyaltyPoints': FieldValue.increment(points),
      });
    } catch (e) {
      throw Exception('فشل تحديث النقاط: $e');
    }
  }

  // Increment total orders
  Future<void> incrementTotalOrders(String customerId,
      double orderAmount) async {
    try {
      await _firestore.collection('customers').doc(customerId).update({
        'totalOrders': FieldValue.increment(1),
        'totalSpent': FieldValue.increment(orderAmount),
        'lastOrderAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('فشل تحديث عدد الطلبات: $e');
    }
  }

  // ==================== Addresses Management ====================

  // Add new address
  Future<String> addAddress(AddressModel address) async {
    try {
      final doc = await _firestore.collection('addresses').add(address.toMap());

      // If this is the first address or marked as default, set it as default
      if (address.isDefault) {
        await updateCustomerProfile(
          customerId: address.customerId,
          defaultAddressId: doc.id,
        );
      }

      return doc.id;
    } catch (e) {
      throw Exception('فشل إضافة العنوان: $e');
    }
  }

  // Get customer addresses
  Future<List<AddressModel>> getCustomerAddresses(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('addresses')
          .where('customerId', isEqualTo: customerId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => AddressModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      throw Exception('فشل تحميل العناوين: $e');
    }
  }

  // Get addresses stream
  Stream<List<AddressModel>> getCustomerAddressesStream(String customerId) {
    return _firestore
        .collection('addresses')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => AddressModel.fromSnapshot(doc))
            .toList());
  }

  // Get address by ID
  Future<AddressModel?> getAddressById(String addressId) async {
    try {
      final doc = await _firestore.collection('addresses').doc(addressId).get();

      if (doc.exists) {
        return AddressModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      throw Exception('فشل تحميل العنوان: $e');
    }
  }

  // Update address
  Future<void> updateAddress(String addressId, AddressModel address) async {
    try {
      await _firestore
          .collection('addresses')
          .doc(addressId)
          .update(address.toMap());

      // If marked as default, update customer profile
      if (address.isDefault) {
        await updateCustomerProfile(
          customerId: address.customerId,
          defaultAddressId: addressId,
        );
      }
    } catch (e) {
      throw Exception('فشل تحديث العنوان: $e');
    }
  }

  // Delete address
  Future<void> deleteAddress(String addressId, String customerId) async {
    try {
      await _firestore.collection('addresses').doc(addressId).delete();

      // If this was the default address, clear it from customer profile
      final customer = await getCustomerProfile(customerId);
      if (customer?.defaultAddressId == addressId) {
        await updateCustomerProfile(
          customerId: customerId,
          defaultAddressId: null,
        );
      }
    } catch (e) {
      throw Exception('فشل حذف العنوان: $e');
    }
  }

  // Set address as default
  Future<void> setDefaultAddress(String addressId, String customerId) async {
    try {
      // Remove default flag from all addresses
      final addresses = await getCustomerAddresses(customerId);
      for (var addr in addresses) {
        await _firestore.collection('addresses').doc(addr.addressId).update({
          'isDefault': false,
        });
      }

      // Set new default
      await _firestore.collection('addresses').doc(addressId).update({
        'isDefault': true,
      });

      // Update customer profile
      await updateCustomerProfile(
        customerId: customerId,
        defaultAddressId: addressId,
      );
    } catch (e) {
      throw Exception('فشل تعيين العنوان الافتراضي: $e');
    }
  }

  // Get default address
  Future<AddressModel?> getDefaultAddress(String customerId) async {
    try {
      final customer = await getCustomerProfile(customerId);
      if (customer?.defaultAddressId != null) {
        return await getAddressById(customer!.defaultAddressId!);
      }
      return null;
    } catch (e) {
      throw Exception('فشل تحميل العنوان الافتراضي: $e');
    }
  }
}
