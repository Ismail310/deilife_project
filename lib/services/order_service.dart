import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get customer's orders with optional status filter
  Future<List<OrderModel>> getCustomerOrders(
    String customerId, {
    String? statusFilter,
  }) async {
    try {
      Query query = _firestore
          .collection('orders')
          .where('customerId', isEqualTo: customerId)
          .orderBy('createdAt', descending: true);

      if (statusFilter != null && statusFilter.isNotEmpty) {
        query = query.where('status', isEqualTo: statusFilter);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => OrderModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('Error getting customer orders: $e');
      return [];
    }
  }

  // Get single order by ID
  Future<OrderModel?> getOrder(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (doc.exists) {
        return OrderModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      print('Error getting order: $e');
      return null;
    }
  }

  // Stream for real-time order updates
  Stream<OrderModel> getOrderStream(String orderId) {
    return _firestore
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .map((doc) => OrderModel.fromSnapshot(doc));
  }

  // Stream for customer's orders
  Stream<List<OrderModel>> getCustomerOrdersStream(String customerId) {
    return _firestore
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => OrderModel.fromSnapshot(doc)).toList());
  }

  // Cancel order
  Future<bool> cancelOrder(String orderId, String reason) async {
    try {
      final order = await getOrder(orderId);
      if (order == null) return false;

      // Can only cancel if order is pending or accepted
      if (!order.isPending && !order.isAccepted) {
        throw Exception('Cannot cancel order in ${order.status} status');
      }

      await _firestore.collection('orders').doc(orderId).update({
        'status': 'cancelled',
        'cancellationReason': reason,
        'cancelledAt': Timestamp.now(),
      });

      return true;
    } catch (e) {
      print('Error cancelling order: $e');
      rethrow;
    }
  }

  // Reorder - create new order from existing order
  Future<String> reorder(OrderModel originalOrder) async {
    try {
      // Create new order with same items
      final newOrder = originalOrder.copyWith(
        orderId: '', // Will be set by Firestore
        status: 'pending',
        createdAt: DateTime.now(),
        acceptedAt: null,
        deliveredAt: null,
        driverId: null,
        paymentStatus: 'pending',
      );

      final docRef =
          await _firestore.collection('orders').add(newOrder.toMap());
      await docRef.update({'orderId': docRef.id});

      return docRef.id;
    } catch (e) {
      print('Error reordering: $e');
      rethrow;
    }
  }

  // Get order statistics for customer
  Future<Map<String, dynamic>> getOrderStatistics(String customerId) async {
    try {
      final orders = await getCustomerOrders(customerId);

      int totalOrders = orders.length;
      int completedOrders = orders.where((o) => o.isCompleted).length;
      int cancelledOrders = orders.where((o) => o.isCancelled).length;
      int activeOrders = orders.where((o) => o.isActive).length;
      double totalSpent =
          orders.where((o) => o.isCompleted).fold(0, (sum, o) => sum + o.total);

      return {
        'totalOrders': totalOrders,
        'completedOrders': completedOrders,
        'cancelledOrders': cancelledOrders,
        'activeOrders': activeOrders,
        'totalSpent': totalSpent,
      };
    } catch (e) {
      print('Error getting order statistics: $e');
      return {
        'totalOrders': 0,
        'completedOrders': 0,
        'cancelledOrders': 0,
        'activeOrders': 0,
        'totalSpent': 0.0,
      };
    }
  }

  // Get orders by status
  Future<List<OrderModel>> getOrdersByStatus(
    String customerId,
    String status,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('customerId', isEqualTo: customerId)
          .where('status', isEqualTo: status)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => OrderModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('Error getting orders by status: $e');
      return [];
    }
  }

  // Get active orders (not delivered or cancelled)
  Future<List<OrderModel>> getActiveOrders(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('customerId', isEqualTo: customerId)
          .where('status', whereIn: [
        'pending',
        'accepted',
        'preparing',
        'ready',
        'picked_up',
        'delivering'
      ]).orderBy('createdAt', descending: true).get();

      return snapshot.docs
          .map((doc) => OrderModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      print('Error getting active orders: $e');
      // Fallback: get all orders and filter
      final allOrders = await getCustomerOrders(customerId);
      return allOrders.where((o) => o.isActive).toList();
    }
  }

  // Update order status (for testing/admin)
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final updateData = <String, dynamic>{
        'status': newStatus,
      };

      if (newStatus == 'accepted') {
        updateData['acceptedAt'] = Timestamp.now();
      } else if (newStatus == 'delivered') {
        updateData['deliveredAt'] = Timestamp.now();
        updateData['paymentStatus'] = 'paid';
      }

      await _firestore.collection('orders').doc(orderId).update(updateData);
    } catch (e) {
      print('Error updating order status: $e');
      rethrow;
    }
  }

  // Check if order can be cancelled
  bool canCancelOrder(OrderModel order) {
    return order.isPending || order.isAccepted;
  }

  // Check if order can be reordered
  bool canReorder(OrderModel order) {
    return order.isDelivered || order.isCancelled;
  }

  // Get order status display text
  String getOrderStatusText(String status) {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'accepted':
        return 'Accepted';
      case 'preparing':
        return 'Preparing';
      case 'ready':
        return 'Ready for Pickup';
      case 'picked_up':
        return 'Picked Up';
      case 'delivering':
        return 'On the Way';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status;
    }
  }

  // Get order status color
  String getOrderStatusColor(String status) {
    switch (status) {
      case 'pending':
        return 'orange';
      case 'accepted':
      case 'preparing':
        return 'blue';
      case 'ready':
      case 'picked_up':
      case 'delivering':
        return 'purple';
      case 'delivered':
        return 'green';
      case 'cancelled':
        return 'red';
      default:
        return 'grey';
    }
  }
}
