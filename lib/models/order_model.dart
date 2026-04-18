import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItemModel {
  final String productId;
  final String name;
  final int quantity;
  final double price;

  OrderItemModel({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'quantity': quantity,
      'price': price,
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      quantity: map['quantity'] ?? 1,
      price: (map['price'] ?? 0.0).toDouble(),
    );
  }

  double get total => quantity * price;
}

class OrderModel {
  final String orderId;
  final String customerId;
  final String? driverId;
  final String marketId;
  final List<OrderItemModel> items;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String status;
  final GeoPoint? pickupLocation;
  final GeoPoint? deliveryLocation;
  final String pickupAddress;
  final String deliveryAddress;
  final String? customerNotes;
  final String paymentMethod;
  final String paymentStatus;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? deliveredAt;

  OrderModel({
    required this.orderId,
    required this.customerId,
    this.driverId,
    required this.marketId,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    this.status = 'pending',
    required this.pickupLocation,
    required this.deliveryLocation,
    required this.pickupAddress,
    required this.deliveryAddress,
    this.customerNotes,
    this.paymentMethod = 'cash',
    this.paymentStatus = 'pending',
    required this.createdAt,
    this.acceptedAt,
    this.deliveredAt,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'customerId': customerId,
      'driverId': driverId,
      'marketId': marketId,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'total': total,
      'status': status,
      'pickupLocation': pickupLocation,
      'deliveryLocation': deliveryLocation,
      'pickupAddress': pickupAddress,
      'deliveryAddress': deliveryAddress,
      'customerNotes': customerNotes,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'createdAt': Timestamp.fromDate(createdAt),
      'acceptedAt': acceptedAt != null ? Timestamp.fromDate(acceptedAt!) : null,
      'deliveredAt': deliveredAt != null
          ? Timestamp.fromDate(deliveredAt!)
          : null,
    };
  }

  // Create from Map
  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      orderId: map['orderId'] ?? '',
      customerId: map['customerId'] ?? '',
      driverId: map['driverId'],
      marketId: map['marketId'] ?? '',
      items: (map['items'] as List<dynamic>?)
          ?.map((item) => OrderItemModel.fromMap(item as Map<String, dynamic>))
          .toList() ??
          [],
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
      deliveryFee: (map['deliveryFee'] ?? 0.0).toDouble(),
      total: (map['total'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'pending',
      pickupLocation: map['pickupLocation'],
      deliveryLocation: map['deliveryLocation'],
      pickupAddress: map['pickupAddress'] ?? '',
      deliveryAddress: map['deliveryAddress'] ?? '',
      customerNotes: map['customerNotes'],
      paymentMethod: map['paymentMethod'] ?? 'cash',
      paymentStatus: map['paymentStatus'] ?? 'pending',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      acceptedAt: (map['acceptedAt'] as Timestamp?)?.toDate(),
      deliveredAt: (map['deliveredAt'] as Timestamp?)?.toDate(),
    );
  }

  // Create from DocumentSnapshot
  factory OrderModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return OrderModel.fromMap(data);
  }

  // Create from Firestore DocumentSnapshot
  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel.fromMap(data);
  }

  // Copy with
  OrderModel copyWith({
    String? orderId,
    String? customerId,
    String? driverId,
    String? marketId,
    List<OrderItemModel>? items,
    double? subtotal,
    double? deliveryFee,
    double? total,
    String? status,
    GeoPoint? pickupLocation,
    GeoPoint? deliveryLocation,
    String? pickupAddress,
    String? deliveryAddress,
    String? customerNotes,
    String? paymentMethod,
    String? paymentStatus,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? deliveredAt,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      customerId: customerId ?? this.customerId,
      driverId: driverId ?? this.driverId,
      marketId: marketId ?? this.marketId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      total: total ?? this.total,
      status: status ?? this.status,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      deliveryLocation: deliveryLocation ?? this.deliveryLocation,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      customerNotes: customerNotes ?? this.customerNotes,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
    );
  }

  // Helper methods
  bool get isPending => status == 'pending';

  bool get isAccepted => status == 'accepted';

  bool get isPreparing => status == 'preparing';

  bool get isReady => status == 'ready';

  bool get isPickedUp => status == 'picked_up';

  bool get isDelivering => status == 'delivering';

  bool get isDelivered => status == 'delivered';

  bool get isCancelled => status == 'cancelled';

  bool get isCompleted => isDelivered;

  bool get isActive => !isDelivered && !isCancelled;
}
