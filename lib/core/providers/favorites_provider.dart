import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/product_model.dart';

class FavoritesProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<String> _favoriteIds = [];
  List<ProductModel> _favoriteProducts = [];
  List<String> _favoriteMarketIds = []; // New: Track favorite markets
  bool _isLoading = false;

  List<String> get favoriteIds => _favoriteIds;
  List<ProductModel> get favoriteProducts => _favoriteProducts;
  List<String> get favoriteMarketIds => _favoriteMarketIds; // New getter
  bool get isLoading => _isLoading;

  FavoritesProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final user = _auth.currentUser;
    if (user == null) {
      _favoriteIds = [];
      _favoriteProducts = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    // notifyListeners(); // Avoid rebuilding during init if possible, or handle carefully

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      _favoriteIds = snapshot.docs
          .where((doc) => doc.data()['type'] == 'product' || doc.data()['type'] == null) // Default to product for backward compatibility
          .map((doc) => doc.id)
          .toList();

      _favoriteMarketIds = snapshot.docs
          .where((doc) => doc.data()['type'] == 'market')
          .map((doc) => doc.id)
          .toList();
      
      if (_favoriteIds.isNotEmpty) {
        await _fetchProductDetails();
      } else {
        _favoriteProducts = [];
      }
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchProductDetails() async {
    if (_favoriteIds.isEmpty) return;

    try {
      // Firestore 'in' query is limited to 10 items. 
      // For production, we'd need to chunk this or fetch individually.
      // For now, we'll fetch individually to be safe and simple.
      
      List<ProductModel> loadedProducts = [];
      
      for (String productId in _favoriteIds) {
        final doc = await _firestore.collection('products').doc(productId).get();
        if (doc.exists) {
          loadedProducts.add(ProductModel.fromSnapshot(doc));
        }
      }
      
      _favoriteProducts = loadedProducts;
    } catch (e) {
      debugPrint('Error fetching favorite product details: $e');
    }
  }

  bool isFavorite(String productId) {
    return _favoriteIds.contains(productId);
  }

  Future<void> toggleFavorite(ProductModel product) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final productId = product.productId;
    final isFav = isFavorite(productId);

    try {
      // Optimistic update
      if (isFav) {
        _favoriteIds.remove(productId);
        _favoriteProducts.removeWhere((p) => p.productId == productId);
      } else {
        _favoriteIds.add(productId);
        _favoriteProducts.add(product);
      }
      notifyListeners();

      // Firestore update
      final userRef = _firestore.collection('users').doc(user.uid);
      final favoriteRef = userRef.collection('favorites').doc(productId);

      if (isFav) {
        await favoriteRef.delete();
      } else {
        await favoriteRef.set({
          'productId': productId,
          'addedAt': FieldValue.serverTimestamp(),
          'type': 'product', // Explicitly mark as product
        });
      }
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      // Revert on error
      if (isFav) {
        _favoriteIds.add(productId);
        _favoriteProducts.add(product);
      } else {
        _favoriteIds.remove(productId);
        _favoriteProducts.removeWhere((p) => p.productId == productId);
      }
      notifyListeners();
    }
  }

  // New: Market Favorites Logic
  bool isFavoriteMarket(String marketId) {
    return _favoriteMarketIds.contains(marketId);
  }

  Future<void> toggleFavoriteMarket(String marketId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final isFav = isFavoriteMarket(marketId);

    try {
      // Optimistic update
      if (isFav) {
        _favoriteMarketIds.remove(marketId);
      } else {
        _favoriteMarketIds.add(marketId);
      }
      notifyListeners();

      // Firestore update
      final userRef = _firestore.collection('users').doc(user.uid);
      final favoriteRef = userRef.collection('favorites').doc(marketId);

      if (isFav) {
        await favoriteRef.delete();
      } else {
        await favoriteRef.set({
          'marketId': marketId,
          'addedAt': FieldValue.serverTimestamp(),
          'type': 'market',
        });
      }
    } catch (e) {
      debugPrint('Error toggling favorite market: $e');
      // Revert on error
      if (isFav) {
        _favoriteMarketIds.add(marketId);
      } else {
        _favoriteMarketIds.remove(marketId);
      }
      notifyListeners();
    }
  }
  
  // Refresh favorites (e.g. on pull to refresh)
  Future<void> refreshFavorites() async {
    await _loadFavorites();
  }
}
