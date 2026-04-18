import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== Get Products ====================

  // Get today's deals
  Stream<List<ProductModel>> getTodaysDeals({int limit = 10}) {
    return _firestore
        .collection('products')
        .where('isTodayDeal', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      final products = snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .where((product) => product.isDealActive)
          .toList();

      // Sort by salesCount in memory (to avoid needing composite index)
      products.sort((a, b) => b.salesCount.compareTo(a.salesCount));

      return products;
    });
  }

  // Get best sellers
  Stream<List<ProductModel>> getBestSellers({int limit = 10}) {
    return _firestore
        .collection('products')
        .where('isBestSeller', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      final products = snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .toList();

      // Sort by salesCount in memory
      products.sort((a, b) => b.salesCount.compareTo(a.salesCount));

      return products;
    });
  }

  // Get featured products
  Stream<List<ProductModel>> getFeaturedProducts({int limit = 4}) {
    return _firestore
        .collection('products')
        .where('isFeatured', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      final products = snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .where((product) => product.isFeaturedActive)
          .toList();

      // Sort by viewsCount in memory
      products.sort((a, b) => b.viewsCount.compareTo(a.viewsCount));

      return products;
    });
  }

  // Get new arrivals
  Stream<List<ProductModel>> getNewArrivals({int limit = 10}) {
    return _firestore
        .collection('products')
        .where('isNewArrival', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
      final products = snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .toList();

      // Sort by createdAt in memory
      products.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return products;
    });
  }

  // Get all products
  Stream<List<ProductModel>> getAllProducts({
    String? category,
    int? limit,
  }) {
    Query query = _firestore
        .collection('products')
        .where('isAvailable', isEqualTo: true);

    if (category != null && category != 'All' && category != 'الكل') {
      query = query.where('category', isEqualTo: category);
    }

    query = query.orderBy('createdAt', descending: true);

    if (limit != null) {
      query = query.limit(limit);
    }

    return query.snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => ProductModel.fromSnapshot(doc)).toList());
  }

  // Get products by market
  Stream<List<ProductModel>> getProductsByMarket(String marketId) {
    return _firestore
        .collection('products')
        .where('marketId', isEqualTo: marketId)
        .where('isAvailable', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => ProductModel.fromSnapshot(doc))
            .toList());
  }

  // Get product by ID
  Future<ProductModel?> getProductById(String productId) async {
    try {
      final doc = await _firestore.collection('products').doc(productId).get();

      if (doc.exists) {
        return ProductModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load product: $e');
    }
  }

  // Get product stream by ID
  Stream<ProductModel?> getProductStream(String productId) {
    return _firestore
        .collection('products')
        .doc(productId)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return ProductModel.fromSnapshot(doc);
      }
      return null;
    });
  }

  // Search products
  Stream<List<ProductModel>> searchProducts(String query) {
    return _firestore
        .collection('products')
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final products = snapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .toList();

      // Filter by name or description (case-insensitive)
      return products.where((product) {
        final searchLower = query.toLowerCase();
        return product.name.toLowerCase().contains(searchLower) ||
            product.description.toLowerCase().contains(searchLower) ||
            product.category.toLowerCase().contains(searchLower);
      }).toList();
    });
  }

  // ==================== Product Management ====================

  // Create product (for market owners)
  Future<String> createProduct(ProductModel product) async {
    try {
      final doc = await _firestore.collection('products').add(product.toMap());
      return doc.id;
    } catch (e) {
      throw Exception('Failed to create product: $e');
    }
  }

  // Update product
  Future<void> updateProduct(String productId, ProductModel product) async {
    try {
      await _firestore
          .collection('products')
          .doc(productId)
          .update(product.toMap());
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  // Delete product
  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).delete();
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  // Update product availability
  Future<void> updateProductAvailability(String productId,
      bool isAvailable) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'isAvailable': isAvailable,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update availability: $e');
    }
  }

  // Update product stock
  Future<void> updateStock(String productId, int stock) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'stock': stock,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update stock: $e');
    }
  }

  // Increment sales count
  Future<void> incrementSales(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'salesCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to increment sales: $e');
    }
  }

  // Increment views count
  Future<void> incrementViews(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'viewsCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to increment views: $e');
    }
  }

  // ==================== Marketing ====================

  // Set product as featured (مدفوع)
  Future<void> setFeatured(String productId, {
    required bool isFeatured,
    DateTime? featuredUntil,
  }) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'isFeatured': isFeatured,
        'featuredUntil':
        featuredUntil != null ? Timestamp.fromDate(featuredUntil) : null,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to set featured: $e');
    }
  }

  // Set product as best seller
  Future<void> setBestSeller(String productId, bool isBestSeller) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'isBestSeller': isBestSeller,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to set best seller: $e');
    }
  }

  // Set product as today's deal
  Future<void> setTodayDeal(String productId, {
    required bool isTodayDeal,
    DateTime? dealEndsAt,
  }) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'isTodayDeal': isTodayDeal,
        'dealEndsAt':
        dealEndsAt != null ? Timestamp.fromDate(dealEndsAt) : null,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to set today deal: $e');
    }
  }

  // Set product as new arrival
  Future<void> setNewArrival(String productId, bool isNewArrival) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'isNewArrival': isNewArrival,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to set new arrival: $e');
    }
  }
}
