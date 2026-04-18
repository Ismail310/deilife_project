import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum RideStatus {
  requested,
  accepted,
  pickingUp,
  inProgress,
  completed,
  cancelled,
}

enum PaymentMethod {
  wallet,
  cash,
  card,
}

class RideModel {
  final String rideId;
  final String customerId;
  final String? driverId;
  final RideStatus status;
  final LatLng pickupLocation;
  final LatLng dropoffLocation;
  final String pickupAddress;
  final String dropoffAddress;
  final double distance; // in km
  final double estimatedFare;
  final double finalFare;
  final DateTime requestedAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? cancellationReason;
  final PaymentMethod paymentMethod;
  final bool isPaid;

  RideModel({
    required this.rideId,
    required this.customerId,
    this.driverId,
    required this.status,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.pickupAddress,
    required this.dropoffAddress,
    required this.distance,
    required this.estimatedFare,
    required this.finalFare,
    required this.requestedAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    this.cancellationReason,
    required this.paymentMethod,
    this.isPaid = false,
  });

  // Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'rideId': rideId,
      'customerId': customerId,
      'driverId': driverId,
      'status': status.name,
      'pickupLocation': GeoPoint(pickupLocation.latitude, pickupLocation.longitude),
      'dropoffLocation': GeoPoint(dropoffLocation.latitude, dropoffLocation.longitude),
      'pickupAddress': pickupAddress,
      'dropoffAddress': dropoffAddress,
      'distance': distance,
      'estimatedFare': estimatedFare,
      'finalFare': finalFare,
      'requestedAt': Timestamp.fromDate(requestedAt),
      'acceptedAt': acceptedAt != null ? Timestamp.fromDate(acceptedAt!) : null,
      'startedAt': startedAt != null ? Timestamp.fromDate(startedAt!) : null,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'cancellationReason': cancellationReason,
      'paymentMethod': paymentMethod.name,
      'isPaid': isPaid,
    };
  }

  // Create from Firestore snapshot
  factory RideModel.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final pickupGeo = data['pickupLocation'] as GeoPoint;
    final dropoffGeo = data['dropoffLocation'] as GeoPoint;

    return RideModel(
      rideId: doc.id,
      customerId: data['customerId'] ?? '',
      driverId: data['driverId'],
      status: RideStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => RideStatus.requested,
      ),
      pickupLocation: LatLng(pickupGeo.latitude, pickupGeo.longitude),
      dropoffLocation: LatLng(dropoffGeo.latitude, dropoffGeo.longitude),
      pickupAddress: data['pickupAddress'] ?? '',
      dropoffAddress: data['dropoffAddress'] ?? '',
      distance: (data['distance'] ?? 0).toDouble(),
      estimatedFare: (data['estimatedFare'] ?? 0).toDouble(),
      finalFare: (data['finalFare'] ?? 0).toDouble(),
      requestedAt: (data['requestedAt'] as Timestamp).toDate(),
      acceptedAt: data['acceptedAt'] != null
          ? (data['acceptedAt'] as Timestamp).toDate()
          : null,
      startedAt: data['startedAt'] != null
          ? (data['startedAt'] as Timestamp).toDate()
          : null,
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      cancellationReason: data['cancellationReason'],
      paymentMethod: PaymentMethod.values.firstWhere(
        (e) => e.name == data['paymentMethod'],
        orElse: () => PaymentMethod.wallet,
      ),
      isPaid: data['isPaid'] ?? false,
    );
  }

  // Copy with method for updates
  RideModel copyWith({
    String? rideId,
    String? customerId,
    String? driverId,
    RideStatus? status,
    LatLng? pickupLocation,
    LatLng? dropoffLocation,
    String? pickupAddress,
    String? dropoffAddress,
    double? distance,
    double? estimatedFare,
    double? finalFare,
    DateTime? requestedAt,
    DateTime? acceptedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    String? cancellationReason,
    PaymentMethod? paymentMethod,
    bool? isPaid,
  }) {
    return RideModel(
      rideId: rideId ?? this.rideId,
      customerId: customerId ?? this.customerId,
      driverId: driverId ?? this.driverId,
      status: status ?? this.status,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      dropoffLocation: dropoffLocation ?? this.dropoffLocation,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      dropoffAddress: dropoffAddress ?? this.dropoffAddress,
      distance: distance ?? this.distance,
      estimatedFare: estimatedFare ?? this.estimatedFare,
      finalFare: finalFare ?? this.finalFare,
      requestedAt: requestedAt ?? this.requestedAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isPaid: isPaid ?? this.isPaid,
    );
  }

  // Helper getters
  String get statusText {
    switch (status) {
      case RideStatus.requested:
        return 'Finding Driver...';
      case RideStatus.accepted:
        return 'Driver Accepted';
      case RideStatus.pickingUp:
        return 'Driver is Coming';
      case RideStatus.inProgress:
        return 'In Progress';
      case RideStatus.completed:
        return 'Completed';
      case RideStatus.cancelled:
        return 'Cancelled';
    }
  }

  bool get canCancel => status == RideStatus.requested || status == RideStatus.accepted;
  
  bool get isActive => status != RideStatus.completed && status != RideStatus.cancelled;
}
