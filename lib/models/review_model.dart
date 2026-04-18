import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for customer reviews
class ReviewModel {
  final String reviewId;
  final String customerId;
  final String customerName;
  final String? customerPhotoURL;
  final String targetType; // 'market', 'product', 'order'
  final String targetId;
  final double rating; // 1-5
  final String comment;
  final String? orderId; // If reviewing from an order
  final bool isVerifiedPurchase;
  final int helpfulCount;
  final List<String> helpfulBy; // User IDs who marked as helpful
  final DateTime createdAt;
  final DateTime updatedAt;

  ReviewModel({
    required this.reviewId,
    required this.customerId,
    required this.customerName,
    this.customerPhotoURL,
    required this.targetType,
    required this.targetId,
    required this.rating,
    required this.comment,
    this.orderId,
    this.isVerifiedPurchase = false,
    this.helpfulCount = 0,
    this.helpfulBy = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'reviewId': reviewId,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhotoURL': customerPhotoURL,
      'targetType': targetType,
      'targetId': targetId,
      'rating': rating,
      'comment': comment,
      'orderId': orderId,
      'isVerifiedPurchase': isVerifiedPurchase,
      'helpfulCount': helpfulCount,
      'helpfulBy': helpfulBy,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  // Create from Firestore DocumentSnapshot
  factory ReviewModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReviewModel(
      reviewId: doc.id,
      customerId: data['customerId'] ?? '',
      customerName: data['customerName'] ?? 'Anonymous',
      customerPhotoURL: data['customerPhotoURL'],
      targetType: data['targetType'] ?? 'product',
      targetId: data['targetId'] ?? '',
      rating: (data['rating'] ?? 5.0).toDouble(),
      comment: data['comment'] ?? '',
      orderId: data['orderId'],
      isVerifiedPurchase: data['isVerifiedPurchase'] ?? false,
      helpfulCount: data['helpfulCount'] ?? 0,
      helpfulBy: List<String>.from(data['helpfulBy'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  // Create from Map
  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      reviewId: map['reviewId'] ?? '',
      customerId: map['customerId'] ?? '',
      customerName: map['customerName'] ?? 'Anonymous',
      customerPhotoURL: map['customerPhotoURL'],
      targetType: map['targetType'] ?? 'product',
      targetId: map['targetId'] ?? '',
      rating: (map['rating'] ?? 5.0).toDouble(),
      comment: map['comment'] ?? '',
      orderId: map['orderId'],
      isVerifiedPurchase: map['isVerifiedPurchase'] ?? false,
      helpfulCount: map['helpfulCount'] ?? 0,
      helpfulBy: List<String>.from(map['helpfulBy'] ?? []),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  // CopyWith method
  ReviewModel copyWith({
    String? reviewId,
    String? customerId,
    String? customerName,
    String? customerPhotoURL,
    String? targetType,
    String? targetId,
    double? rating,
    String? comment,
    String? orderId,
    bool? isVerifiedPurchase,
    int? helpfulCount,
    List<String>? helpfulBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReviewModel(
      reviewId: reviewId ?? this.reviewId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhotoURL: customerPhotoURL ?? this.customerPhotoURL,
      targetType: targetType ?? this.targetType,
      targetId: targetId ?? this.targetId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      orderId: orderId ?? this.orderId,
      isVerifiedPurchase: isVerifiedPurchase ?? this.isVerifiedPurchase,
      helpfulCount: helpfulCount ?? this.helpfulCount,
      helpfulBy: helpfulBy ?? this.helpfulBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper: Check if target is a market
  bool get isMarketReview => targetType == 'market';

  // Helper: Check if target is a product
  bool get isProductReview => targetType == 'product';

  // Helper: Check if target is an order
  bool get isOrderReview => targetType == 'order';

  // Helper: Get rating as integer (for star display)
  int get ratingInt => rating.round();

  // Helper: Format time ago
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor();
      return '$years ${years == 1 ? 'year' : 'years'} ago';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} ${difference.inDays == 1 ? 'day' : 'days'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ${difference.inHours == 1 ? 'hour' : 'hours'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ${difference.inMinutes == 1 ? 'minute' : 'minutes'} ago';
    } else {
      return 'Just now';
    }
  }

  @override
  String toString() {
    return 'ReviewModel(reviewId: $reviewId, targetType: $targetType, rating: $rating, comment: $comment)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReviewModel && other.reviewId == reviewId;
  }

  @override
  int get hashCode => reviewId.hashCode;
}
