import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/notification_model.dart';
import '../models/order_model.dart';
import 'firestore_service.dart';

class NotificationListenerService {
  static final NotificationListenerService _instance =
      NotificationListenerService._internal();

  factory NotificationListenerService() {
    return _instance;
  }

  NotificationListenerService._internal();

  StreamSubscription? _orderSubscription;
  final Map<String, String> _lastKnownStatus = {};

  void init(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Listen to active orders
    _orderSubscription = FirestoreService()
        .getCustomerOrders(user.uid)
        .listen((orders) {
      for (var order in orders) {
        if (!order.isActive) continue;

        // Check if status changed
        if (_lastKnownStatus.containsKey(order.orderId)) {
          final lastStatus = _lastKnownStatus[order.orderId];
          if (lastStatus != order.status) {
            _handleStatusChange(context, order);
          }
        }
        
        // Update last known status
        _lastKnownStatus[order.orderId] = order.status;
      }
    });
  }

  void _handleStatusChange(BuildContext context, OrderModel order) {
    String title = 'Order Update';
    String body = 'Your order status has changed to ${order.status}';

    switch (order.status) {
      case 'preparing':
        title = 'Order Preparing';
        body = 'The market is preparing your order.';
        break;
      case 'delivering':
        title = 'Order on the Way';
        body = 'The driver has picked up your order.';
        break;
      case 'delivered':
        title = 'Order Delivered';
        body = 'Enjoy your meal! Your order has been delivered.';
        break;
    }

    // 1. Show In-App SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(body),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'View',
          onPressed: () {
            // Navigate to tracking (if possible, or just let user go there)
          },
        ),
      ),
    );

    // 2. Create Notification in Firestore
    final notification = NotificationModel(
      notificationId: const Uuid().v4(),
      userId: order.customerId,
      title: title,
      body: body,
      type: 'order_update',
      data: {'orderId': order.orderId},
      isRead: false,
      createdAt: DateTime.now(),
    );

    FirestoreService().createNotification(notification);
  }

  void dispose() {
    _orderSubscription?.cancel();
  }
}
