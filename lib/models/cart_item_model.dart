import 'package:cloud_firestore/cloud_firestore.dart';

class CartItemModel {
  final String productId;
  final String name;
  final String? imageURL;
  final double price;
  final double? discount;
  final double finalPrice;
  int quantity;
  final String? notes;

  CartItemModel({
    required this.productId,
    required this.name,
    this.imageURL,
    required this.price,
    this.discount,
    required this.finalPrice,
    this.quantity = 1,
    this.notes,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'name': name,
      'imageURL': imageURL,
      'price': price,
      'discount': discount,
      'finalPrice': finalPrice,
      'quantity': quantity,
      'notes': notes,
    };
  }

  // Create from Map
  factory CartItemModel.fromMap(Map<String, dynamic> map) {
    return CartItemModel(
      productId: map['productId'] ?? '',
      name: map['name'] ?? '',
      imageURL: map['imageURL'],
      price: (map['price'] ?? 0.0).toDouble(),
      discount: map['discount'] != null
          ? (map['discount'] as num).toDouble()
          : null,
      finalPrice: (map['finalPrice'] ?? 0.0).toDouble(),
      quantity: map['quantity'] ?? 1,
      notes: map['notes'],
    );
  }

  // Copy with
  CartItemModel copyWith({
    String? productId,
    String? name,
    String? imageURL,
    double? price,
    double? discount,
    double? finalPrice,
    int? quantity,
    String? notes,
  }) {
    return CartItemModel(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      imageURL: imageURL ?? this.imageURL,
      price: price ?? this.price,
      discount: discount ?? this.discount,
      finalPrice: finalPrice ?? this.finalPrice,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
    );
  }

  // Calculate total
  double get total => finalPrice * quantity;

  // Calculate savings
  double get savings {
    if (discount != null && discount! > 0) {
      return (price - finalPrice) * quantity;
    }
    return 0.0;
  }

  @override
  String toString() {
    return 'CartItemModel(productId: $productId, name: $name, quantity: $quantity, total: $total)';
  }
}

class CartModel {
  final String cartId;
  final String customerId;
  final String marketId;
  final String marketName;
  final List<CartItemModel> items;
  final DateTime updatedAt;

  CartModel({
    required this.cartId,
    required this.customerId,
    required this.marketId,
    required this.marketName,
    required this.items,
    required this.updatedAt,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'cartId': cartId,
      'customerId': customerId,
      'marketId': marketId,
      'marketName': marketName,
      'items': items.map((item) => item.toMap()).toList(),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Create from Map
  factory CartModel.fromMap(Map<String, dynamic> map) {
    return CartModel(
      cartId: map['cartId'] ?? '',
      customerId: map['customerId'] ?? '',
      marketId: map['marketId'] ?? '',
      marketName: map['marketName'] ?? '',
      items: (map['items'] as List<dynamic>?)
          ?.map((item) => CartItemModel.fromMap(item as Map<String, dynamic>))
          .toList() ??
          [],
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create from DocumentSnapshot
  factory CartModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return CartModel.fromMap(data);
  }

  // Copy with
  CartModel copyWith({
    String? cartId,
    String? customerId,
    String? marketId,
    String? marketName,
    List<CartItemModel>? items,
    DateTime? updatedAt,
  }) {
    return CartModel(
      cartId: cartId ?? this.cartId,
      customerId: customerId ?? this.customerId,
      marketId: marketId ?? this.marketId,
      marketName: marketName ?? this.marketName,
      items: items ?? this.items,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Calculate subtotal
  double get subtotal => items.fold(0, (total, item) => total + item.total);

  // Calculate total savings
  double get totalSavings =>
      items.fold(0, (total, item) => total + item.savings);

  // Total items count
  int get totalItems => items.fold(0, (count, item) => count + item.quantity);

  // Check if cart is empty
  bool get isEmpty => items.isEmpty;

  // Check if cart is not empty
  bool get isNotEmpty => items.isNotEmpty;

  @override
  String toString() {
    return 'CartModel(cartId: $cartId, marketName: $marketName, items: ${items
        .length}, subtotal: $subtotal)';
  }
}
