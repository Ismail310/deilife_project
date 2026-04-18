import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create notification
  Future<void> createNotification(NotificationModel notification) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notification.notificationId)
          .set(notification.toMap());
    } catch (e) {
      print('Error creating notification: $e');
      rethrow;
    }
  }

  // Get user notifications stream
  Stream<List<NotificationModel>> getUserNotificationsStream(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => NotificationModel.fromSnapshot(doc))
            .toList());
  }

  // Get user notifications (one-time fetch)
  Future<List<NotificationModel>> getUserNotifications(
    String userId, {
    int limit = 50,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => NotificationModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('Error getting notifications: $e');
      return [];
    }
  }

  // Get unread count
  Future<int> getUnreadCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      return snapshot.docs.length;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }

  // Stream for unread count
  Stream<int> getUnreadCountStream(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .where('isRead', isEqualTo: false)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
    } catch (e) {
      print('Error marking notification as read: $e');
      rethrow;
    }
  }

  // Mark all as read
  Future<void> markAllAsRead(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'isRead': true});
      }
      await batch.commit();
    } catch (e) {
      print('Error marking all as read: $e');
      rethrow;
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).delete();
    } catch (e) {
      print('Error deleting notification: $e');
      rethrow;
    }
  }

  // Delete all notifications
  Future<void> deleteAllNotifications(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      print('Error deleting all notifications: $e');
      rethrow;
    }
  }

  // Get notifications by type
  Future<List<NotificationModel>> getNotificationsByType(
    String userId,
    String type,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('type', isEqualTo: type)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => NotificationModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('Error getting notifications by type: $e');
      return [];
    }
  }

  // Create order notification
  Future<void> createOrderNotification({
    required String userId,
    required String orderId,
    required String status,
  }) async {
    String title = 'Order Update';
    String body = 'Your order status has changed';

    switch (status) {
      case 'accepted':
        title = 'Order Accepted';
        body = 'The market has accepted your order!';
        break;
      case 'preparing':
        title = 'Order Preparing';
        body = 'The market is preparing your order.';
        break;
      case 'ready':
        title = 'Order Ready';
        body = 'Your order is ready for pickup!';
        break;
      case 'picked_up':
        title = 'Order Picked Up';
        body = 'The driver has picked up your order.';
        break;
      case 'delivering':
        title = 'Order On the Way';
        body = 'Your order is on the way to you!';
        break;
      case 'delivered':
        title = 'Order Delivered';
        body = 'Enjoy! Your order has been delivered.';
        break;
      case 'cancelled':
        title = 'Order Cancelled';
        body = 'Your order has been cancelled.';
        break;
    }

    final notification = NotificationModel(
      notificationId: _firestore.collection('notifications').doc().id,
      userId: userId,
      title: title,
      body: body,
      type: 'order_update',
      data: {'orderId': orderId, 'status': status},
      createdAt: DateTime.now(),
    );

    await createNotification(notification);
  }

  // Create ride notification
  Future<void> createRideNotification({
    required String userId,
    required String rideId,
    required String status,
  }) async {
    String title = 'Ride Update';
    String body = 'Your ride status has changed';

    switch (status) {
      case 'accepted':
        title = 'Driver Found';
        body = 'A driver has accepted your ride request!';
        break;
      case 'arriving':
        title = 'Driver Arriving';
        body = 'Your driver is on the way to pick you up.';
        break;
      case 'in_progress':
        title = 'Ride Started';
        body = 'Your ride has started. Enjoy the trip!';
        break;
      case 'completed':
        title = 'Ride Completed';
        body = 'You have arrived at your destination.';
        break;
      case 'cancelled':
        title = 'Ride Cancelled';
        body = 'Your ride has been cancelled.';
        break;
    }

    final notification = NotificationModel(
      notificationId: _firestore.collection('notifications').doc().id,
      userId: userId,
      title: title,
      body: body,
      type: 'ride_update',
      data: {'rideId': rideId, 'status': status},
      createdAt: DateTime.now(),
    );

    await createNotification(notification);
  }

  // Create promotional notification
  Future<void> createPromotionalNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    final notification = NotificationModel(
      notificationId: _firestore.collection('notifications').doc().id,
      userId: userId,
      title: title,
      body: body,
      type: 'promotion',
      data: data,
      createdAt: DateTime.now(),
    );

    await createNotification(notification);
  }

  // Get notification icon based on type
  String getNotificationIcon(String type) {
    switch (type) {
      case 'order_update':
        return 'shopping_bag';
      case 'ride_update':
        return 'local_taxi';
      case 'promotion':
        return 'local_offer';
      default:
        return 'notifications';
    }
  }
}
