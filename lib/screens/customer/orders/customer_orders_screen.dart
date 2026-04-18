import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../models/order_model.dart';
import '../../../services/order_service.dart';
import '../../../services/auth_service.dart';
import 'order_details_screen.dart';

class CustomerOrdersScreen extends StatefulWidget {
  const CustomerOrdersScreen({super.key});

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen>
    with SingleTickerProviderStateMixin {
  final OrderService _orderService = OrderService();
  final AuthService _authService = AuthService();

  late TabController _tabController;
  List<OrderModel> _allOrders = [];
  List<OrderModel> _filteredOrders = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    setState(() {
      switch (_tabController.index) {
        case 0:
          _selectedFilter = 'all';
          break;
        case 1:
          _selectedFilter = 'active';
          break;
        case 2:
          _selectedFilter = 'delivered';
          break;
        case 3:
          _selectedFilter = 'cancelled';
          break;
      }
      _applyFilter();
    });
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);

    try {
      final user = _authService.getCurrentUser();
      if (user != null) {
        final orders = await _orderService.getCustomerOrders(user.uid);
        if (mounted) {
          setState(() {
            _allOrders = orders;
            _applyFilter();
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading orders: $e')),
        );
      }
    }
  }

  void _applyFilter() {
    switch (_selectedFilter) {
      case 'all':
        _filteredOrders = _allOrders;
        break;
      case 'active':
        _filteredOrders = _allOrders.where((o) => o.isActive).toList();
        break;
      case 'delivered':
        _filteredOrders = _allOrders.where((o) => o.isDelivered).toList();
        break;
      case 'cancelled':
        _filteredOrders = _allOrders.where((o) => o.isCancelled).toList();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(locale?.myOrders ?? 'My Orders'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(text: locale?.all ?? 'All'),
            Tab(text: locale?.active ?? 'Active'),
            Tab(text: locale?.delivered ?? 'Delivered'),
            Tab(text: locale?.cancelled ?? 'Cancelled'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadOrders,
              child: _filteredOrders.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _filteredOrders.length,
                      itemBuilder: (context, index) {
                        return _buildOrderCard(_filteredOrders[index]);
                      },
                    ),
            ),
    );
  }

  Widget _buildEmptyState() {
    final locale = AppLocalizations.of(context);
    String message;
    IconData icon;

    switch (_selectedFilter) {
      case 'active':
        message = locale?.noActiveOrders ?? 'No active orders';
        icon = Icons.shopping_bag_outlined;
        break;
      case 'delivered':
        message = locale?.noDeliveredOrders ?? 'No delivered orders';
        icon = Icons.check_circle_outline;
        break;
      case 'cancelled':
        message = locale?.noCancelledOrders ?? 'No cancelled orders';
        icon = Icons.cancel_outlined;
        break;
      default:
        message = locale?.noOrders ?? 'No orders yet';
        icon = Icons.shopping_cart_outlined;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            locale?.startShoppingOrders ?? 'Start shopping to see orders here',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final locale = AppLocalizations.of(context);
    final statusColor = _getStatusColor(order.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _navigateToOrderDetails(order),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Order ID and Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${locale?.order ?? 'Order'} #${order.orderId.substring(0, 8)}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _orderService.getOrderStatusText(order.status),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Items count
              Text(
                '${order.items.length} ${order.items.length == 1 ? (locale?.item ?? 'item') : (locale?.items ?? 'items')}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),

              // Total amount
              Text(
                '${locale?.total ?? 'Total'}: ${order.total.toStringAsFixed(2)} ${locale?.sar ?? 'SAR'}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),

              // Date
              Text(
                _formatDate(order.createdAt),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),

              // Action buttons
              if (order.isActive || order.isCompleted) ...[
                const Divider(height: 24),
                Row(
                  children: [
                    if (_orderService.canCancelOrder(order))
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showCancelDialog(order),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                          ),
                          child: Text(locale?.cancel ?? 'Cancel'),
                        ),
                      ),
                    if (_orderService.canCancelOrder(order) &&
                        _orderService.canReorder(order))
                      const SizedBox(width: 12),
                    if (_orderService.canReorder(order))
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _reorder(order),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(locale?.reorder ?? 'Reorder'),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today, ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday, ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _navigateToOrderDetails(OrderModel order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailsScreen(order: order),
      ),
    ).then((_) => _loadOrders()); // Reload after returning
  }

  Future<void> _showCancelDialog(OrderModel order) async {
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
      await _cancelOrder(order);
    }
  }

  Future<void> _cancelOrder(OrderModel order) async {
    try {
      await _orderService.cancelOrder(order.orderId, 'Customer cancelled');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order cancelled successfully')),
        );
        _loadOrders();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cancelling order: $e')),
        );
      }
    }
  }

  Future<void> _reorder(OrderModel order) async {
    try {
      final newOrderId = await _orderService.reorder(order);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order placed successfully!')),
        );
        _loadOrders();
        // Navigate to new order details
        final newOrder = await _orderService.getOrder(newOrderId);
        if (newOrder != null && mounted) {
          _navigateToOrderDetails(newOrder);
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
