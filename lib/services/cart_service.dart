import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // ==================== Cart Management ====================

  // Get or create cart for customer and market
  Future<CartModel?> getCart(String customerId, String marketId) async {
    try {
      final snapshot = await _firestore
          .collection('carts')
          .where('customerId', isEqualTo: customerId)
          .where('marketId', isEqualTo: marketId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return CartModel.fromSnapshot(snapshot.docs.first);
      }
      return null;
    } catch (e) {
      throw Exception('فشل تحميل السلة: $e');
    }
  }

  // Get cart stream
  Stream<CartModel?> getCartStream(String customerId, String marketId) {
    return _firestore
        .collection('carts')
        .where('customerId', isEqualTo: customerId)
        .where('marketId', isEqualTo: marketId)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return CartModel.fromSnapshot(snapshot.docs.first);
      }
      return null;
    });
  }

  // Get all customer carts (for multiple markets)
  Future<List<CartModel>> getAllCustomerCarts(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('carts')
          .where('customerId', isEqualTo: customerId)
          .get();

      return snapshot.docs
          .map((doc) => CartModel.fromSnapshot(doc))
          .where((cart) => cart.isNotEmpty)
          .toList();
    } catch (e) {
      throw Exception('فشل تحميل السلات: $e');
    }
  }

  // Add item to cart
  Future<void> addToCart({
    required String customerId,
    required String marketId,
    required String marketName,
    required ProductModel product,
    int quantity = 1,
  }) async {
    try {
      final cart = await getCart(customerId, marketId);

      final cartItem = CartItemModel(
        productId: product.productId,
        name: product.name,
        imageURL: product.images.isNotEmpty ? product.images.first : null,
        price: product.price,
        discount: product.hasDiscount
            ? product.calculatedDiscountPercentage.toDouble()
            : 0,
        finalPrice: product.finalPrice,
        quantity: quantity,
      );

      if (cart == null) {
        // Create new cart
        final newCart = CartModel(
          cartId: _firestore
              .collection('carts')
              .doc()
              .id,
          customerId: customerId,
          marketId: marketId,
          marketName: marketName,
          items: [cartItem],
          updatedAt: DateTime.now(),
        );

        await _firestore
            .collection('carts')
            .doc(newCart.cartId)
            .set(newCart.toMap());
      } else {
        // Update existing cart
        final existingItemIndex = cart.items.indexWhere(
              (item) => item.productId == product.productId,
        );

        List<CartItemModel> updatedItems = List.from(cart.items);

        if (existingItemIndex >= 0) {
          // Update quantity of existing item
          updatedItems[existingItemIndex].quantity += quantity;
        } else {
          // Add new item
          updatedItems.add(cartItem);
        }

        await _firestore.collection('carts').doc(cart.cartId).update({
          'items': updatedItems.map((item) => item.toMap()).toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw Exception('فشل إضافة المنتج للسلة: $e');
    }
  }

  // Update item quantity
  Future<void> updateItemQuantity({
    required String customerId,
    required String marketId,
    required String productId,
    required int quantity,
  }) async {
    try {
      final cart = await getCart(customerId, marketId);
      if (cart == null) return;

      final itemIndex = cart.items.indexWhere(
            (item) => item.productId == productId,
      );

      if (itemIndex >= 0) {
        List<CartItemModel> updatedItems = List.from(cart.items);

        if (quantity <= 0) {
          // Remove item if quantity is 0 or less
          updatedItems.removeAt(itemIndex);
        } else {
          // Update quantity
          updatedItems[itemIndex].quantity = quantity;
        }

        if (updatedItems.isEmpty) {
          // Delete cart if empty
          await _firestore.collection('carts').doc(cart.cartId).delete();
        } else {
          // Update cart
          await _firestore.collection('carts').doc(cart.cartId).update({
            'items': updatedItems.map((item) => item.toMap()).toList(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
    } catch (e) {
      throw Exception('فشل تحديث الكمية: $e');
    }
  }

  // Remove item from cart
  Future<void> removeFromCart({
    required String customerId,
    required String marketId,
    required String productId,
  }) async {
    try {
      final cart = await getCart(customerId, marketId);
      if (cart == null) return;

      final updatedItems = cart.items
          .where((item) => item.productId != productId)
          .toList();

      if (updatedItems.isEmpty) {
        // Delete cart if empty
        await _firestore.collection('carts').doc(cart.cartId).delete();
      } else {
        // Update cart
        await _firestore.collection('carts').doc(cart.cartId).update({
          'items': updatedItems.map((item) => item.toMap()).toList(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      throw Exception('فشل حذف المنتج من السلة: $e');
    }
  }

  // Clear cart
  Future<void> clearCart(String customerId, String marketId) async {
    try {
      final cart = await getCart(customerId, marketId);
      if (cart != null) {
        await _firestore.collection('carts').doc(cart.cartId).delete();
      }
    } catch (e) {
      throw Exception('فشل مسح السلة: $e');
    }
  }

  // Get cart item count
  Future<int> getCartItemCount(String customerId, String marketId) async {
    try {
      final cart = await getCart(customerId, marketId);
      return cart?.totalItems ?? 0;
    } catch (e) {
      return 0;
    }
  }

  // Check if product is in cart
  Future<bool> isProductInCart({
    required String customerId,
    required String marketId,
    required String productId,
  }) async {
    try {
      final cart = await getCart(customerId, marketId);
      if (cart == null) return false;

      return cart.items.any((item) => item.productId == productId);
    } catch (e) {
      return false;
    }
  }

  // Get product quantity in cart
  Future<int> getProductQuantity({
    required String customerId,
    required String marketId,
    required String productId,
  }) async {
    try {
      final cart = await getCart(customerId, marketId);
      if (cart == null) return 0;

      final item = cart.items.firstWhere(
            (item) => item.productId == productId,
        orElse: () =>
            CartItemModel(
              productId: '',
              name: '',
              price: 0,
              finalPrice: 0,
              quantity: 0,
            ),
      );

      return item.quantity;
    } catch (e) {
      return 0;
    }
  }

  // Calculate delivery fee (مؤقت - سيتم استبداله بـ API لاحقاً)
  double calculateDeliveryFee(double distance) {
    // Base fee: 10 SAR
    // Additional: 2 SAR per km
    const baseFee = 10.0;
    const perKmFee = 2.0;

    if (distance <= 0) return baseFee;

    return baseFee + (distance * perKmFee);
  }

  // Get total with delivery (مؤقت)
  Future<Map<String, double>> getCartTotals({
    required String customerId,
    required String marketId,
    double distance = 5.0, // Default 5km
    double? couponDiscount,
  }) async {
    try {
      final cart = await getCart(customerId, marketId);

      if (cart == null) {
        return {
          'subtotal': 0.0,
          'deliveryFee': 0.0,
          'discount': 0.0,
          'total': 0.0,
        };
      }

      final subtotal = cart.subtotal;
      final deliveryFee = calculateDeliveryFee(distance);
      final discount = couponDiscount ?? 0.0;
      final total = subtotal + deliveryFee - discount;

      return {
        'subtotal': subtotal,
        'deliveryFee': deliveryFee,
        'discount': discount,
        'total': total > 0 ? total : 0.0,
      };
    } catch (e) {
      throw Exception('فشل حساب المجموع: $e');
    }
  }
}
