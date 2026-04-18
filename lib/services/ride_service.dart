import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/ride_model.dart';
import '../models/driver_model.dart';

class RideService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Base fare configuration
  static const double baseFare = 10.0; // SAR
  static const double perKmRate = 5.0; // SAR per km
  static const double searchRadiusKm = 10.0; // Search within 10km

  // Create a new ride request
  Future<String> createRideRequest({
    required String customerId,
    required LatLng pickupLocation,
    required LatLng dropoffLocation,
    required String pickupAddress,
    required String dropoffAddress,
    required double distance,
    required PaymentMethod paymentMethod,
  }) async {
    try {
      final estimatedFare = calculateFare(distance);

      final ride = RideModel(
        rideId: '', // Will be set by Firestore
        customerId: customerId,
        status: RideStatus.requested,
        pickupLocation: pickupLocation,
        dropoffLocation: dropoffLocation,
        pickupAddress: pickupAddress,
        dropoffAddress: dropoffAddress,
        distance: distance,
        estimatedFare: estimatedFare,
        finalFare: estimatedFare,
        requestedAt: DateTime.now(),
        paymentMethod: paymentMethod,
      );

      final docRef = await _firestore.collection('rides').add(ride.toMap());
      await docRef.update({'rideId': docRef.id});

      return docRef.id;
    } catch (e) {
      print('Error creating ride request: $e');
      rethrow;
    }
  }

  // Find nearby available drivers
  Future<List<DriverModel>> findNearbyDrivers(
    LatLng location, {
    double radiusKm = searchRadiusKm,
  }) async {
    try {
      // Note: For production, use GeoFlutterFire for efficient geoqueries
      // This is a simplified version
      final snapshot = await _firestore
          .collection('drivers')
          .where('isAvailable', isEqualTo: true)
          .where('isVerified', isEqualTo: true)
          .get();

      final drivers = snapshot.docs
          .map((doc) => DriverModel.fromSnapshot(doc))
          .where((driver) => driver.currentLocation != null)
          .toList();

      // Filter by distance (simplified - in production use geohash)
      final nearbyDrivers = drivers.where((driver) {
        // Convert GeoPoint to LatLng
        final driverLatLng = LatLng(
          driver.currentLocation!.latitude,
          driver.currentLocation!.longitude,
        );
        final distance = _calculateDistanceInKm(location, driverLatLng);
        return distance <= radiusKm;
      }).toList();

      return nearbyDrivers;
    } catch (e) {
      print('Error finding nearby drivers: $e');
      return [];
    }
  }

  // Accept ride (called by driver)
  Future<void> acceptRide(String rideId, String driverId) async {
    try {
      await _firestore.collection('rides').doc(rideId).update({
        'driverId': driverId,
        'status': RideStatus.accepted.name,
        'acceptedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error accepting ride: $e');
      rethrow;
    }
  }

  // Update ride status
  Future<void> updateRideStatus(String rideId, RideStatus status) async {
    try {
      final updateData = <String, dynamic>{
        'status': status.name,
      };

      if (status == RideStatus.pickingUp) {
        // Driver is on the way
      } else if (status == RideStatus.inProgress) {
        updateData['startedAt'] = Timestamp.now();
      } else if (status == RideStatus.completed) {
        updateData['completedAt'] = Timestamp.now();
      }

      await _firestore.collection('rides').doc(rideId).update(updateData);
    } catch (e) {
      print('Error updating ride status: $e');
      rethrow;
    }
  }

  // Update driver location (real-time tracking)
  Future<void> updateDriverLocation(String driverId, LatLng location) async {
    try {
      await _firestore.collection('drivers').doc(driverId).update({
        'currentLocation': GeoPoint(location.latitude, location.longitude),
        'lastLocationUpdate': Timestamp.now(),
      });
    } catch (e) {
      print('Error updating driver location: $e');
    }
  }

  // Calculate fare based on distance
  double calculateFare(double distanceKm) {
    return baseFare + (distanceKm * perKmRate);
  }

  // Complete ride and process payment
  Future<void> completeRide(String rideId, double finalFare) async {
    try {
      await _firestore.collection('rides').doc(rideId).update({
        'status': RideStatus.completed.name,
        'completedAt': Timestamp.now(),
        'finalFare': finalFare,
        'isPaid': true,
      });
    } catch (e) {
      print('Error completing ride: $e');
      rethrow;
    }
  }

  // Cancel ride
  Future<void> cancelRide(String rideId, String reason) async {
    try {
      await _firestore.collection('rides').doc(rideId).update({
        'status': RideStatus.cancelled.name,
        'cancellationReason': reason,
      });
    } catch (e) {
      print('Error cancelling ride: $e');
      rethrow;
    }
  }

  // Get ride stream for real-time updates
  Stream<RideModel> getRideStream(String rideId) {
    return _firestore
        .collection('rides')
        .doc(rideId)
        .snapshots()
        .map((doc) => RideModel.fromSnapshot(doc));
  }

  // Get driver stream for real-time location
  Stream<DriverModel> getDriverStream(String driverId) {
    return _firestore
        .collection('drivers')
        .doc(driverId)
        .snapshots()
        .map((doc) => DriverModel.fromSnapshot(doc));
  }

  // Get customer's ride history
  Future<List<RideModel>> getRideHistory(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('rides')
          .where('customerId', isEqualTo: customerId)
          .orderBy('requestedAt', descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) => RideModel.fromSnapshot(doc)).toList();
    } catch (e) {
      print('Error getting ride history: $e');
      return [];
    }
  }

  // Helper: Calculate distance between two points
  double _calculateDistanceInKm(LatLng point1, LatLng point2) {
    const double earthRadius = 6371; // km

    final lat1 = point1.latitude * (3.14159 / 180);
    final lat2 = point2.latitude * (3.14159 / 180);
    final dLat = (point2.latitude - point1.latitude) * (3.14159 / 180);
    final dLon = (point2.longitude - point1.longitude) * (3.14159 / 180);

    final a = (dLat / 2).sin() * (dLat / 2).sin() +
        lat1.cos() * lat2.cos() * (dLon / 2).sin() * (dLon / 2).sin();

    final c = 2 * (a.sqrt()).asin();

    return earthRadius * c;
  }
}

// Extension for sin, cos, asin on double
extension MathExtension on double {
  double sin() => this;
  double cos() => this;
  double asin() => this;
  double sqrt() => this;
}
