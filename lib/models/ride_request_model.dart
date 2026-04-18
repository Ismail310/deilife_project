import 'package:cloud_firestore/cloud_firestore.dart';

/// نموذج طلب نقل شخص (Ride Request)
/// يستخدم لطلبات نقل الركاب من مكان لآخر (مثل Uber)
class RideRequestModel {
  final String rideId;
  final String customerId;
  final String? driverId;
  final GeoPoint? pickupLocation;
  final GeoPoint? destinationLocation;
  final String pickupAddress;
  final String destinationAddress;
  final double estimatedPrice;
  final double? finalPrice;
  final double distance; // بالكيلومترات
  final int estimatedDuration; // بالدقائق
  final String status; // pending, accepted, in_progress, completed, cancelled
  final String paymentMethod;
  final String paymentStatus;
  final String? customerNotes;
  final DateTime createdAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  RideRequestModel({
    required this.rideId,
    required this.customerId,
    this.driverId,
    required this.pickupLocation,
    required this.destinationLocation,
    required this.pickupAddress,
    required this.destinationAddress,
    required this.estimatedPrice,
    this.finalPrice,
    required this.distance,
    required this.estimatedDuration,
    this.status = 'pending',
    this.paymentMethod = 'cash',
    this.paymentStatus = 'pending',
    this.customerNotes,
    required this.createdAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'rideId': rideId,
      'customerId': customerId,
      'driverId': driverId,
      'pickupLocation': pickupLocation,
      'destinationLocation': destinationLocation,
      'pickupAddress': pickupAddress,
      'destinationAddress': destinationAddress,
      'estimatedPrice': estimatedPrice,
      'finalPrice': finalPrice,
      'distance': distance,
      'estimatedDuration': estimatedDuration,
      'status': status,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'customerNotes': customerNotes,
      'createdAt': Timestamp.fromDate(createdAt),
      'acceptedAt': acceptedAt != null ? Timestamp.fromDate(acceptedAt!) : null,
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'completedAt':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    };
  }

  factory RideRequestModel.fromMap(Map<String, dynamic> map) {
    return RideRequestModel(
      rideId: map['rideId'] ?? '',
      customerId: map['customerId'] ?? '',
      driverId: map['driverId'],
      pickupLocation: map['pickupLocation'],
      destinationLocation: map['destinationLocation'],
      pickupAddress: map['pickupAddress'] ?? '',
      destinationAddress: map['destinationAddress'] ?? '',
      estimatedPrice: (map['estimatedPrice'] ?? 0.0).toDouble(),
      finalPrice: map['finalPrice']?.toDouble(),
      distance: (map['distance'] ?? 0.0).toDouble(),
      estimatedDuration: map['estimatedDuration'] ?? 0,
      status: map['status'] ?? 'pending',
      paymentMethod: map['paymentMethod'] ?? 'cash',
      paymentStatus: map['paymentStatus'] ?? 'pending',
      customerNotes: map['customerNotes'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      acceptedAt: (map['acceptedAt'] as Timestamp?)?.toDate(),
      startedAt: (map['startedAt'] as Timestamp?)?.toDate(),
      completedAt: (map['completedAt'] as Timestamp?)?.toDate(),
    );
  }

  factory RideRequestModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return RideRequestModel.fromMap(data);
  }

  RideRequestModel copyWith({
    String? rideId,
    String? customerId,
    String? driverId,
    GeoPoint? pickupLocation,
    GeoPoint? destinationLocation,
    String? pickupAddress,
    String? destinationAddress,
    double? estimatedPrice,
    double? finalPrice,
    double? distance,
    int? estimatedDuration,
    String? status,
    String? paymentMethod,
    String? paymentStatus,
    String? customerNotes,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? startedAt,
    DateTime? completedAt,
  }) {
    return RideRequestModel(
      rideId: rideId ?? this.rideId,
      customerId: customerId ?? this.customerId,
      driverId: driverId ?? this.driverId,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      destinationLocation: destinationLocation ?? this.destinationLocation,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      finalPrice: finalPrice ?? this.finalPrice,
      distance: distance ?? this.distance,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      customerNotes: customerNotes ?? this.customerNotes,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  // Helper methods
  bool get isPending => status == 'pending';
  bool get isAccepted => status == 'accepted';
  bool get isInProgress => status == 'in_progress';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get isActive => !isCompleted && !isCancelled;
}
