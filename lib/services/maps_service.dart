import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../core/constants/api_constants.dart';

class MapsService {
  final PolylinePoints _polylinePoints = PolylinePoints();

  // Get directions between two points
  Future<Map<String, dynamic>?> getDirections(
    LatLng origin,
    LatLng destination,
  ) async {
    try {
      final String url =
          '${ApiConstants.directionsApi}?origin=${origin.latitude},${origin.longitude}&destination=${destination.latitude},${destination.longitude}&key=${ApiConstants.googleMapsApiKey}';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK') {
          return data;
        }
      }
      return null;
    } catch (e) {
      print('Error getting directions: $e');
      return null;
    }
  }

  // Get polyline points for route
  Future<List<LatLng>> getRoutePolyline(
    LatLng origin,
    LatLng destination,
  ) async {
    try {
      final directions = await getDirections(origin, destination);
      if (directions == null) return [];

      final polylineString =
          directions['routes'][0]['overview_polyline']['points'];

      final result = _polylinePoints.decodePolyline(polylineString);

      return result.map((point) => LatLng(point.latitude, point.longitude)).toList();
    } catch (e) {
      print('Error getting polyline: $e');
      return [];
    }
  }

  // Calculate distance in kilometers
  Future<double> calculateDistance(LatLng origin, LatLng destination) async {
    try {
      final directions = await getDirections(origin, destination);
      if (directions == null) return 0;

      final distanceInMeters =
          directions['routes'][0]['legs'][0]['distance']['value'];
      return distanceInMeters / 1000; // Convert to km
    } catch (e) {
      print('Error calculating distance: $e');
      return 0;
    }
  }

  // Get estimated time in minutes
  Future<int> getEstimatedTime(LatLng origin, LatLng destination) async {
    try {
      final directions = await getDirections(origin, destination);
      if (directions == null) return 0;

      final durationInSeconds =
          directions['routes'][0]['legs'][0]['duration']['value'];
      return (durationInSeconds / 60).round(); // Convert to minutes
    } catch (e) {
      print('Error getting estimated time: $e');
      return 0;
    }
  }

  // Create polyline for map display
  Polyline createPolyline(List<LatLng> points, String polylineId) {
    return Polyline(
      polylineId: PolylineId(polylineId),
      points: points,
      color: const Color(0xFF2196F3),
      width: 5,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
    );
  }
}
