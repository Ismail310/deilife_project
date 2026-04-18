import 'package:flutter/foundation.dart';
import '../../models/cart_item_model.dart';
import '../../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItemModel> _items = [];
  String? _marketId;
  String? _marketName;

  List<CartItemModel> get items => List.unmodifiable(_items);
  String? get marketId => _marketId;
  String? get marketName => _marketName;

  double get subtotal => _items.fold(0, (total, item) => total + item.total);
  int get totalItems => _items.fold(0, (count, item) => count + item.quantity);

  // Add item to cart
  void addItem(ProductModel product, int quantity, {String? notes}) {
    // Check if adding from a different market
    if (_marketId != null && _marketId != product.marketId) {
      throw Exception('Different Market');
    }

    // Set market info if first item
    if (_items.isEmpty) {
      _marketId = product.marketId;
      _marketName = product.marketName;
    }

    // Check if item already exists
    final existingIndex = _items.indexWhere((item) => item.productId == product.productId);

    if (existingIndex >= 0) {
      // Update quantity
      _items[existingIndex].quantity += quantity;
    } else {
      // Add new item
      _items.add(CartItemModel(
        productId: product.productId,
        name: product.name,
        imageURL: product.images.isNotEmpty ? product.images.first : null,
        price: product.price,
        discount: product.discountPrice,
        finalPrice: product.finalPrice,
        quantity: quantity,
        notes: notes,
      ));
    }

    notifyListeners();
  }

  // Remove item from cart
  void removeItem(String productId) {
    _items.removeWhere((item) => item.productId == productId);
    if (_items.isEmpty) {
      _clearMarketInfo();
    }
    notifyListeners();
  }

  // Update item quantity
  void updateQuantity(String productId, int quantity) {
    final index = _items.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        removeItem(productId);
      } else {
        _items[index].quantity = quantity;
        notifyListeners();
      }
    }
  }

  // Clear cart
  void clearCart() {
    _items.clear();
    _clearMarketInfo();
    notifyListeners();
  }

  void _clearMarketInfo() {
    _marketId = null;
    _marketName = null;
  }
}
