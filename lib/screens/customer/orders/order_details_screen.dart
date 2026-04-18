import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../models/order_model.dart';
import '../../../services/order_service.dart';

class OrderDetailsScreen extends StatefulWidget {
  final OrderModel order;

  const OrderDetailsScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final OrderService _orderService = OrderService();
  late OrderModel _order;

  @override
  void initState() {
    super.initState();
    _order = widget.order;
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(locale?.orderDetails ?? 'Order Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.content_copy),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _order.orderId));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Order ID copied')),
              );
            },
            tooltip: 'Copy Order ID',
          ),
        ],
      ),
      body: StreamBuilder<OrderModel>(
        stream: _orderService.getOrderStream(_order.orderId),
        initialData: _order,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            _order = snapshot.data!;
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status Banner
                _buildStatusBanner(),

                // Order Timeline
                _buildOrderTimeline(),

                const Divider(height: 1),

                // Order Items
                _buildOrderItems(),

                const Divider(height: 1),

                // Delivery Address
                _buildDeliveryAddress(),

                const Divider(height: 1),

                // Payment Summary
                _buildPaymentSummary(),

                const Divider(height: 1),

                // Order Info
                _buildOrderInfo(),

                // Action Buttons
                _buildActionButtons(),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusBanner() {
    final statusColor = _getStatusColor(_order.status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      color: statusColor.withOpacity(0.1),
      child: Column(
        children: [
          Icon(
            _getStatusIcon(_order.status),
            size: 48,
            color: statusColor,
          ),
          const SizedBox(height: 8),
          Text(
            _orderService.getOrderStatusText(_order.status),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _getStatusDescription(_order.status),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTimeline() {
    final locale = AppLocalizations.of(context);

    final steps = [
      {'status': 'pending', 'label': locale?.orderPlacedStatus ?? 'Order Placed'},
      {'status': 'accepted', 'label': locale?.orderAccepted ?? 'Accepted'},
      {'status': 'preparing', 'label': locale?.preparing ?? 'Preparing'},
      {'status': 'ready', 'label': locale?.ready ?? 'Ready'},
      {'status': 'picked_up', 'label': locale?.pickedUp ?? 'Picked Up'},
      {'status': 'delivering', 'label': locale?.delivering ?? 'Delivering'},
      {'status': 'delivered', 'label': locale?.delivered ?? 'Delivered'},
    ];

    final currentIndex = steps.indexWhere((s) => s['status'] == _order.status);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            locale?.orderProgress ?? 'Order Progress',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(steps.length, (index) {
            final step = steps[index];
            final isCompleted = index <= currentIndex;
            final isCurrent = index == currentIndex;

            return _buildTimelineStep(
              step['label'] as String,
              isCompleted,
              isCurrent,
              isLast: index == steps.length - 1,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(
    String label,
    bool isCompleted,
    bool isCurrent, {
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted
                    ? AppColors.primary
                    : Colors.grey[300],
                border: Border.all(
                  color: isCurrent ? AppColors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 30,
                color: isCompleted ? AppColors.primary : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 8),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                color: isCompleted ? Colors.black87 : Colors.grey[600],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderItems() {
    final locale = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            locale?.orderItems ?? 'Order Items',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(_order.items.length, (index) {
            final item = _order.items[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.shopping_bag, color: Colors.grey),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '${locale?.quantity ?? 'Qty'}: ${item.quantity}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${item.total.toStringAsFixed(2)} ${locale?.sar ?? 'SAR'}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDeliveryAddress() {
    final locale = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            locale?.deliveryAddress ?? 'Delivery Address',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _order.deliveryAddress,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
          if (_order.customerNotes != null) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.note, color: Colors.grey, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _order.customerNotes!,
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPaymentSummary() {
    final locale = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            locale?.paymentSummary ?? 'Payment Summary',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildSummaryRow(
            locale?.subtotal ?? 'Subtotal',
            '${_order.subtotal.toStringAsFixed(2)} ${locale?.sar ?? 'SAR'}',
          ),
          _buildSummaryRow(
            locale?.deliveryFee ?? 'Delivery Fee',
            '${_order.deliveryFee.toStringAsFixed(2)} ${locale?.sar ?? 'SAR'}',
          ),
          const Divider(height: 24),
          _buildSummaryRow(
            locale?.total ?? 'Total',
            '${_order.total.toStringAsFixed(2)} ${locale?.sar ?? 'SAR'}',
            isBold: true,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                _order.paymentMethod == 'cash'
                    ? Icons.money
                    : Icons.credit_card,
                size: 16,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 8),
              Text(
                _order.paymentMethod == 'cash'
                    ? (locale?.cashOnDelivery ?? 'Cash on Delivery')
                    : (locale?.card ?? 'Card'),
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? AppColors.primary : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfo() {
    final locale = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            locale?.orderInformation ?? 'Order Information',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            locale?.orderID ?? 'Order ID',
            '#${_order.orderId.substring(0, 12)}',
          ),
          _buildInfoRow(
            locale?.orderDate ?? 'Order Date',
            _formatDateTime(_order.createdAt),
          ),
          if (_order.acceptedAt != null)
            _buildInfoRow(
              locale?.acceptedAt ?? 'Accepted At',
              _formatDateTime(_order.acceptedAt!),
            ),
          if (_order.deliveredAt != null)
            _buildInfoRow(
              locale?.deliveredAt ?? 'Delivered At',
              _formatDateTime(_order.deliveredAt!),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final locale = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (_orderService.canCancelOrder(_order))
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: _showCancelDialog,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
                child: Text(locale?.cancelOrder ?? 'Cancel Order'),
              ),
            ),
          if (_orderService.canReorder(_order)) ...[
            if (_orderService.canCancelOrder(_order)) const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _reorder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text(locale?.reorder ?? 'Reorder'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'accepted':
      case 'preparing':
        return Colors.blue;
      case 'ready':
      case 'picked_up':
      case 'delivering':
        return Colors.purple;
      case 'delivered':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.schedule;
      case 'accepted':
      case 'preparing':
        return Icons.restaurant;
      case 'ready':
        return Icons.check_circle;
      case 'picked_up':
      case 'delivering':
        return Icons.local_shipping;
      case 'delivered':
        return Icons.done_all;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _getStatusDescription(String status) {
    switch (status) {
      case 'pending':
        return 'Waiting for market to accept';
      case 'accepted':
        return 'Market is preparing your order';
      case 'preparing':
        return 'Your order is being prepared';
      case 'ready':
        return 'Order is ready for pickup';
      case 'picked_up':
        return 'Driver picked up your order';
      case 'delivering':
        return 'Driver is on the way';
      case 'delivered':
        return 'Order has been delivered';
      case 'cancelled':
        return 'This order was cancelled';
      default:
        return '';
    }
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _showCancelDialog() async {
    final locale = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(locale?.cancelOrder ?? 'Cancel Order'),
        content: Text(
          locale?.cancelOrderConfirmation ??
              'Are you sure you want to cancel this order?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(locale?.no ?? 'No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(locale?.yes ?? 'Yes'),
          ),
        ],
      ),
    );

    if (result == true) {
      await _cancelOrder();
    }
  }

  Future<void> _cancelOrder() async {
    try {
      await _orderService.cancelOrder(_order.orderId, 'Customer cancelled');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order cancelled successfully')),
        );
        Navigator.pop(context); // Go back to orders list
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cancelling order: $e')),
        );
      }
    }
  }

  Future<void> _reorder() async {
    try {
      final newOrderId = await _orderService.reorder(_order);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order placed successfully!')),
        );
        // Navigate to new order details
        final newOrder = await _orderService.getOrder(newOrderId);
        if (newOrder != null && mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => OrderDetailsScreen(order: newOrder),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error placing order: $e')),
        );
      }
    }
  }
}
