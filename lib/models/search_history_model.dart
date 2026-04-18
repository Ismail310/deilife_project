import 'package:cloud_firestore/cloud_firestore.dart';

/// Model for storing user search history
class SearchHistoryModel {
  final String searchId;
  final String customerId;
  final String query;
  final String type; // 'market' or 'product' or 'all'
  final DateTime timestamp;

  SearchHistoryModel({
    required this.searchId,
    required this.customerId,
    required this.query,
    required this.type,
    required this.timestamp,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'searchId': searchId,
      'customerId': customerId,
      'query': query,
      'type': type,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  // Create from Firestore DocumentSnapshot
  factory SearchHistoryModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SearchHistoryModel(
      searchId: doc.id,
      customerId: data['customerId'] ?? '',
      query: data['query'] ?? '',
      type: data['type'] ?? 'all',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  // Create from Map
  factory SearchHistoryModel.fromMap(Map<String, dynamic> map) {
    return SearchHistoryModel(
      searchId: map['searchId'] ?? '',
      customerId: map['customerId'] ?? '',
      query: map['query'] ?? '',
      type: map['type'] ?? 'all',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
    );
  }

  // CopyWith method
  SearchHistoryModel copyWith({
    String? searchId,
    String? customerId,
    String? query,
    String? type,
    DateTime? timestamp,
  }) {
    return SearchHistoryModel(
      searchId: searchId ?? this.searchId,
      customerId: customerId ?? this.customerId,
      query: query ?? this.query,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  String toString() {
    return 'SearchHistoryModel(searchId: $searchId, customerId: $customerId, query: $query, type: $type, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchHistoryModel &&
        other.searchId == searchId &&
        other.customerId == customerId &&
        other.query == query &&
        other.type == type &&
        other.timestamp == timestamp;
  }

  @override
  int get hashCode {
    return searchId.hashCode ^
        customerId.hashCode ^
        query.hashCode ^
        type.hashCode ^
        timestamp.hashCode;
  }
}
