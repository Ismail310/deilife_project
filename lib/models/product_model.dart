import 'package:cloud_firestore/cloud_firestore.dart';

enum ProductCategory {
  food, // أطعمة
  homemade, // أطعمة منزلية
  restaurant, // مطاعم
  cafe, // مقاهي
  desserts, // حلويات
  groceries, // بقالة
  household, // أدوات منزلية
  electronics, // إلكترونيات
  fashion, // ملابس
  beauty, // تجميل
  sports, // رياضة
  books, // كتب
  toys, // ألعاب
  other, // أخرى
}

class ProductModel {
  final String productId;
  final String marketId;
  final String marketName; // اسم المتجر (للعرض السريع)
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final int discountPercentage;
  final List<String> images;
  final String category;
  final int stock;
  final bool isAvailable;

  // Marketing flags
  final bool isFeatured; // مميز (مدفوع)
  final bool isBestSeller; // الأكثر مبيعاً
  final bool isNewArrival; // جديد
  final bool isTodayDeal; // عرض اليوم
  final DateTime? featuredUntil; // تاريخ انتهاء الإعلان
  final DateTime? dealEndsAt; // تاريخ انتهاء العرض

  // Stats
  final int salesCount; // عدد المبيعات
  final double rating; // التقييم
  final int reviewsCount; // عدد التقييمات
  final int viewsCount; // عدد المشاهدات

  // Metadata
  final DateTime createdAt;
  final DateTime? updatedAt;

  ProductModel({
    required this.productId,
    required this.marketId,
    required this.marketName,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    this.discountPercentage = 0,
    this.images = const [],
    required this.category,
    this.stock = 0,
    this.isAvailable = true,
    this.isFeatured = false,
    this.isBestSeller = false,
    this.isNewArrival = false,
    this.isTodayDeal = false,
    this.featuredUntil,
    this.dealEndsAt,
    this.salesCount = 0,
    this.rating = 0.0,
    this.reviewsCount = 0,
    this.viewsCount = 0,
    required this.createdAt,
    this.updatedAt,
  });

  // Calculate discount percentage
  int get calculatedDiscountPercentage {
    if (discountPrice != null && discountPrice! < price) {
      return (((price - discountPrice!) / price) * 100).round();
    }
    return discountPercentage;
  }

  // Get final price
  double get finalPrice => discountPrice ?? price;

  // Check if has discount
  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  // Check if in stock
  bool get inStock => stock > 0;

  // Check if featured is active
  bool get isFeaturedActive {
    if (!isFeatured) return false;
    if (featuredUntil == null) return true;
    return DateTime.now().isBefore(featuredUntil!);
  }

  // Check if deal is active
  bool get isDealActive {
    if (!isTodayDeal) return false;
    if (dealEndsAt == null) return true;
    return DateTime.now().isBefore(dealEndsAt!);
  }

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'marketId': marketId,
      'marketName': marketName,
      'name': name,
      'description': description,
      'price': price,
      'discountPrice': discountPrice,
      'discountPercentage': discountPercentage,
      'images': images,
      'category': category,
      'stock': stock,
      'isAvailable': isAvailable,
      'isFeatured': isFeatured,
      'isBestSeller': isBestSeller,
      'isNewArrival': isNewArrival,
      'isTodayDeal': isTodayDeal,
      'featuredUntil': featuredUntil != null
          ? Timestamp.fromDate(featuredUntil!)
          : null,
      'dealEndsAt': dealEndsAt != null ? Timestamp.fromDate(dealEndsAt!) : null,
      'salesCount': salesCount,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'viewsCount': viewsCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  // Create from Map
  factory ProductModel.fromMap(Map<String, dynamic> map) {
    // Helper function to parse date from String or Timestamp
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is Timestamp) return value.toDate();
      if (value is String) {
        try {
          return DateTime.parse(value);
        } catch (e) {
          return null;
        }
      }
      return null;
    }

    return ProductModel(
      productId: map['productId'] ?? '',
      marketId: map['marketId'] ?? '',
      marketName: map['marketName'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      discountPrice: map['discountPrice'] != null
          ? (map['discountPrice'] as num).toDouble()
          : null,
      discountPercentage: map['discountPercentage'] ?? 0,
      images: map['images'] != null ? List<String>.from(map['images']) : [],
      category: map['category'] ?? 'other',
      stock: map['stock'] ?? 0,
      isAvailable: map['isAvailable'] ?? true,
      isFeatured: map['isFeatured'] ?? false,
      isBestSeller: map['isBestSeller'] ?? false,
      isNewArrival: map['isNewArrival'] ?? false,
      isTodayDeal: map['isTodayDeal'] ?? false,
      featuredUntil: parseDate(map['featuredUntil']),
      dealEndsAt: parseDate(map['dealEndsAt']),
      salesCount: map['salesCount'] ?? 0,
      rating: (map['rating'] ?? 0).toDouble(),
      reviewsCount: map['reviewsCount'] ?? 0,
      viewsCount: map['viewsCount'] ?? 0,
      createdAt: parseDate(map['createdAt']) ?? DateTime.now(),
      updatedAt: parseDate(map['updatedAt']),
    );
  }

  // Create from Firestore DocumentSnapshot
  factory ProductModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return ProductModel.fromMap(data);
  }

  // Create from Firestore DocumentSnapshot
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductModel.fromMap(data);
  }

  // Copy with
  ProductModel copyWith({
    String? productId,
    String? marketId,
    String? marketName,
    String? name,
    String? description,
    double? price,
    double? discountPrice,
    int? discountPercentage,
    List<String>? images,
    String? category,
    int? stock,
    bool? isAvailable,
    bool? isFeatured,
    bool? isBestSeller,
    bool? isNewArrival,
    bool? isTodayDeal,
    DateTime? featuredUntil,
    DateTime? dealEndsAt,
    int? salesCount,
    double? rating,
    int? reviewsCount,
    int? viewsCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      productId: productId ?? this.productId,
      marketId: marketId ?? this.marketId,
      marketName: marketName ?? this.marketName,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      images: images ?? this.images,
      category: category ?? this.category,
      stock: stock ?? this.stock,
      isAvailable: isAvailable ?? this.isAvailable,
      isFeatured: isFeatured ?? this.isFeatured,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      isNewArrival: isNewArrival ?? this.isNewArrival,
      isTodayDeal: isTodayDeal ?? this.isTodayDeal,
      featuredUntil: featuredUntil ?? this.featuredUntil,
      dealEndsAt: dealEndsAt ?? this.dealEndsAt,
      salesCount: salesCount ?? this.salesCount,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      viewsCount: viewsCount ?? this.viewsCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
