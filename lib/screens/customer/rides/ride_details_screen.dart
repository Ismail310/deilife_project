import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/colors.dart';
import '../../../models/ride_model.dart';
import 'package:intl/intl.dart';

class RideDetailsScreen extends StatefulWidget {
  final RideModel ride;

  const RideDetailsScreen({
    super.key,
    required this.ride,
  });

  @override
  State<RideDetailsScreen> createState() => _RideDetailsScreenState();
}

class _RideDetailsScreenState extends State<RideDetailsScreen> {
  GoogleMapController? _mapController;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Ride Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Map
            SizedBox(
              height: 250,
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: widget.ride.pickupLocation,
                  zoom: 13,
                ),
                onMapCreated: (controller) => _mapController = controller,
                markers: {
                  Marker(
                    markerId: const MarkerId('pickup'),
                    position: widget.ride.pickupLocation,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueGreen,
                    ),
                    infoWindow: const InfoWindow(title: 'Pickup'),
                  ),
                  Marker(
                    markerId: const MarkerId('dropoff'),
                    position: widget.ride.dropoffLocation,
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      BitmapDescriptor.hueRed,
                    ),
                    infoWindow: const InfoWindow(title: 'Dropoff'),
                  ),
                },
              ),
            ),

            // Details
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status
                  _buildStatusBanner(),
                  const SizedBox(height: 24),

                  // Locations
                  _buildSectionTitle('Route'),
                  const SizedBox(height: 12),
                  _buildLocationItem(
                    icon: Icons.circle,
                    iconColor: AppColors.primary,
                    label: 'Pickup',
                    address: widget.ride.pickupAddress,
                  ),
                  const SizedBox(height: 12),
                  _buildLocationItem(
                    icon: Icons.circle,
                    iconColor: Colors.red,
                    label: 'Dropoff',
                    address: widget.ride.dropoffAddress,
                  ),
                  const SizedBox(height: 24),

                  // Ride Info
                  _buildSectionTitle('Ride Information'),
                  const SizedBox(height: 12),
                  _buildInfoRow('Distance', '${widget.ride.distance.toStringAsFixed(1)} km'),
                  _buildInfoRow('Estimated Fare', 'SAR ${widget.ride.estimatedFare.toStringAsFixed(2)}'),
                  _buildInfoRow('Final Fare', 'SAR ${widget.ride.finalFare.toStringAsFixed(2)}'),
                  _buildInfoRow('Payment Method', _getPaymentMethodText(widget.ride.paymentMethod)),
                  _buildInfoRow('Payment Status', widget.ride.isPaid ? 'Paid' : 'Pending'),
                  const SizedBox(height: 24),

                  // Timeline
                  _buildSectionTitle('Timeline'),
                  const SizedBox(height: 12),
                  _buildTimelineItem('Requested', widget.ride.requestedAt),
                  if (widget.ride.acceptedAt != null)
                    _buildTimelineItem('Accepted', widget.ride.acceptedAt!),
                  if (widget.ride.startedAt != null)
                    _buildTimelineItem('Started', widget.ride.startedAt!),
                  if (widget.ride.completedAt != null)
                    _buildTimelineItem('Completed', widget.ride.completedAt!),
                  
                  // Cancellation reason
                  if (widget.ride.status == RideStatus.cancelled && widget.ride.cancellationReason != null) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle('Cancellation Reason'),
                    const SizedBox(height: 8),
                    Text(
                      widget.ride.cancellationReason!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBanner() {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (widget.ride.status) {
      case RideStatus.completed:
        backgroundColor = Colors.green[50]!;
        textColor = Colors.green[700]!;
        icon = Icons.check_circle;
        break;
      case RideStatus.cancelled:
        backgroundColor = Colors.red[50]!;
        textColor = Colors.red[700]!;
        icon = Icons.cancel;
        break;
      case RideStatus.inProgress:
        backgroundColor = Colors.blue[50]!;
        textColor = Colors.blue[700]!;
        icon = Icons.directions_car;
        break;
      default:
        backgroundColor = Colors.orange[50]!;
        textColor = Colors.orange[700]!;
        icon = Icons.access_time;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: textColor, size: 28),
          const SizedBox(width: 12),
          Text(
            widget.ride.statusText,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildLocationItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String address,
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
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                address,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(String label, DateTime dateTime) {
    final dateFormat = DateFormat('MMM dd, yyyy • hh:mm a');
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          Text(
            dateFormat.format(dateTime),
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  String _getPaymentMethodText(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.wallet:
        return 'Wallet';
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.card:
        return 'Card';
    }
  }
}
