import 'package:feleife_app_project/models/market_model.dart';
import 'package:feleife_app_project/models/product_model.dart';

/// Model for search results containing both markets and products
class SearchResultModel {
  final List<MarketModel> markets;
  final List<ProductModel> products;
  final String query;
  final DateTime searchTime;

  SearchResultModel({
    required this.markets,
    required this.products,
    required this.query,
    required this.searchTime,
  });

  // Check if results are empty
  bool get isEmpty => markets.isEmpty && products.isEmpty;
  bool get isNotEmpty => !isEmpty;

  // Get total count
  int get totalCount => markets.length + products.length;

  // Get markets count
  int get marketsCount => markets.length;

  // Get products count
  int get productsCount => products.length;

  // CopyWith method
  SearchResultModel copyWith({
    List<MarketModel>? markets,
    List<ProductModel>? products,
    String? query,
    DateTime? searchTime,
  }) {
    return SearchResultModel(
      markets: markets ?? this.markets,
      products: products ?? this.products,
      query: query ?? this.query,
      searchTime: searchTime ?? this.searchTime,
    );
  }

  @override
  String toString() {
    return 'SearchResultModel(markets: ${markets.length}, products: ${products.length}, query: $query)';
  }
}

/// Filter options for search
class SearchFilter {
  final double? minPrice;
  final double? maxPrice;
  final double? minRating;
  final String? category;
  final bool? isAvailable;
  final String sortBy; // 'relevance', 'price_low', 'price_high', 'rating'

  SearchFilter({
    this.minPrice,
    this.maxPrice,
    this.minRating,
    this.category,
    this.isAvailable,
    this.sortBy = 'relevance',
  });

  // Check if any filter is active
  bool get hasActiveFilters =>
      minPrice != null ||
      maxPrice != null ||
      minRating != null ||
      category != null ||
      isAvailable != null;

  // Clear all filters
  SearchFilter clear() {
    return SearchFilter(sortBy: sortBy);
  }

  // CopyWith method
  SearchFilter copyWith({
    double? minPrice,
    double? maxPrice,
    double? minRating,
    String? category,
    bool? isAvailable,
    String? sortBy,
  }) {
    return SearchFilter(
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      minRating: minRating ?? this.minRating,
      category: category ?? this.category,
      isAvailable: isAvailable ?? this.isAvailable,
      sortBy: sortBy ?? this.sortBy,
    );
  }

  @override
  String toString() {
    return 'SearchFilter(minPrice: $minPrice, maxPrice: $maxPrice, minRating: $minRating, category: $category, isAvailable: $isAvailable, sortBy: $sortBy)';
  }
}
