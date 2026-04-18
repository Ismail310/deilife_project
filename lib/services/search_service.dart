import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/search_history_model.dart';
import '../models/search_result_model.dart';
import '../models/market_model.dart';
import '../models/product_model.dart';

/// Service for handling search functionality
class SearchService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  // ==================== SEARCH OPERATIONS ====================

  /// Search for markets and products globally
  Future<SearchResultModel> globalSearch(
    String query, {
    SearchFilter? filter,
  }) async {
    try {
      if (query.trim().isEmpty) {
        return SearchResultModel(
          markets: [],
          products: [],
          query: query,
          searchTime: DateTime.now(),
        );
      }

      final lowerQuery = query.toLowerCase().trim();

      // Search markets
      final marketsSnapshot = await _firestore
          .collection('markets')
          .where('isVerified', isEqualTo: true)
          .get();

      List<MarketModel> markets = marketsSnapshot.docs
          .map((doc) => MarketModel.fromSnapshot(doc))
          .where((market) {
        // Text search
        final matchesQuery = market.name.toLowerCase().contains(lowerQuery) ||
            market.category.toLowerCase().contains(lowerQuery) ||
            (market.description?.toLowerCase().contains(lowerQuery) ?? false);

        if (!matchesQuery) return false;

        // Apply filters
        if (filter != null) {
          if (filter.minRating != null && market.rating < filter.minRating!) {
            return false;
          }
          if (filter.category != null &&
              filter.category!.isNotEmpty &&
              market.category != filter.category) {
            return false;
          }
        }

        return true;
      }).toList();

      // Search products
      final productsSnapshot = await _firestore
          .collection('products')
          .where('isAvailable', isEqualTo: true)
          .get();

      List<ProductModel> products = productsSnapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .where((product) {
        // Text search
        final matchesQuery = product.name.toLowerCase().contains(lowerQuery) ||
            product.category.toLowerCase().contains(lowerQuery) ||
            (product.description?.toLowerCase().contains(lowerQuery) ?? false);

        if (!matchesQuery) return false;

        // Apply filters
        if (filter != null) {
          if (filter.minPrice != null && product.finalPrice < filter.minPrice!) {
            return false;
          }
          if (filter.maxPrice != null && product.finalPrice > filter.maxPrice!) {
            return false;
          }
          if (filter.category != null &&
              filter.category!.isNotEmpty &&
              product.category != filter.category) {
            return false;
          }
          if (filter.isAvailable != null && product.isAvailable != filter.isAvailable) {
            return false;
          }
        }

        return true;
      }).toList();

      // Apply sorting
      if (filter != null) {
        markets = _sortMarkets(markets, filter.sortBy);
        products = _sortProducts(products, filter.sortBy);
      }

      return SearchResultModel(
        markets: markets,
        products: products,
        query: query,
        searchTime: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to search: $e');
    }
  }

  /// Search products within a specific market
  Future<List<ProductModel>> searchInMarket(
    String marketId,
    String query, {
    SearchFilter? filter,
  }) async {
    try {
      if (query.trim().isEmpty) {
        return [];
      }

      final lowerQuery = query.toLowerCase().trim();

      final productsSnapshot = await _firestore
          .collection('products')
          .where('marketId', isEqualTo: marketId)
          .where('isAvailable', isEqualTo: true)
          .get();

      List<ProductModel> products = productsSnapshot.docs
          .map((doc) => ProductModel.fromSnapshot(doc))
          .where((product) {
        // Text search
        final matchesQuery = product.name.toLowerCase().contains(lowerQuery) ||
            product.category.toLowerCase().contains(lowerQuery) ||
            (product.description?.toLowerCase().contains(lowerQuery) ?? false);

        if (!matchesQuery) return false;

        // Apply filters
        if (filter != null) {
          if (filter.minPrice != null && product.finalPrice < filter.minPrice!) {
            return false;
          }
          if (filter.maxPrice != null && product.finalPrice > filter.maxPrice!) {
            return false;
          }
          if (filter.category != null &&
              filter.category!.isNotEmpty &&
              product.category != filter.category) {
            return false;
          }
        }

        return true;
      }).toList();

      // Apply sorting
      if (filter != null) {
        products = _sortProducts(products, filter.sortBy);
      }

      return products;
    } catch (e) {
      throw Exception('Failed to search in market: $e');
    }
  }

  // ==================== SEARCH HISTORY ====================

  /// Save search to history
  Future<void> saveSearchHistory(
    String customerId,
    String query,
    String type,
  ) async {
    try {
      if (query.trim().isEmpty) return;

      // Check if this exact search already exists recently (last 24 hours)
      final recentSearch = await _firestore
          .collection('search_history')
          .where('customerId', isEqualTo: customerId)
          .where('query', isEqualTo: query.trim())
          .where('type', isEqualTo: type)
          .where('timestamp',
              isGreaterThan: Timestamp.fromDate(
                  DateTime.now().subtract(const Duration(hours: 24))))
          .limit(1)
          .get();

      // If found, update timestamp instead of creating new
      if (recentSearch.docs.isNotEmpty) {
        await recentSearch.docs.first.reference.update({
          'timestamp': Timestamp.now(),
        });
        return;
      }

      // Create new search history
      final searchHistory = SearchHistoryModel(
        searchId: _uuid.v4(),
        customerId: customerId,
        query: query.trim(),
        type: type,
        timestamp: DateTime.now(),
      );

      await _firestore
          .collection('search_history')
          .doc(searchHistory.searchId)
          .set(searchHistory.toMap());
    } catch (e) {
      // Don't throw error for history save failures
      print('Failed to save search history: $e');
    }
  }

  /// Get search history for customer
  Future<List<SearchHistoryModel>> getSearchHistory(
    String customerId, {
    int limit = 10,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('search_history')
          .where('customerId', isEqualTo: customerId)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => SearchHistoryModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get search history: $e');
    }
  }

  /// Get search suggestions based on history
  Future<List<String>> getSearchSuggestions(
    String customerId,
    String query, {
    int limit = 5,
  }) async {
    try {
      if (query.trim().isEmpty) {
        // Return recent searches
        final history = await getSearchHistory(customerId, limit: limit);
        return history.map((h) => h.query).toList();
      }

      final lowerQuery = query.toLowerCase().trim();

      // Get history that matches the query
      final history = await getSearchHistory(customerId, limit: 20);

      final suggestions = history
          .where((h) => h.query.toLowerCase().contains(lowerQuery))
          .map((h) => h.query)
          .toSet() // Remove duplicates
          .take(limit)
          .toList();

      return suggestions;
    } catch (e) {
      return [];
    }
  }

  /// Clear search history for customer
  Future<void> clearSearchHistory(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('search_history')
          .where('customerId', isEqualTo: customerId)
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to clear search history: $e');
    }
  }

  /// Delete specific search from history
  Future<void> deleteSearchHistory(String searchId) async {
    try {
      await _firestore.collection('search_history').doc(searchId).delete();
    } catch (e) {
      throw Exception('Failed to delete search history: $e');
    }
  }

  // ==================== HELPER METHODS ====================

  /// Sort markets based on criteria
  List<MarketModel> _sortMarkets(List<MarketModel> markets, String sortBy) {
    switch (sortBy) {
      case 'rating':
        markets.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'name':
        markets.sort((a, b) => a.name.compareTo(b.name));
        break;
      default:
        // Keep relevance order (as returned from search)
        break;
    }
    return markets;
  }

  /// Sort products based on criteria
  List<ProductModel> _sortProducts(List<ProductModel> products, String sortBy) {
    switch (sortBy) {
      case 'price_low':
        products.sort((a, b) => a.finalPrice.compareTo(b.finalPrice));
        break;
      case 'price_high':
        products.sort((a, b) => b.finalPrice.compareTo(a.finalPrice));
        break;
      case 'name':
        products.sort((a, b) => a.name.compareTo(b.name));
        break;
      default:
        // Keep relevance order (as returned from search)
        break;
    }
    return products;
  }

  /// Get popular searches (most searched queries)
  Future<List<String>> getPopularSearches({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection('search_history')
          .orderBy('timestamp', descending: true)
          .limit(100)
          .get();

      // Count query frequencies
      final Map<String, int> queryCount = {};
      for (var doc in snapshot.docs) {
        final query = doc.data()['query'] as String;
        queryCount[query] = (queryCount[query] ?? 0) + 1;
      }

      // Sort by frequency
      final sortedQueries = queryCount.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      return sortedQueries.take(limit).map((e) => e.key).toList();
    } catch (e) {
      return [];
    }
  }
}
