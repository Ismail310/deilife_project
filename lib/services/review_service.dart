import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/review_model.dart';
import '../models/rating_model.dart';

/// Service for handling reviews and ratings
class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  // ==================== REVIEW OPERATIONS ====================

  /// Create a new review
  Future<void> createReview({
    required String customerId,
    required String customerName,
    String? customerPhotoURL,
    required String targetType,
    required String targetId,
    required double rating,
    required String comment,
    String? orderId,
    bool isVerifiedPurchase = false,
  }) async {
    try {
      // Check if user already reviewed this target
      final existingReview = await _firestore
          .collection('reviews')
          .where('customerId', isEqualTo: customerId)
          .where('targetId', isEqualTo: targetId)
          .limit(1)
          .get();

      if (existingReview.docs.isNotEmpty) {
        throw Exception('You have already reviewed this item');
      }

      final review = ReviewModel(
        reviewId: _uuid.v4(),
        customerId: customerId,
        customerName: customerName,
        customerPhotoURL: customerPhotoURL,
        targetType: targetType,
        targetId: targetId,
        rating: rating,
        comment: comment,
        orderId: orderId,
        isVerifiedPurchase: isVerifiedPurchase,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore.collection('reviews').doc(review.reviewId).set(review.toMap());

      // Update aggregated ratings
      await _updateAggregatedRating(targetId, targetType);
    } catch (e) {
      throw Exception('Failed to create review: $e');
    }
  }

  /// Update an existing review
  Future<void> updateReview({
    required String reviewId,
    required double rating,
    required String comment,
  }) async {
    try {
      final reviewDoc = await _firestore.collection('reviews').doc(reviewId).get();
      
      if (!reviewDoc.exists) {
        throw Exception('Review not found');
      }

      final review = ReviewModel.fromSnapshot(reviewDoc);

      await _firestore.collection('reviews').doc(reviewId).update({
        'rating': rating,
        'comment': comment,
        'updatedAt': Timestamp.now(),
      });

      // Update aggregated ratings
      await _updateAggregatedRating(review.targetId, review.targetType);
    } catch (e) {
      throw Exception('Failed to update review: $e');
    }
  }

  /// Delete a review
  Future<void> deleteReview(String reviewId) async {
    try {
      final reviewDoc = await _firestore.collection('reviews').doc(reviewId).get();
      
      if (!reviewDoc.exists) {
        throw Exception('Review not found');
      }

      final review = ReviewModel.fromSnapshot(reviewDoc);

      await _firestore.collection('reviews').doc(reviewId).delete();

      // Update aggregated ratings
      await _updateAggregatedRating(review.targetId, review.targetType);
    } catch (e) {
      throw Exception('Failed to delete review: $e');
    }
  }

  /// Get reviews for a target (market/product)
  Future<List<ReviewModel>> getReviews({
    required String targetId,
    String? sortBy = 'recent', // 'recent', 'helpful', 'rating_high', 'rating_low'
    int? minRating,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore
          .collection('reviews')
          .where('targetId', isEqualTo: targetId);

      // Filter by minimum rating
      if (minRating != null) {
        query = query.where('rating', isGreaterThanOrEqualTo: minRating.toDouble());
      }

      // Sort
      switch (sortBy) {
        case 'helpful':
          query = query.orderBy('helpfulCount', descending: true);
          break;
        case 'rating_high':
          query = query.orderBy('rating', descending: true);
          break;
        case 'rating_low':
          query = query.orderBy('rating', descending: false);
          break;
        default: // 'recent'
          query = query.orderBy('createdAt', descending: true);
      }

      query = query.limit(limit);

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => ReviewModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get reviews: $e');
    }
  }

  /// Get reviews stream for real-time updates
  Stream<List<ReviewModel>> getReviewsStream({
    required String targetId,
    int limit = 20,
  }) {
    return _firestore
        .collection('reviews')
        .where('targetId', isEqualTo: targetId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ReviewModel.fromSnapshot(doc)).toList());
  }

  /// Get customer's reviews
  Future<List<ReviewModel>> getCustomerReviews(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('customerId', isEqualTo: customerId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => ReviewModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get customer reviews: $e');
    }
  }

  /// Check if customer has reviewed a target
  Future<bool> hasReviewed({
    required String customerId,
    required String targetId,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('customerId', isEqualTo: customerId)
          .where('targetId', isEqualTo: targetId)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Get customer's review for a target
  Future<ReviewModel?> getCustomerReview({
    required String customerId,
    required String targetId,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('customerId', isEqualTo: customerId)
          .where('targetId', isEqualTo: targetId)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      return ReviewModel.fromSnapshot(snapshot.docs.first);
    } catch (e) {
      return null;
    }
  }

  /// Mark review as helpful
  Future<void> markAsHelpful(String reviewId, String userId) async {
    try {
      final reviewDoc = await _firestore.collection('reviews').doc(reviewId).get();
      
      if (!reviewDoc.exists) {
        throw Exception('Review not found');
      }

      final review = ReviewModel.fromSnapshot(reviewDoc);

      // Check if user already marked as helpful
      if (review.helpfulBy.contains(userId)) {
        // Remove helpful
        await _firestore.collection('reviews').doc(reviewId).update({
          'helpfulBy': FieldValue.arrayRemove([userId]),
          'helpfulCount': FieldValue.increment(-1),
        });
      } else {
        // Add helpful
        await _firestore.collection('reviews').doc(reviewId).update({
          'helpfulBy': FieldValue.arrayUnion([userId]),
          'helpfulCount': FieldValue.increment(1),
        });
      }
    } catch (e) {
      throw Exception('Failed to mark as helpful: $e');
    }
  }

  // ==================== RATING OPERATIONS ====================

  /// Get aggregated rating for a target
  Future<RatingModel> getRating(String targetId, String targetType) async {
    try {
      final doc = await _firestore.collection('ratings').doc(targetId).get();

      if (!doc.exists) {
        return RatingModel.empty(targetId, targetType);
      }

      return RatingModel.fromSnapshot(doc);
    } catch (e) {
      return RatingModel.empty(targetId, targetType);
    }
  }

  /// Get rating stream for real-time updates
  Stream<RatingModel> getRatingStream(String targetId, String targetType) {
    return _firestore
        .collection('ratings')
        .doc(targetId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) {
        return RatingModel.empty(targetId, targetType);
      }
      return RatingModel.fromSnapshot(doc);
    });
  }

  /// Update aggregated rating (called internally after review changes)
  Future<void> _updateAggregatedRating(String targetId, String targetType) async {
    try {
      // Get all reviews for this target
      final snapshot = await _firestore
          .collection('reviews')
          .where('targetId', isEqualTo: targetId)
          .get();

      if (snapshot.docs.isEmpty) {
        // No reviews, delete rating doc
        await _firestore.collection('ratings').doc(targetId).delete();
        return;
      }

      final reviews = snapshot.docs.map((doc) => ReviewModel.fromSnapshot(doc)).toList();

      // Calculate average rating
      final totalRating = reviews.fold<double>(0, (sum, review) => sum + review.rating);
      final averageRating = totalRating / reviews.length;

      // Calculate distribution
      final distribution = <int, int>{5: 0, 4: 0, 3: 0, 2: 0, 1: 0};
      for (var review in reviews) {
        final stars = review.ratingInt;
        distribution[stars] = (distribution[stars] ?? 0) + 1;
      }

      final rating = RatingModel(
        targetId: targetId,
        targetType: targetType,
        averageRating: averageRating,
        totalRatings: reviews.length,
        ratingDistribution: distribution,
        lastUpdated: DateTime.now(),
      );

      await _firestore.collection('ratings').doc(targetId).set(rating.toMap());
    } catch (e) {
      print('Failed to update aggregated rating: $e');
    }
  }

  /// Get review count for a target
  Future<int> getReviewCount(String targetId) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('targetId', isEqualTo: targetId)
          .count()
          .get();

      return snapshot.count ?? 0;
    } catch (e) {
      return 0;
    }
  }
}
