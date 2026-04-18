import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/favorite_model.dart';

class FavoritesService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // ==================== Favorites Management ====================

  // Add to favorites
  Future<void> addToFavorites({
    required String customerId,
    required String itemType, // 'market' or 'product'
    required String itemId,
  }) async {
    try {
      // Check if already in favorites
      final exists = await isFavorite(
        customerId: customerId,
        itemType: itemType,
        itemId: itemId,
      );

      if (exists) return;

      final favorite = FavoriteModel(
        favoriteId: _firestore
            .collection('favorites')
            .doc()
            .id,
        customerId: customerId,
        itemType: itemType,
        itemId: itemId,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('favorites')
          .doc(favorite.favoriteId)
          .set(favorite.toMap());
    } catch (e) {
      throw Exception('فشل الإضافة للمفضلة: $e');
    }
  }

  // Remove from favorites
  Future<void> removeFromFavorites({
    required String customerId,
    required String itemType,
    required String itemId,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('favorites')
          .where('customerId', isEqualTo: customerId)
          .where('itemType', isEqualTo: itemType)
          .where('itemId', isEqualTo: itemId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        await _firestore
            .collection('favorites')
            .doc(snapshot.docs.first.id)
            .delete();
      }
    } catch (e) {
      throw Exception('فشل الحذف من المفضلة: $e');
    }
  }

  // Toggle favorite
  Future<bool> toggleFavorite({
    required String customerId,
    required String itemType,
    required String itemId,
  }) async {
    try {
      final exists = await isFavorite(
        customerId: customerId,
        itemType: itemType,
        itemId: itemId,
      );

      if (exists) {
        await removeFromFavorites(
          customerId: customerId,
          itemType: itemType,
          itemId: itemId,
        );
        return false;
      } else {
        await addToFavorites(
          customerId: customerId,
          itemType: itemType,
          itemId: itemId,
        );
        return true;
      }
    } catch (e) {
      throw Exception('فشل تبديل المفضلة: $e');
    }
  }

  // Check if item is favorite
  Future<bool> isFavorite({
    required String customerId,
    required String itemType,
    required String itemId,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('favorites')
          .where('customerId', isEqualTo: customerId)
          .where('itemType', isEqualTo: itemType)
          .where('itemId', isEqualTo: itemId)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Get all customer favorites
  Future<List<FavoriteModel>> getCustomerFavorites(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('favorites')
          .where('customerId', isEqualTo: customerId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => FavoriteModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      throw Exception('فشل تحميل المفضلة: $e');
    }
  }

  // Get favorites stream
  Stream<List<FavoriteModel>> getCustomerFavoritesStream(String customerId) {
    return _firestore
        .collection('favorites')
        .where('customerId', isEqualTo: customerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs
            .map((doc) => FavoriteModel.fromSnapshot(doc))
            .toList());
  }

  // Get favorite markets
  Future<List<String>> getFavoriteMarketIds(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('favorites')
          .where('customerId', isEqualTo: customerId)
          .where('itemType', isEqualTo: 'market')
          .get();

      return snapshot.docs
          .map((doc) =>
      FavoriteModel
          .fromSnapshot(doc)
          .itemId)
          .toList();
    } catch (e) {
      throw Exception('فشل تحميل المتاجر المفضلة: $e');
    }
  }

  // Get favorite products
  Future<List<String>> getFavoriteProductIds(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('favorites')
          .where('customerId', isEqualTo: customerId)
          .where('itemType', isEqualTo: 'product')
          .get();

      return snapshot.docs
          .map((doc) =>
      FavoriteModel
          .fromSnapshot(doc)
          .itemId)
          .toList();
    } catch (e) {
      throw Exception('فشل تحميل المنتجات المفضلة: $e');
    }
  }

  // Get favorites count
  Future<int> getFavoritesCount(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('favorites')
          .where('customerId', isEqualTo: customerId)
          .get();

      return snapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  // Clear all favorites
  Future<void> clearAllFavorites(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('favorites')
          .where('customerId', isEqualTo: customerId)
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw Exception('فشل مسح المفضلة: $e');
    }
  }
}
