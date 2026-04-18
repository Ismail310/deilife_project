import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/driver_model.dart';
import '../models/market_model.dart';
import '../core/constants/firebase_constants.dart';
import 'auth_service.dart';

class MarketService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();

  // Cache market ID to avoid multiple queries
  String? _cachedMarketId;

  // Get current market data
  Future<MarketModel?> getCurrentMarket() async {
    try {
      final userId = _authService.currentUser?.uid;
      if (userId == null) return null;

      final querySnapshot = await _firestore
          .collection(FirebaseConstants.marketsCollection)
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isEmpty) return null;

      final market = MarketModel.fromFirestore(querySnapshot.docs.first);
      _cachedMarketId = market.uid;
      return market;
    } catch (e) {
      throw Exception('Failed to get market: $e');
    }
  }

  // Get market ID stream
  Stream<String?> getCurrentMarketIdStream() {
    final userId = _authService.currentUser?.uid;
    if (userId == null) return Stream.value(null);

    return _firestore
        .collection(FirebaseConstants.marketsCollection)
        .where('userId', isEqualTo: userId)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      return snapshot.docs.first.id;
    });
  }

  // Get market ID
  Future<String?> _getMarketId() async {
    if (_cachedMarketId != null) return _cachedMarketId;

    final market = await getCurrentMarket();
    return market?.uid;
  }

  // Get market stream
  Stream<MarketModel?> getMarketStream() {
    final userId = _authService.currentUser?.uid;
    if (userId == null) return Stream.value(null);

    return _firestore
        .collection(FirebaseConstants.marketsCollection)
        .where('userId', isEqualTo: userId)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      final market = MarketModel.fromFirestore(snapshot.docs.first);
      _cachedMarketId = market.uid;
      return market;
    });
  }

  // Get pending orders (new orders)
  Stream<List<OrderModel>> getPendingOrders() async* {
    final marketId = await _getMarketId();
    if (marketId == null) {
      yield [];
      return;
    }

    yield* _firestore
        .collection(FirebaseConstants.ordersCollection)
        .where('marketId', isEqualTo: marketId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => OrderModel.fromFirestore(doc))
            .toList());
  }

  // Get active orders (accepted, preparing, ready, picked_up, delivering)
  Stream<List<OrderModel>> getActiveOrders() async* {
    final marketId = await _getMarketId();
    if (marketId == null) {
      yield [];
      return;
    }

    yield* _firestore
        .collection(FirebaseConstants.ordersCollection)
        .where('marketId', isEqualTo: marketId)
        .where('status', whereIn: ['accepted', 'preparing', 'ready'])
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => OrderModel.fromFirestore(doc))
            .toList());
  }

  // Get completed orders
  Stream<List<OrderModel>> getCompletedOrders() async* {
    final marketId = await _getMarketId();
    if (marketId == null) {
      yield [];
      return;
    }

    yield* _firestore
        .collection(FirebaseConstants.ordersCollection)
        .where('marketId', isEqualTo: marketId)
        .where('status', isEqualTo: 'delivered')
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => OrderModel.fromFirestore(doc))
            .toList());
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _firestore
          .collection(FirebaseConstants.ordersCollection)
          .doc(orderId)
          .update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }

  // Accept order
  Future<void> acceptOrder(String orderId) async {
    await updateOrderStatus(orderId, 'accepted');
  }

  // Mark order as preparing
  Future<void> startPreparingOrder(String orderId) async {
    await updateOrderStatus(orderId, 'preparing');
  }

  // Mark order as ready for pickup
  Future<void> markOrderReady(String orderId) async {
    await updateOrderStatus(orderId, 'ready');
  }

  // Cancel order
  Future<void> cancelOrder(String orderId, String reason) async {
    try {
      await _firestore
          .collection(FirebaseConstants.ordersCollection)
          .doc(orderId)
          .update({
        'status': 'cancelled',
        'cancelReason': reason,
        'cancelledAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to cancel order: $e');
    }
  }

  // Get market products
  Stream<List<ProductModel>> getMarketProducts() async* {
    final marketId = await _getMarketId();
    if (marketId == null) {
      yield [];
      return;
    }

    yield* _firestore
        .collection(FirebaseConstants.productsCollection)
        .where('marketId', isEqualTo: marketId)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => ProductModel.fromFirestore(doc))
            .toList());
  }

  // Get market products by marketId
  Stream<List<ProductModel>> getMarketProductsStream(String marketId) {
    return _firestore
        .collection(FirebaseConstants.productsCollection)
        .where('marketId', isEqualTo: marketId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => ProductModel.fromFirestore(doc))
            .toList());
  }

  // Add product
  Future<void> addProduct(ProductModel product) async {
    try {
      await _firestore
          .collection(FirebaseConstants.productsCollection)
          .doc(product.productId)
          .set(product.toMap());
    } catch (e) {
      throw Exception('Failed to add product: $e');
    }
  }

  // Update product
  Future<void> updateProduct(ProductModel product) async {
    try {
      await _firestore
          .collection(FirebaseConstants.productsCollection)
          .doc(product.productId)
          .update(product.toMap());
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  // Delete product
  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore
          .collection(FirebaseConstants.productsCollection)
          .doc(productId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  // Toggle product availability
  Future<void> toggleProductAvailability(String productId,
      bool isAvailable) async {
    try {
      await _firestore
          .collection(FirebaseConstants.productsCollection)
          .doc(productId)
          .update({'isAvailable': isAvailable});
    } catch (e) {
      throw Exception('Failed to toggle product availability: $e');
    }
  }

  // Get available drivers nearby
  Stream<List<DriverModel>> getAvailableDrivers() {
    return _firestore
        .collection(FirebaseConstants.driversCollection)
        .where('isAvailable', isEqualTo: true)
        .where('isVerified', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => DriverModel.fromFirestore(doc))
            .toList());
  }

  // Get active drivers (currently delivering for this market)
  Stream<List<Map<String, dynamic>>> getActiveDriversWithOrders() async* {
    final marketId = await _getMarketId();
    if (marketId == null) {
      yield [];
      return;
    }

    await for (var ordersSnapshot in _firestore
        .collection(FirebaseConstants.ordersCollection)
        .where('marketId', isEqualTo: marketId)
        .where('status', whereIn: ['picked_up', 'delivering'])
        .snapshots()) {
      List<Map<String, dynamic>> result = [];

      for (var orderDoc in ordersSnapshot.docs) {
        final order = OrderModel.fromFirestore(orderDoc);

        if (order.driverId != null) {
          try {
            final driverDoc = await _firestore
                .collection(FirebaseConstants.driversCollection)
                .doc(order.driverId)
                .get();

            if (driverDoc.exists) {
              result.add({
                'driver': DriverModel.fromFirestore(driverDoc),
                'order': order,
              });
            }
          } catch (e) {
            // Skip if driver not found
            continue;
          }
        }
      }

      yield result;
    }
  }

  // Get market statistics - SIMPLIFIED
  Future<Map<String, dynamic>> getMarketStats() async {
    try {
      final marketId = await _getMarketId();
      if (marketId == null) {
        return {
          'todayRevenue': 0.0,
          'todayOrders': 0,
          'weeklyRevenue': 0.0,
          'pendingOrders': 0,
          'totalProducts': 0,
        };
      }

      // Get pending orders count only
      final pendingOrders = await _firestore
          .collection(FirebaseConstants.ordersCollection)
          .where('marketId', isEqualTo: marketId)
          .where('status', isEqualTo: 'pending')
          .get();

      // Get products count
      final products = await _firestore
          .collection(FirebaseConstants.productsCollection)
          .where('marketId', isEqualTo: marketId)
          .get();

      return {
        'todayRevenue': 0.0, // Will calculate when we have real orders
        'todayOrders': 0,
        'weeklyRevenue': 0.0,
        'pendingOrders': pendingOrders.docs.length,
        'totalProducts': products.docs.length,
      };
    } catch (e) {
      return {
        'todayRevenue': 0.0,
        'todayOrders': 0,
        'weeklyRevenue': 0.0,
        'pendingOrders': 0,
        'totalProducts': 0,
      };
    }
  }

  // Update market status (open/closed)
  Future<void> updateMarketStatus(bool isOpen) async {
    try {
      final market = await getCurrentMarket();
      if (market == null) throw Exception('Market not found');

      await _firestore
          .collection(FirebaseConstants.marketsCollection)
          .doc(market.uid)
          .update({'isOpen': isOpen});
    } catch (e) {
      throw Exception('Failed to update market status: $e');
    }
  }

  // Update market profile
  Future<void> updateMarketProfile(Map<String, dynamic> data) async {
    try {
      final market = await getCurrentMarket();
      if (market == null) throw Exception('Market not found');

      await _firestore
          .collection(FirebaseConstants.marketsCollection)
          .doc(market.uid)
          .update(data);
    } catch (e) {
      throw Exception('Failed to update market profile: $e');
    }
  }

  // Get market categories
  Future<List<String>> getMarketCategories() async {
    try {
      final market = await getCurrentMarket();
      if (market == null) return [];
      return market.categories;
    } catch (e) {
      return [];
    }
  }

  // Add category
  Future<void> addCategory(String category) async {
    try {
      final market = await getCurrentMarket();
      if (market == null) throw Exception('Market not found');

      final categories = List<String>.from(market.categories);
      if (!categories.contains(category)) {
        categories.add(category);
        await _firestore
            .collection(FirebaseConstants.marketsCollection)
            .doc(market.uid)
            .update({'categories': categories});
      }
    } catch (e) {
      throw Exception('Failed to add category: $e');
    }
  }

  // Update category (rename)
  Future<void> updateCategory(String oldCategory, String newCategory) async {
    try {
      final market = await getCurrentMarket();
      if (market == null) throw Exception('Market not found');

      final categories = List<String>.from(market.categories);
      final index = categories.indexOf(oldCategory);
      if (index != -1) {
        categories[index] = newCategory;

        // Update market categories
        await _firestore
            .collection(FirebaseConstants.marketsCollection)
            .doc(market.uid)
            .update({'categories': categories});

        // Update all products with this category
        final productsSnapshot = await _firestore
            .collection(FirebaseConstants.productsCollection)
            .where('marketId', isEqualTo: market.uid)
            .where('category', isEqualTo: oldCategory)
            .get();

        final batch = _firestore.batch();
        for (var doc in productsSnapshot.docs) {
          batch.update(doc.reference, {'category': newCategory});
        }
        await batch.commit();
      }
    } catch (e) {
      throw Exception('Failed to update category: $e');
    }
  }

  // Delete category
  Future<void> deleteCategory(String category) async {
    try {
      final market = await getCurrentMarket();
      if (market == null) throw Exception('Market not found');

      final categories = List<String>.from(market.categories);
      categories.remove(category);

      // Update market categories
      await _firestore
          .collection(FirebaseConstants.marketsCollection)
          .doc(market.uid)
          .update({'categories': categories});

      // Update all products with this category to 'أخرى'
      final productsSnapshot = await _firestore
          .collection(FirebaseConstants.productsCollection)
          .where('marketId', isEqualTo: market.uid)
          .where('category', isEqualTo: category)
          .get();

      if (productsSnapshot.docs.isNotEmpty) {
        final batch = _firestore.batch();
        for (var doc in productsSnapshot.docs) {
          batch.update(doc.reference, {'category': 'أخرى'});
        }
        await batch.commit();
      }
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }
}
