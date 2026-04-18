import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/driver_model.dart';
import '../models/order_model.dart';
import '../models/ride_model.dart';
import '../models/ride_request_model.dart';

class DriverService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current driver ID
  String? get currentDriverId => _auth.currentUser?.uid;

  // ==================== Driver Status Management ====================

  /// تحديث حالة السائق (Online/Offline)
  Future<void> updateDriverStatus(bool isOnline) async {
    if (currentDriverId == null) throw Exception('No driver logged in');

    try {
      await _firestore.collection('drivers').doc(currentDriverId).update({
        'isAvailable': isOnline,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update driver status: $e');
    }
  }

  /// تحديث موقع السائق الحالي
  Future<void> updateDriverLocation(double latitude, double longitude) async {
    if (currentDriverId == null) throw Exception('No driver logged in');

    try {
      final geoPoint = GeoPoint(latitude, longitude);
      await _firestore.collection('drivers').doc(currentDriverId).update({
        'currentLocation': geoPoint,
        'lastLocationUpdate': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update driver location: $e');
    }
  }

  /// الحصول على بيانات السائق الحالي
  Future<DriverModel?> getCurrentDriver() async {
    if (currentDriverId == null) return null;

    try {
      final doc =
          await _firestore.collection('drivers').doc(currentDriverId).get();

      if (!doc.exists) return null;

      return DriverModel.fromSnapshot(doc);
    } catch (e) {
      throw Exception('Failed to get driver data: $e');
    }
  }

  /// الاستماع لتحديثات بيانات السائق
  Stream<DriverModel?> getDriverStream() {
    if (currentDriverId == null) return Stream.value(null);

    return _firestore
        .collection('drivers')
        .doc(currentDriverId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return DriverModel.fromSnapshot(doc);
    });
  }

  // ==================== Order Management ====================

  /// الحصول على الطلبات المتاحة للسائق (القريبة منه)
  /// في الإصدار الحالي: نحصل على جميع الطلبات pending
  /// في المستقبل: سنستخدم GeoFirestore للبحث بالمسافة
  Stream<List<OrderModel>> getAvailableOrders() {
    return _firestore
        .collection('orders')
        .where('status', isEqualTo: 'pending')
        .where('driverId', isNull: true)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromSnapshot(doc))
            .toList());
  }

  /// قبول طلب توصيل
  Future<void> acceptOrder(String orderId) async {
    if (currentDriverId == null) throw Exception('No driver logged in');

    try {
      await _firestore.collection('orders').doc(orderId).update({
        'driverId': currentDriverId,
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to accept order: $e');
    }
  }

  /// رفض طلب توصيل
  Future<void> rejectOrder(String orderId) async {
    // في المستقبل يمكن حفظ قائمة بالطلبات المرفوضة
    // حاليًا: لا نفعل شيء (الطلب يبقى متاح لسائقين آخرين)
  }

  /// بدء التوصيل (السائق وصل للمتجر وأخذ الطلب)
  Future<void> startDelivery(String orderId) async {
    if (currentDriverId == null) throw Exception('No driver logged in');

    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'picked_up',
        'pickedUpAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to start delivery: $e');
    }
  }

  /// إتمام التوصيل
  Future<void> completeDelivery(String orderId) async {
    if (currentDriverId == null) throw Exception('No driver logged in');

    try {
      // Get order to calculate earnings
      final orderDoc =
          await _firestore.collection('orders').doc(orderId).get();
      final order = OrderModel.fromSnapshot(orderDoc);

      // Update order status
      await _firestore.collection('orders').doc(orderId).update({
        'status': 'delivered',
        'deliveredAt': FieldValue.serverTimestamp(),
      });

      // Add earnings to driver wallet
      await _addEarnings(order.deliveryFee);

      // Increment total deliveries
      await _firestore.collection('drivers').doc(currentDriverId).update({
        'totalDeliveries': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to complete delivery: $e');
    }
  }

  /// الحصول على الطلبات النشطة للسائق
  Stream<List<OrderModel>> getActiveOrders() {
    if (currentDriverId == null) return Stream.value([]);

    return _firestore
        .collection('orders')
        .where('driverId', isEqualTo: currentDriverId)
        .where('status', whereIn: ['accepted', 'picked_up', 'delivering'])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromSnapshot(doc))
            .toList());
  }

  /// الحصول على تاريخ الطلبات المكتملة
  Stream<List<OrderModel>> getCompletedOrders({int limit = 50}) {
    if (currentDriverId == null) return Stream.value([]);

    return _firestore
        .collection('orders')
        .where('driverId', isEqualTo: currentDriverId)
        .where('status', isEqualTo: 'delivered')
        .orderBy('deliveredAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromSnapshot(doc))
            .toList());
  }

  // ==================== Ride Management (Integrated with Customer App) ====================

  /// الحصول على طلبات النقل المتاحة (من تطبيق العميل)
  /// Uses 'rides' collection to match customer app
  Stream<List<RideModel>> getAvailableRidesStream() {
    return _firestore
        .collection('rides')
        .where('status', isEqualTo: 'requested')
        .where('driverId', isNull: true)
        .orderBy('requestedAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RideModel.fromSnapshot(doc))
            .toList());
  }

  /// قبول طلب نقل من العميل
  Future<void> acceptRideRequest(String rideId) async {
    if (currentDriverId == null) throw Exception('No driver logged in');

    try {
      await _firestore.collection('rides').doc(rideId).update({
        'driverId': currentDriverId,
        'status': 'accepted',
        'acceptedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to accept ride: $e');
    }
  }

  /// تحديث حالة الرحلة إلى "في الطريق للعميل"
  Future<void> updateRideToPickingUp(String rideId) async {
    if (currentDriverId == null) throw Exception('No driver logged in');

    try {
      await _firestore.collection('rides').doc(rideId).update({
        'status': 'pickingUp',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update ride status: $e');
    }
  }

  /// بدء الرحلة (العميل في السيارة)
  Future<void> startRideTrip(String rideId) async {
    if (currentDriverId == null) throw Exception('No driver logged in');

    try {
      await _firestore.collection('rides').doc(rideId).update({
        'status': 'inProgress',
        'startedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to start ride: $e');
    }
  }

  /// إتمام الرحلة
  Future<void> completeRideTrip(String rideId) async {
    if (currentDriverId == null) throw Exception('No driver logged in');

    try {
      // Get ride to calculate earnings
      final rideDoc = await _firestore.collection('rides').doc(rideId).get();
      final ride = RideModel.fromSnapshot(rideDoc);

      // Update ride status to completed
      await _firestore.collection('rides').doc(rideId).update({
        'status': 'completed',
        'completedAt': FieldValue.serverTimestamp(),
      });

      // Add earnings (driver gets the full fare)
      await _addEarnings(ride.finalFare);

      // Increment total deliveries (rides count as deliveries)
      await _firestore.collection('drivers').doc(currentDriverId).update({
        'totalDeliveries': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to complete ride: $e');
    }
  }

  /// الحصول على الرحلات النشطة للسائق
  Stream<List<RideModel>> getActiveRidesStream() {
    if (currentDriverId == null) return Stream.value([]);

    return _firestore
        .collection('rides')
        .where('driverId', isEqualTo: currentDriverId)
        .where('status', whereIn: ['accepted', 'pickingUp', 'inProgress'])
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RideModel.fromSnapshot(doc))
            .toList());
  }

  /// الحصول على رحلة محددة
  Stream<RideModel> getRideStream(String rideId) {
    return _firestore
        .collection('rides')
        .doc(rideId)
        .snapshots()
        .map((doc) => RideModel.fromSnapshot(doc));
  }

  // ==================== Legacy Ride Requests (Keep for backward compatibility) ====================

  /// الحصول على طلبات النقل المتاحة (Legacy - using ride_requests)
  Stream<List<RideRequestModel>> getAvailableRides() {
    return _firestore
        .collection('ride_requests')
        .where('status', isEqualTo: 'pending')
        .where('driverId', isNull: true)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RideRequestModel.fromSnapshot(doc))
            .toList());
  }

  /// الحصول على الرحلات النشطة (Legacy)
  Stream<List<RideRequestModel>> getActiveRides() {
    if (currentDriverId == null) return Stream.value([]);

    return _firestore
        .collection('ride_requests')
        .where('driverId', isEqualTo: currentDriverId)
        .where('status', whereIn: ['accepted', 'in_progress'])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RideRequestModel.fromSnapshot(doc))
            .toList());
  }

  // ==================== Earnings & Wallet ====================

  /// إضافة أرباح إلى محفظة السائق
  Future<void> _addEarnings(double amount) async {
    if (currentDriverId == null) throw Exception('No driver logged in');

    try {
      // Update wallet balance
      final walletRef = _firestore.collection('wallets').doc(currentDriverId);
      await walletRef.update({
        'balance': FieldValue.increment(amount),
      });

      // Add transaction record
      await walletRef.collection('transactions').add({
        'amount': amount,
        'type': 'earning',
        'description': 'أرباح توصيل',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add earnings: $e');
    }
  }

  /// الحصول على أرباح اليوم
  Future<double> getTodayEarnings() async {
    if (currentDriverId == null) return 0.0;

    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);

      final snapshot = await _firestore
          .collection('wallets')
          .doc(currentDriverId)
          .collection('transactions')
          .where('type', isEqualTo: 'earning')
          .where('createdAt', isGreaterThanOrEqualTo: startOfDay)
          .get();

      double total = 0.0;
      for (var doc in snapshot.docs) {
        total += (doc.data()['amount'] ?? 0.0).toDouble();
      }

      return total;
    } catch (e) {
      return 0.0;
    }
  }

  /// الحصول على أرباح الأسبوع
  Future<double> getWeeklyEarnings() async {
    if (currentDriverId == null) return 0.0;

    try {
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: 7));

      final snapshot = await _firestore
          .collection('wallets')
          .doc(currentDriverId)
          .collection('transactions')
          .where('type', isEqualTo: 'earning')
          .where('createdAt', isGreaterThanOrEqualTo: startOfWeek)
          .get();

      double total = 0.0;
      for (var doc in snapshot.docs) {
        total += (doc.data()['amount'] ?? 0.0).toDouble();
      }

      return total;
    } catch (e) {
      return 0.0;
    }
  }

  // ==================== Statistics ====================

  /// الحصول على إحصائيات السائق
  Future<Map<String, dynamic>> getDriverStats() async {
    if (currentDriverId == null) {
      return {
        'totalDeliveries': 0,
        'todayDeliveries': 0,
        'rating': 0.0,
        'todayEarnings': 0.0,
        'weeklyEarnings': 0.0,
      };
    }

    try {
      final driver = await getCurrentDriver();
      final todayEarnings = await getTodayEarnings();
      final weeklyEarnings = await getWeeklyEarnings();

      // Count today's deliveries
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);

      final todayOrdersSnapshot = await _firestore
          .collection('orders')
          .where('driverId', isEqualTo: currentDriverId)
          .where('status', isEqualTo: 'delivered')
          .where('deliveredAt', isGreaterThanOrEqualTo: startOfDay)
          .get();

      return {
        'totalDeliveries': driver?.totalDeliveries ?? 0,
        'todayDeliveries': todayOrdersSnapshot.docs.length,
        'rating': driver?.rating ?? 0.0,
        'todayEarnings': todayEarnings,
        'weeklyEarnings': weeklyEarnings,
      };
    } catch (e) {
      throw Exception('Failed to get driver stats: $e');
    }
  }
}
