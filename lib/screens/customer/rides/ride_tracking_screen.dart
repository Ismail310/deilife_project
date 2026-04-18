import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/colors.dart';
import '../../../models/ride_model.dart';
import '../../../models/driver_model.dart';
import '../../../services/ride_service.dart';
import 'ride_completion_screen.dart';
import 'dart:async';

class RideTrackingScreen extends StatefulWidget {
  final String rideId;

  const RideTrackingScreen({
    super.key,
    required this.rideId,
  });

  @override
  State<RideTrackingScreen> createState() => _RideTrackingScreenState();
}

class _RideTrackingScreenState extends State<RideTrackingScreen> with SingleTickerProviderStateMixin {
  final RideService _rideService = RideService();
  GoogleMapController? _mapController;
  RideModel? _ride;
  DriverModel? _driver;
  Set<Marker> _markers = {};
  late AnimationController _pulseController;
  StreamSubscription? _driverLocationSubscription;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _driverLocationSubscription?.cancel();
    super.dispose();
  }

  void _updateMarkers(RideModel ride, DriverModel? driver) {
    final markers = <Marker>{
      // Pickup marker
      Marker(
        markerId: const MarkerId('pickup'),
        position: ride.pickupLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: 'Pickup',
          snippet: ride.pickupAddress,
        ),
      ),
      // Dropoff marker
      Marker(
        markerId: const MarkerId('dropoff'),
        position: ride.dropoffLocation,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: 'Dropoff',
          snippet: ride.dropoffAddress,
        ),
      ),
    };

    // Add driver marker if available
    if (driver != null && driver.currentLocation != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('driver'),
          position: LatLng(
            driver.currentLocation!.latitude,
            driver.currentLocation!.longitude,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(
            title: 'Driver',
            snippet: 'Driver #${driver.userId.substring(0, 8)}',
          ),
        ),
      );
    }

    setState(() {
      _markers = markers;
    });
  }

  void _checkRideCompletion(RideModel ride) {
    if (ride.status == RideStatus.completed && mounted) {
      // Navigate to completion screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => RideCompletionScreen(ride: ride),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Track Ride'),
        elevation: 0,
      ),
      body: StreamBuilder<RideModel>(
        stream: _rideService.getRideStream(widget.rideId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          _ride = snapshot.data!;
          _checkRideCompletion(_ride!);

          // Listen to driver location if driver is assigned
          if (_ride!.driverId != null && _driverLocationSubscription == null) {
            _driverLocationSubscription = _rideService
                .getDriverStream(_ride!.driverId!)
                .listen((driver) {
              setState(() {
                _driver = driver;
              });
              _updateMarkers(_ride!, driver);
            });
          } else {
            _updateMarkers(_ride!, _driver);
          }

          return Stack(
            children: [
              // Map
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _ride!.pickupLocation,
                  zoom: 14,
                ),
                onMapCreated: (controller) {
                  _mapController = controller;
                  _fitMapToMarkers();
                },
                markers: _markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                zoomControlsEnabled: false,
              ),

              // Status Card
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Drag handle
                      Container(
                        margin: const EdgeInsets.only(top: 12),
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            // Status indicator
                            _buildStatusIndicator(),
                            const SizedBox(height: 20),

                            // Driver info (if assigned)
                            if (_driver != null) ...[
                              _buildDriverInfo(),
                              const SizedBox(height: 20),
                            ],

                            // Ride details
                            _buildRideDetails(),
                            const SizedBox(height: 20),

                            // Action buttons
                            if (_ride!.canCancel)
                              _buildCancelButton()
                            else if (_ride!.status == RideStatus.inProgress)
                              _buildInProgressInfo(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatusIndicator() {
    IconData icon;
    Color color;
    String message;

    switch (_ride!.status) {
      case RideStatus.requested:
        icon = Icons.search;
        color = Colors.orange;
        message = 'Finding a driver...';
        break;
      case RideStatus.accepted:
        icon = Icons.check_circle;
        color = Colors.green;
        message = 'Driver accepted your ride';
        break;
      case RideStatus.pickingUp:
        icon = Icons.directions_car;
        color = Colors.blue;
        message = 'Driver is on the way';
        break;
      case RideStatus.inProgress:
        icon = Icons.navigation;
        color = AppColors.primary;
        message = 'Ride in progress';
        break;
      default:
        icon = Icons.info;
        color = Colors.grey;
        message = _ride!.statusText;
    }

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withValues(alpha: 0.3 + (_pulseController.value * 0.3)),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    if (_ride!.status == RideStatus.requested)
                      Text(
                        'This may take a few moments',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDriverInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary,
            child: Text(
              'D',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Driver #${_driver!.userId.substring(0, 8)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.star, size: 16, color: Colors.amber),
                    const SizedBox(width: 4),
                    Text(
                      _driver!.rating.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${_driver!.carModel} • ${_driver!.plateNumber}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // TODO: Call driver
            },
            icon: const Icon(Icons.phone, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildRideDetails() {
    return Column(
      children: [
        _buildDetailRow(
          icon: Icons.circle,
          iconColor: AppColors.primary,
          label: 'Pickup',
          value: _ride!.pickupAddress,
        ),
        const SizedBox(height: 12),
        _buildDetailRow(
          icon: Icons.circle,
          iconColor: Colors.red,
          label: 'Dropoff',
          value: _ride!.dropoffAddress,
        ),
        const Divider(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildInfoChip(
              icon: Icons.straighten,
              label: '${_ride!.distance.toStringAsFixed(1)} km',
            ),
            _buildInfoChip(
              icon: Icons.access_time,
              label: '~${(_ride!.distance * 2).toInt()} min',
            ),
            _buildInfoChip(
              icon: Icons.payments,
              label: 'SAR ${_ride!.finalFare.toStringAsFixed(2)}',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 12),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.grey[700]),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancelButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: () => _showCancelDialog(),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.red,
          side: const BorderSide(color: Colors.red),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text(
          'Cancel Ride',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildInProgressInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.blue[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Enjoy your ride! You\'ll be able to rate your driver once the ride is complete.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.blue[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _fitMapToMarkers() {
    if (_mapController == null || _markers.isEmpty) return;

    final bounds = _calculateBounds(_markers.map((m) => m.position).toList());
    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  LatLngBounds _calculateBounds(List<LatLng> positions) {
    double minLat = positions.first.latitude;
    double maxLat = positions.first.latitude;
    double minLng = positions.first.longitude;
    double maxLng = positions.first.longitude;

    for (var pos in positions) {
      if (pos.latitude < minLat) minLat = pos.latitude;
      if (pos.latitude > maxLat) maxLat = pos.latitude;
      if (pos.longitude < minLng) minLng = pos.longitude;
      if (pos.longitude > maxLng) maxLng = pos.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  Future<void> _showCancelDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Ride?'),
        content: const Text(
          'Are you sure you want to cancel this ride? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No, Keep Ride'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _cancelRide();
    }
  }

  Future<void> _cancelRide() async {
    try {
      await _rideService.cancelRide(widget.rideId, 'Customer cancelled');
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ride cancelled successfully'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
