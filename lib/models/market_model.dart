import 'package:cloud_firestore/cloud_firestore.dart';

class MarketModel {
  final String uid;
  final String userId; // Reference to users collection
  final String name;
  final String category; // restaurant, home_cook, store
  final String description;
  final GeoPoint location;
  final String address;
  final String phone;
  final String? logoURL;
  final String? coverURL;
  final double rating;
  final bool isVerified;
  final bool isOpen;
  final Map<String, dynamic>? openingHours;
  final List<String> categories; // Product categories for this market
  final DateTime createdAt;

  MarketModel({
    required this.uid,
    required this.userId,
    required this.name,
    required this.category,
    required this.description,
    required this.location,
    required this.address,
    required this.phone,
    this.logoURL,
    this.coverURL,
    this.rating = 5.0,
    this.isVerified = false,
    this.isOpen = true,
    this.openingHours,
    this.categories = const [
      'وجبات رئيسية',
      'مقبلات',
      'مشروبات',
      'حلويات',
      'سلطات',
      'أخرى'
    ],
    required this.createdAt,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'userId': userId,
      'name': name,
      'category': category,
      'description': description,
      'location': location,
      'address': address,
      'phone': phone,
      'logoURL': logoURL,
      'coverURL': coverURL,
      'rating': rating,
      'isVerified': isVerified,
      'isOpen': isOpen,
      'openingHours': openingHours,
      'categories': categories,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Map
  factory MarketModel.fromMap(Map<String, dynamic> map) {
    return MarketModel(
      uid: map['uid'] ?? '',
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? 'store',
      description: map['description'] ?? '',
      location: map['location'] ?? const GeoPoint(0, 0),
      address: map['address'] ?? '',
      phone: map['phone'] ?? '',
      logoURL: map['logoURL'],
      coverURL: map['coverURL'],
      rating: (map['rating'] ?? 5.0).toDouble(),
      isVerified: map['isVerified'] ?? false,
      isOpen: map['isOpen'] ?? true,
      openingHours: map['openingHours'],
      categories: map['categories'] != null
          ? List<String>.from(map['categories'])
          : ['وجبات رئيسية', 'مقبلات', 'مشروبات', 'حلويات', 'سلطات', 'أخرى'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create from DocumentSnapshot
  factory MarketModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return MarketModel.fromMap(data);
  }

  // Create from Firestore DocumentSnapshot
  factory MarketModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MarketModel.fromMap(data);
  }

  // Copy with
  MarketModel copyWith({
    String? uid,
    String? userId,
    String? name,
    String? category,
    String? description,
    GeoPoint? location,
    String? address,
    String? phone,
    String? logoURL,
    String? coverURL,
    double? rating,
    bool? isVerified,
    bool? isOpen,
    Map<String, dynamic>? openingHours,
    List<String>? categories,
    DateTime? createdAt,
  }) {
    return MarketModel(
      uid: uid ?? this.uid,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      location: location ?? this.location,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      logoURL: logoURL ?? this.logoURL,
      coverURL: coverURL ?? this.coverURL,
      rating: rating ?? this.rating,
      isVerified: isVerified ?? this.isVerified,
      isOpen: isOpen ?? this.isOpen,
      openingHours: openingHours ?? this.openingHours,
      categories: categories ?? this.categories,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
