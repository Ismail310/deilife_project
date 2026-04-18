import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for aggregated ratings
class RatingModel {
  final String targetId;
  final String targetType; // 'market' or 'product'
  final double averageRating;
  final int totalRatings;
  final Map<int, int> ratingDistribution; // {5: 100, 4: 50, 3: 20, 2: 10, 1: 5}
  final DateTime lastUpdated;

  RatingModel({
    required this.targetId,
    required this.targetType,
    required this.averageRating,
    required this.totalRatings,
    required this.ratingDistribution,
    required this.lastUpdated,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'targetId': targetId,
      'targetType': targetType,
      'averageRating': averageRating,
      'totalRatings': totalRatings,
      'ratingDistribution': ratingDistribution,
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }

  // Create from Firestore DocumentSnapshot
  factory RatingModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RatingModel(
      targetId: doc.id,
      targetType: data['targetType'] ?? 'product',
      averageRating: (data['averageRating'] ?? 0.0).toDouble(),
      totalRatings: data['totalRatings'] ?? 0,
      ratingDistribution: Map<int, int>.from(data['ratingDistribution'] ?? {}),
      lastUpdated: (data['lastUpdated'] as Timestamp).toDate(),
    );
  }

  // Create from Map
  factory RatingModel.fromMap(Map<String, dynamic> map) {
    return RatingModel(
      targetId: map['targetId'] ?? '',
      targetType: map['targetType'] ?? 'product',
      averageRating: (map['averageRating'] ?? 0.0).toDouble(),
      totalRatings: map['totalRatings'] ?? 0,
      ratingDistribution: Map<int, int>.from(map['ratingDistribution'] ?? {}),
      lastUpdated: (map['lastUpdated'] as Timestamp).toDate(),
    );
  }

  // CopyWith method
  RatingModel copyWith({
    String? targetId,
    String? targetType,
    double? averageRating,
    int? totalRatings,
    Map<int, int>? ratingDistribution,
    DateTime? lastUpdated,
  }) {
    return RatingModel(
      targetId: targetId ?? this.targetId,
      targetType: targetType ?? this.targetType,
      averageRating: averageRating ?? this.averageRating,
      totalRatings: totalRatings ?? this.totalRatings,
      ratingDistribution: ratingDistribution ?? this.ratingDistribution,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  // Helper: Get rating as integer
  int get averageRatingInt => averageRating.round();

  // Helper: Get percentage for a specific star rating
  double getPercentage(int stars) {
    if (totalRatings == 0) return 0.0;
    final count = ratingDistribution[stars] ?? 0;
    return (count / totalRatings) * 100;
  }

  // Helper: Get count for a specific star rating
  int getCount(int stars) {
    return ratingDistribution[stars] ?? 0;
  }

  // Helper: Check if has ratings
  bool get hasRatings => totalRatings > 0;

  // Helper: Format average rating (e.g., "4.5")
  String get formattedRating => averageRating.toStringAsFixed(1);

  // Helper: Get rating quality text
  String get qualityText {
    if (averageRating >= 4.5) return 'Excellent';
    if (averageRating >= 4.0) return 'Very Good';
    if (averageRating >= 3.0) return 'Good';
    if (averageRating >= 2.0) return 'Fair';
    return 'Poor';
  }

  // Create empty rating
  factory RatingModel.empty(String targetId, String targetType) {
    return RatingModel(
      targetId: targetId,
      targetType: targetType,
      averageRating: 0.0,
      totalRatings: 0,
      ratingDistribution: {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
      lastUpdated: DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'RatingModel(targetId: $targetId, averageRating: $averageRating, totalRatings: $totalRatings)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RatingModel && other.targetId == targetId;
  }

  @override
  int get hashCode => targetId.hashCode;
}
