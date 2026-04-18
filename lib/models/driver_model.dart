import 'package:cloud_firestore/cloud_firestore.dart';

class DriverModel {
  final String uid;
  final String userId; // Reference to users collection
  final String carModel;
  final String carColor;
  final String plateNumber;
  final String licenseNumber;
  final String? licenseFrontURL;
  final String? licenseBackURL;
  final String? carPhotoURL;
  final bool isVerified;
  final bool isAvailable;
  final double rating;
  final int totalDeliveries;
  final GeoPoint? currentLocation;
  final DateTime createdAt;

  DriverModel({
    required this.uid,
    required this.userId,
    required this.carModel,
    required this.carColor,
    required this.plateNumber,
    required this.licenseNumber,
    this.licenseFrontURL,
    this.licenseBackURL,
    this.carPhotoURL,
    this.isVerified = false,
    this.isAvailable = false,
    this.rating = 5.0,
    this.totalDeliveries = 0,
    this.currentLocation,
    required this.createdAt,
  });

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'userId': userId,
      'carModel': carModel,
      'carColor': carColor,
      'plateNumber': plateNumber,
      'licenseNumber': licenseNumber,
      'licenseFrontURL': licenseFrontURL,
      'licenseBackURL': licenseBackURL,
      'carPhotoURL': carPhotoURL,
      'isVerified': isVerified,
      'isAvailable': isAvailable,
      'rating': rating,
      'totalDeliveries': totalDeliveries,
      'currentLocation': currentLocation,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Map
  factory DriverModel.fromMap(Map<String, dynamic> map) {
    return DriverModel(
      uid: map['uid'] ?? '',
      userId: map['userId'] ?? '',
      carModel: map['carModel'] ?? '',
      carColor: map['carColor'] ?? '',
      plateNumber: map['plateNumber'] ?? '',
      licenseNumber: map['licenseNumber'] ?? '',
      licenseFrontURL: map['licenseFrontURL'],
      licenseBackURL: map['licenseBackURL'],
      carPhotoURL: map['carPhotoURL'],
      isVerified: map['isVerified'] ?? false,
      isAvailable: map['isAvailable'] ?? false,
      rating: (map['rating'] ?? 5.0).toDouble(),
      totalDeliveries: map['totalDeliveries'] ?? 0,
      currentLocation: map['currentLocation'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  // Create from DocumentSnapshot
  factory DriverModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return DriverModel.fromMap(data);
  }

  // Create from Firestore DocumentSnapshot
  factory DriverModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DriverModel.fromMap(data);
  }

  // Copy with
  DriverModel copyWith({
    String? uid,
    String? userId,
    String? carModel,
    String? carColor,
    String? plateNumber,
    String? licenseNumber,
    String? licenseFrontURL,
    String? licenseBackURL,
    String? carPhotoURL,
    bool? isVerified,
    bool? isAvailable,
    double? rating,
    int? totalDeliveries,
    GeoPoint? currentLocation,
    DateTime? createdAt,
  }) {
    return DriverModel(
      uid: uid ?? this.uid,
      userId: userId ?? this.userId,
      carModel: carModel ?? this.carModel,
      carColor: carColor ?? this.carColor,
      plateNumber: plateNumber ?? this.plateNumber,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseFrontURL: licenseFrontURL ?? this.licenseFrontURL,
      licenseBackURL: licenseBackURL ?? this.licenseBackURL,
      carPhotoURL: carPhotoURL ?? this.carPhotoURL,
      isVerified: isVerified ?? this.isVerified,
      isAvailable: isAvailable ?? this.isAvailable,
      rating: rating ?? this.rating,
      totalDeliveries: totalDeliveries ?? this.totalDeliveries,
      currentLocation: currentLocation ?? this.currentLocation,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
