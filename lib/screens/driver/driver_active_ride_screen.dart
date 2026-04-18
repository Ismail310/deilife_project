import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../models/ride_model.dart';
import '../../services/driver_service.dart';

class DriverActiveRideScreen extends StatefulWidget {
  final RideModel ride;

  const DriverActiveRideScreen({super.key, required this.ride});

  @override
  State<DriverActiveRideScreen> createState() => _DriverActiveRideScreenState();
}

class _DriverActiveRideScreenState extends State<DriverActiveRideScreen> {
  final DriverService _driverService = DriverService();
  late RideModel _currentRide;
  RideStatus _currentStatus = RideStatus.accepted;
  
  // محاكاة موقع السيارة الحالي
  double _driverLatitude = 24.7136;
  double _driverLongitude = 46.6753;
  double _progress = 0.0;
  
  bool _isSimulating = false;

  @override
  void initState() {
    super.initState();
    _currentRide = widget.ride;
    _currentStatus = widget.ride.status;
    _startLocationSimulation();
  }

  // محاكاة حركة السيارة
  void _startLocationSimulation() {
    if (_isSimulating) return;
    _isSimulating = true;
    
    _simulateProgress();
  }
  
  void _simulateProgress() async {
    while (mounted && _isSimulating && _currentStatus != RideStatus.completed) {
      await Future.delayed(const Duration(seconds: 2));
      
      if (!mounted || !_isSimulating) break;
      
      if (_currentStatus == RideStatus.inProgress && mounted) {
        setState(() {
          _progress += 0.05;
          if (_progress > 1.0) _progress = 1.0;
          
          // محاكاة تحرك تدريجي نحو الوجهة
          _driverLatitude += 0.001;
          _driverLongitude += 0.002;
        });
      }
    }
  }
  
  @override
  void dispose() {
    _isSimulating = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: Text('رحلة #${_currentRide.rideId.length > 8 ? _currentRide.rideId.substring(0, 8) : _currentRide.rideId}'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildMap(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildProgressIndicator(),
                  const SizedBox(height: 24),
                  _buildLocationCard(),
                  const SizedBox(height: 16),
                  _buildRideDetailsCard(),
                  const SizedBox(height: 16),
                  _buildCustomerInfoCard(),
                  const SizedBox(height: 24),
                  _buildActionButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap() {
    return Container(
      height: 280,
      decoration: BoxDecoration(
        color: AppColors.backgroundGrey,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Stack(
        children: [
          // خلفية تمثل الخريطة التجريبية
          Container(
            color: Colors.grey[100],
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.map_outlined,
                    size: 64,
                    color: AppColors.info.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'خريطة تجريبية',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'موقع السيارة: ${_driverLatitude.toStringAsFixed(4)}, ${_driverLongitude.toStringAsFixed(4)}',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // عرض تقدم الرحلة
          if (_currentStatus == RideStatus.inProgress)
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'التقدم في الرحلة',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 6,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.info),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${(_progress * 100).toStringAsFixed(0)}% مكتمل',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          
          // زر التنقل
          Positioned(
            bottom: 16,
            right: 16,
            child: FloatingActionButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('فتح التنقل...')),
                );
              },
              backgroundColor: AppColors.info,
              child: const Icon(Icons.navigation),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final steps = [
      {'status': RideStatus.accepted, 'title': 'تم القبول', 'icon': Icons.check_circle},
      {'status': RideStatus.pickingUp, 'title': 'في الطريق للعميل', 'icon': Icons.directions_car},
      {'status': RideStatus.inProgress, 'title': 'بدء الرحلة', 'icon': Icons.play_circle_filled},
      {'status': RideStatus.completed, 'title': 'تم الوصول', 'icon': Icons.done_all},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'مراحل الرحلة',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: List.generate(steps.length, (index) {
                final step = steps[index];
                final stepStatus = step['status'] as RideStatus;
                final isActive = _currentStatus == stepStatus;
                final isCompleted = _isStepCompleted(stepStatus);

                return Expanded(
                  child: Column(
                    children: [
                      Icon(
                        step['icon'] as IconData,
                        color: isCompleted || isActive
                            ? AppColors.info
                            : AppColors.textSecondary,
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        step['title'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          color: isCompleted || isActive
                              ? AppColors.info
                              : AppColors.textSecondary,
                          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  bool _isStepCompleted(RideStatus step) {
    // Simple logic: if current status index > step index
    final order = [
      RideStatus.requested,
      RideStatus.accepted,
      RideStatus.pickingUp,
      RideStatus.inProgress,
      RideStatus.completed
    ];
    
    final currentIndex = order.indexOf(_currentStatus);
    final stepIndex = order.indexOf(step);
    
    return currentIndex > stepIndex;
  }

  Widget _buildLocationCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.circle, color: AppColors.primary, size: 16),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'نقطة الانطلاق',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _currentRide.pickupAddress,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: AppColors.divider),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.location_on, color: AppColors.error, size: 16),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الوجهة',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _currentRide.dropoffAddress,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRideDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'تفاصيل الرحلة',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDetailItem(
                  Icons.straighten,
                  'المسافة',
                  '${_currentRide.distance.toStringAsFixed(1)} كم',
                ),
                _buildDetailItem(
                  Icons.access_time,
                  'المدة',
                  '~${(_currentRide.distance * 2).toInt()} دقيقة',
                ),
                _buildDetailItem(
                  Icons.payments,
                  'السعر',
                  '${_currentRide.estimatedFare.toStringAsFixed(2)} ر.س',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppColors.info, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomerInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'معلومات الراكب',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.person_outline, color: AppColors.textSecondary),
                const SizedBox(width: 12),
                const Text('راكب Deileife'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.phone_outlined, color: AppColors.textSecondary),
                const SizedBox(width: 12),
                const Text('+966 XXX XXX XXX'),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('الاتصال بالراكب...')),
                    );
                  },
                  icon: Icon(Icons.call, color: AppColors.info),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    String buttonText;
    VoidCallback? onPressed;
    Color? buttonColor;

    switch (_currentStatus) {
      case RideStatus.accepted:
        buttonText = 'أنا في الطريق للعميل';
        onPressed = _updateToPickingUp;
        buttonColor = AppColors.info;
        break;
      case RideStatus.pickingUp:
        buttonText = 'وصلت للعميل - بدء الرحلة';
        onPressed = _startRide;
        buttonColor = AppColors.primary;
        break;
      case RideStatus.inProgress:
        buttonText = 'وصلنا - إنهاء الرحلة';
        onPressed = _completeRide;
        buttonColor = AppColors.success;
        break;
      case RideStatus.completed:
        buttonText = 'تم إكمال الرحلة بنجاح';
        onPressed = null;
        buttonColor = AppColors.success;
        break;
      default:
        buttonText = 'حالة غير معروفة';
        onPressed = null;
        buttonColor = Colors.grey;
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: buttonColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        disabledBackgroundColor: AppColors.success,
      ),
      child: Text(
        buttonText,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Future<void> _updateToPickingUp() async {
    try {
      await _driverService.updateRideToPickingUp(_currentRide.rideId);
      setState(() {
        _currentStatus = RideStatus.pickingUp;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تحديث الحالة: في الطريق للعميل')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _startRide() async {
    try {
      await _driverService.startRideTrip(_currentRide.rideId);
      setState(() {
        _currentStatus = RideStatus.inProgress;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم بدء الرحلة - توجه للوجهة'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  Future<void> _completeRide() async {
    try {
      await _driverService.completeRideTrip(_currentRide.rideId);
      
      setState(() {
        _currentStatus = RideStatus.completed;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إكمال الرحلة بنجاح! تمت إضافة الأرباح لمحفظتك'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 3),
          ),
        );

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }
}
