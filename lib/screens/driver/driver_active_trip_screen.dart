import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../models/order_model.dart';
import '../../services/driver_service.dart';

class DriverActiveTripScreen extends StatefulWidget {
  final OrderModel order;

  const DriverActiveTripScreen({super.key, required this.order});

  @override
  State<DriverActiveTripScreen> createState() => _DriverActiveTripScreenState();
}

class _DriverActiveTripScreenState extends State<DriverActiveTripScreen> {
  final DriverService _driverService = DriverService();
  late OrderModel _currentOrder;
  String _currentStep = 'accepted';
  
  // محاكاة موقع السيارة الحالي
  double _driverLatitude = 24.7136;
  double _driverLongitude = 46.6753;
  double _progress = 0.0;
  
  bool _isSimulating = false;

  @override
  void initState() {
    super.initState();
    _currentOrder = widget.order;
    _currentStep = widget.order.status;
    _startLocationSimulation();
  }

  // محاكاة حركة السيارة
  void _startLocationSimulation() {
    if (_isSimulating) return;
    _isSimulating = true;
    
    _simulateProgress();
  }
  
  void _simulateProgress() async {
    while (mounted && _isSimulating && _currentStep != 'delivered') {
      await Future.delayed(const Duration(seconds: 2));
      
      if (!mounted || !_isSimulating) break;
      
      if (_currentStep == 'delivering' && mounted) {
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
        title: Text('طلب #${_currentOrder.orderId.substring(0, 8)}'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          _buildMap(),

          // Order Details & Actions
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
                  _buildOrderItemsCard(),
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
                    color: AppColors.primary.withValues(alpha: 0.3),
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
          if (_currentStep == 'delivering')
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
                      'التقدم في التوصيل',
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
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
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
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.navigation),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    final steps = [
      {'status': 'accepted', 'title': 'تم القبول', 'icon': Icons.check_circle},
      {'status': 'picked_up', 'title': 'تم الاستلام', 'icon': Icons.inventory},
      {'status': 'delivering', 'title': 'جاري التوصيل', 'icon': Icons.local_shipping},
      {'status': 'delivered', 'title': 'تم التسليم', 'icon': Icons.done_all},
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'مراحل التوصيل',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: List.generate(steps.length, (index) {
                final step = steps[index];
                final isActive = _isStepActive(step['status'] as String);
                final isCompleted = _isStepCompleted(step['status'] as String);

                return Expanded(
                  child: Column(
                    children: [
                      Icon(
                        step['icon'] as IconData,
                        color: isCompleted || isActive
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        step['title'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          color: isCompleted || isActive
                              ? AppColors.primary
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

  bool _isStepActive(String step) => _currentStep == step;

  bool _isStepCompleted(String step) {
    final steps = ['accepted', 'picked_up', 'delivering', 'delivered'];
    final currentIndex = steps.indexOf(_currentStep);
    final stepIndex = steps.indexOf(step);
    return stepIndex < currentIndex;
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
                Icon(Icons.store, color: AppColors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'موقع الاستلام',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _currentOrder.pickupAddress,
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
                Icon(Icons.location_on, color: AppColors.error),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'موقع التسليم',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _currentOrder.deliveryAddress,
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

  Widget _buildOrderItemsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'محتويات الطلب',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...List.generate(
              _currentOrder.items.length,
              (index) {
                final item = _currentOrder.items[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.quantity}x ${item.name}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      Text(
                        '${item.total.toStringAsFixed(2)} ر.س',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'أجرة التوصيل',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${_currentOrder.deliveryFee.toStringAsFixed(2)} ر.س',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
              'معلومات العميل',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.person_outline, color: AppColors.textSecondary),
                const SizedBox(width: 12),
                const Text('عميل Deileife'),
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
                      const SnackBar(content: Text('الاتصال بالعميل...')),
                    );
                  },
                  icon: Icon(Icons.call, color: AppColors.primary),
                ),
              ],
            ),
            if (_currentOrder.customerNotes != null &&
                _currentOrder.customerNotes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.note, color: AppColors.info, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _currentOrder.customerNotes!,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    String buttonText;
    VoidCallback? onPressed;

    switch (_currentStep) {
      case 'accepted':
        buttonText = 'وصلت للمتجر - استلمت الطلب';
        onPressed = _startDelivery;
        break;
      case 'picked_up':
        buttonText = 'في الطريق للعميل';
        onPressed = _markAsDelivering;
        break;
      case 'delivering':
        buttonText = 'تم التسليم للعميل';
        onPressed = _completeDelivery;
        break;
      case 'delivered':
        buttonText = 'تم التسليم بنجاح';
        onPressed = null;
        break;
      default:
        buttonText = 'التالي';
        onPressed = null;
    }

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: onPressed == null ? AppColors.success : AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        buttonText,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Future<void> _startDelivery() async {
    try {
      await _driverService.startDelivery(_currentOrder.orderId);
      setState(() {
        _currentStep = 'picked_up';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم تأكيد استلام الطلب')),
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

  Future<void> _markAsDelivering() async {
    setState(() {
      _currentStep = 'delivering';
      _progress = 0.0;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('في الطريق للعميل')),
    );
  }

  Future<void> _completeDelivery() async {
    try {
      await _driverService.completeDelivery(_currentOrder.orderId);
      setState(() {
        _currentStep = 'delivered';
        _progress = 1.0;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم التسليم بنجاح! تمت إضافة الأرباح لمحفظتك'),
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
