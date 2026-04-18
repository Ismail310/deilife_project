import 'package:cloud_firestore/cloud_firestore.dart';

class FavoriteModel {
  final String favoriteId;
  final String customerId;
  final String itemType; // 'market' or 'product'
  final String itemId;
  final DateTime createdAt;

  FavoriteModel({
    required this.favoriteId,
    required this.customerId,
    required this.itemType,
    required this.itemId,
    required this.createdAt,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'favoriteId': favoriteId,
      'customerId': customerId,
      'itemType': itemType,
      'itemId': itemId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Map
  factory FavoriteModel.fromMap(Map<String, dynamic> map) {
    return FavoriteModel(
      favoriteId: map['favoriteId'] ?? '',
      customerId: map['customerId'] ?? '',
      itemType: map['itemType'] ?? 'product',
      itemId: map['itemId'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create from DocumentSnapshot
  factory FavoriteModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return FavoriteModel.fromMap(data);
  }

  // Copy with
  FavoriteModel copyWith({
    String? favoriteId,
    String? customerId,
    String? itemType,
    String? itemId,
    DateTime? createdAt,
  }) {
    return FavoriteModel(
      favoriteId: favoriteId ?? this.favoriteId,
      customerId: customerId ?? this.customerId,
      itemType: itemType ?? this.itemType,
      itemId: itemId ?? this.itemId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Helper methods
  bool get isMarket => itemType == 'market';

  bool get isProduct => itemType == 'product';

  @override
  String toString() {
    return 'FavoriteModel(favoriteId: $favoriteId, itemType: $itemType, itemId: $itemId)';
  }
}
