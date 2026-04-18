import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:feleife_app_project/core/constants/firebase_constants.dart';
import 'package:feleife_app_project/models/user_model.dart';
import 'package:feleife_app_project/models/driver_model.dart';
import 'package:feleife_app_project/models/market_model.dart';
import 'package:feleife_app_project/models/product_model.dart';
import 'package:feleife_app_project/models/order_model.dart';
import 'package:feleife_app_project/models/wallet_model.dart';
import 'package:feleife_app_project/models/notification_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ====================
  // USER OPERATIONS
  // ====================

  Future<void> createUser(UserModel user) async {
    await _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(user.uid)
        .set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(uid)
        .get();

    if (doc.exists) {
      return UserModel.fromSnapshot(doc);
    }
    return null;
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(uid)
        .update(data);
  }

  Future<void> deleteUser(String uid) async {
    await _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(uid)
        .delete();
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _firestore
        .collection(FirebaseConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return UserModel.fromSnapshot(snapshot);
      }
      return null;
    });
  }

  // ====================
  // DRIVER OPERATIONS
  // ====================

  Future<void> createDriver(DriverModel driver) async {
    await _firestore
        .collection(FirebaseConstants.driversCollection)
        .doc(driver.uid)
        .set(driver.toMap());
  }

  Future<DriverModel?> getDriver(String uid) async {
    final doc = await _firestore
        .collection(FirebaseConstants.driversCollection)
        .doc(uid)
        .get();

    if (doc.exists) {
      return DriverModel.fromSnapshot(doc);
    }
    return null;
  }

  Future<void> updateDriver(String uid, Map<String, dynamic> data) async {
    await _firestore
        .collection(FirebaseConstants.driversCollection)
        .doc(uid)
        .update(data);
  }

  Stream<List<DriverModel>> getAvailableDriversStream() {
    return _firestore
        .collection(FirebaseConstants.driversCollection)
        .where(FirebaseConstants.isAvailable, isEqualTo: true)
        .where(FirebaseConstants.isVerified, isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => DriverModel.fromSnapshot(doc)).toList();
    });
  }

  // ====================
  // MARKET OPERATIONS
  // ====================

  Future<void> createMarket(MarketModel market) async {
    await _firestore
        .collection(FirebaseConstants.marketsCollection)
        .doc(market.uid)
        .set(market.toMap());
  }

  Future<MarketModel?> getMarket(String uid) async {
    final doc = await _firestore
        .collection(FirebaseConstants.marketsCollection)
        .doc(uid)
        .get();

    if (doc.exists) {
      return MarketModel.fromSnapshot(doc);
    }
    return null;
  }

  Future<void> updateMarket(String uid, Map<String, dynamic> data) async {
    await _firestore
        .collection(FirebaseConstants.marketsCollection)
        .doc(uid)
        .update(data);
  }

  Stream<List<MarketModel>> getAllMarketsStream() {
    return _firestore
        .collection(FirebaseConstants.marketsCollection)
        .where(FirebaseConstants.isActive, isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => MarketModel.fromSnapshot(doc)).toList();
    });
  }

  Stream<List<MarketModel>> getMarketsByCategory(String category) {
    return _firestore
        .collection(FirebaseConstants.marketsCollection)
        .where(FirebaseConstants.category, isEqualTo: category)
        .where(FirebaseConstants.isActive, isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => MarketModel.fromSnapshot(doc)).toList();
    });
  }

  // ====================
  // PRODUCT OPERATIONS
  // ====================

  Future<void> createProduct(ProductModel product) async {
    await _firestore
        .collection(FirebaseConstants.productsCollection)
        .doc(product.productId)
        .set(product.toMap());
  }

  Future<ProductModel?> getProduct(String productId) async {
    final doc = await _firestore
        .collection(FirebaseConstants.productsCollection)
        .doc(productId)
        .get();

    if (doc.exists) {
      return ProductModel.fromSnapshot(doc);
    }
    return null;
  }

  Future<void> updateProduct(String productId,
      Map<String, dynamic> data) async {
    await _firestore
        .collection(FirebaseConstants.productsCollection)
        .doc(productId)
        .update(data);
  }

  Future<void> deleteProduct(String productId) async {
    await _firestore
        .collection(FirebaseConstants.productsCollection)
        .doc(productId)
        .delete();
  }

  Stream<List<ProductModel>> getMarketProducts(String marketId) {
    return _firestore
        .collection(FirebaseConstants.productsCollection)
        .where(FirebaseConstants.marketId, isEqualTo: marketId)
        .where(FirebaseConstants.isAvailable, isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .toList();
    });
  }

  // ====================
  // ORDER OPERATIONS
  // ====================

  Future<void> createOrder(OrderModel order) async {
    await _firestore
        .collection(FirebaseConstants.ordersCollection)
        .doc(order.orderId)
        .set(order.toMap());
  }

  Future<OrderModel?> getOrder(String orderId) async {
    final doc = await _firestore
        .collection(FirebaseConstants.ordersCollection)
        .doc(orderId)
        .get();

    if (doc.exists) {
      return OrderModel.fromSnapshot(doc);
    }
    return null;
  }

  Future<void> updateOrder(String orderId, Map<String, dynamic> data) async {
    await _firestore
        .collection(FirebaseConstants.ordersCollection)
        .doc(orderId)
        .update(data);
  }

  Stream<OrderModel?> getOrderStream(String orderId) {
    return _firestore
        .collection(FirebaseConstants.ordersCollection)
        .doc(orderId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return OrderModel.fromSnapshot(snapshot);
      }
      return null;
    });
  }

  Stream<List<OrderModel>> getCustomerOrders(String customerId) {
    return _firestore
        .collection(FirebaseConstants.ordersCollection)
        .where(FirebaseConstants.customerId, isEqualTo: customerId)
        .orderBy(FirebaseConstants.createdAt, descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList();
    });
  }

  Stream<List<OrderModel>> getDriverOrders(String driverId) {
    return _firestore
        .collection(FirebaseConstants.ordersCollection)
        .where(FirebaseConstants.driverId, isEqualTo: driverId)
        .orderBy(FirebaseConstants.createdAt, descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList();
    });
  }

  Stream<List<OrderModel>> getMarketOrders(String marketId) {
    return _firestore
        .collection(FirebaseConstants.ordersCollection)
        .where(FirebaseConstants.marketId, isEqualTo: marketId)
        .orderBy(FirebaseConstants.createdAt, descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList();
    });
  }

  Stream<List<OrderModel>> getPendingOrders() {
    return _firestore
        .collection(FirebaseConstants.ordersCollection)
        .where(
        FirebaseConstants.status, isEqualTo: FirebaseConstants.statusPending)
        .orderBy(FirebaseConstants.createdAt, descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList();
    });
  }

  // ====================
  // WALLET OPERATIONS
  // ====================

  Future<void> createWallet(WalletModel wallet) async {
    await _firestore
        .collection(FirebaseConstants.walletsCollection)
        .doc(wallet.uid)
        .set(wallet.toMap());
  }

  Future<WalletModel?> getWallet(String uid) async {
    final doc = await _firestore
        .collection(FirebaseConstants.walletsCollection)
        .doc(uid)
        .get();

    if (doc.exists) {
      // Get transactions
      final transactionsSnapshot = await _firestore
          .collection(FirebaseConstants.walletsCollection)
          .doc(uid)
          .collection(FirebaseConstants.transactionsCollection)
          .orderBy(FirebaseConstants.createdAt, descending: true)
          .get();

      final transactions = transactionsSnapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data()))
          .toList();

      return WalletModel.fromSnapshot(doc, transactions: transactions);
    }
    return null;
  }

  Future<void> updateWalletBalance(String uid, double newBalance) async {
    await _firestore
        .collection(FirebaseConstants.walletsCollection)
        .doc(uid)
        .update({FirebaseConstants.balance: newBalance});
  }

  Future<void> addTransaction(String uid, TransactionModel transaction) async {
    await _firestore
        .collection(FirebaseConstants.walletsCollection)
        .doc(uid)
        .collection(FirebaseConstants.transactionsCollection)
        .doc(transaction.transactionId)
        .set(transaction.toMap());
  }

  Stream<WalletModel?> getWalletStream(String uid) {
    return _firestore
        .collection(FirebaseConstants.walletsCollection)
        .doc(uid)
        .snapshots()
        .asyncMap((snapshot) async {
      if (snapshot.exists) {
        final transactionsSnapshot = await _firestore
            .collection(FirebaseConstants.walletsCollection)
            .doc(uid)
            .collection(FirebaseConstants.transactionsCollection)
            .orderBy(FirebaseConstants.createdAt, descending: true)
            .limit(50)
            .get();

        final transactions = transactionsSnapshot.docs
            .map((doc) => TransactionModel.fromMap(doc.data()))
            .toList();

        return WalletModel.fromSnapshot(snapshot, transactions: transactions);
      }
      return null;
    });
  }

  // ====================
  // NOTIFICATION OPERATIONS
  // ====================

  Future<void> createNotification(NotificationModel notification) async {
    await _firestore
        .collection(FirebaseConstants.notificationsCollection)
        .doc(notification.notificationId)
        .set(notification.toMap());
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await _firestore
        .collection(FirebaseConstants.notificationsCollection)
        .doc(notificationId)
        .update({FirebaseConstants.isRead: true});
  }

  Stream<List<NotificationModel>> getUserNotifications(String userId) {
    return _firestore
        .collection(FirebaseConstants.notificationsCollection)
        .where(FirebaseConstants.userId, isEqualTo: userId)
        .orderBy(FirebaseConstants.createdAt, descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => NotificationModel.fromSnapshot(doc))
          .toList();
    });
  }

  Future<int> getUnreadNotificationCount(String userId) async {
    final snapshot = await _firestore
        .collection(FirebaseConstants.notificationsCollection)
        .where(FirebaseConstants.userId, isEqualTo: userId)
        .where(FirebaseConstants.isRead, isEqualTo: false)
        .get();

    return snapshot.docs.length;
  }
}
