import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/providers/cart_provider.dart';
import '../../../models/address_model.dart';
import '../../../models/order_model.dart';
import '../../../models/coupon_model.dart';
import '../../../services/coupon_service.dart';
import '../address/address_list_screen.dart';
import '../coupons/available_coupons_screen.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final CouponService _couponService = CouponService();
  final TextEditingController _couponController = TextEditingController();
  
  AddressModel? _selectedAddress;
  String _paymentMethod = 'cash';
  bool _isLoading = false;
  CouponModel? _appliedCoupon;
  double _discount = 0.0;
  bool _isValidatingCoupon = false;

  @override
  void initState() {
    super.initState();
    _loadDefaultAddress();
  }

  Future<void> _loadDefaultAddress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('addresses')
          .where('isDefault', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        setState(() {
          _selectedAddress = AddressModel.fromSnapshot(snapshot.docs.first);
        });
      }
    }
  }

  Future<void> _placeOrder() async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final locale = AppLocalizations.of(context);

    if (_selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(locale?.selectAddress ?? 'Please select an address')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('User not logged in');

      final orderId = const Uuid().v4();
      final deliveryFee = 5.0;
      final total = cart.subtotal + deliveryFee - _discount;

      final order = OrderModel(
        orderId: orderId,
        customerId: user.uid,
        marketId: cart.marketId!,
        items: cart.items.map((item) => OrderItemModel(
          productId: item.productId,
          name: item.name,
          quantity: item.quantity,
          price: item.finalPrice,
        )).toList(),
        subtotal: cart.subtotal,
        deliveryFee: deliveryFee,
        total: total,
        status: 'pending',
        pickupLocation: null,
        deliveryLocation: _selectedAddress!.location,
        pickupAddress: '',
        deliveryAddress: _selectedAddress!.fullDisplayAddress,
        paymentMethod: _paymentMethod,
        paymentStatus: _paymentMethod == 'paypal' ? 'completed' : 'pending',
        createdAt: DateTime.now(),
      );

      await FirebaseFirestore.instance
          .collection('orders')
          .doc(orderId)
          .set(order.toMap());

      cart.clearCart();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => OrderSuccessScreen(orderId: orderId),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: Text(locale?.checkout ?? 'Checkout'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Address Section
            _buildSectionHeader(locale?.deliveryAddress ?? 'Delivery Address'),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: const Icon(Icons.location_on, color: AppColors.primary),
                title: Text(
                  _selectedAddress?.displayLabel ?? (locale?.selectAddress ?? 'Select Address'),
                  style: TextStyle(
                    fontWeight: _selectedAddress != null ? FontWeight.bold : FontWeight.normal,
                    color: _selectedAddress != null ? Colors.black : Colors.grey,
                  ),
                ),
                subtitle: _selectedAddress != null
                    ? Text(
                        _selectedAddress!.fullDisplayAddress,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      )
                    : null,
                trailing: TextButton(
                  onPressed: () async {
                    final result = await Navigator.push<AddressModel>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddressListScreen(selectMode: true),
                      ),
                    );
                    if (result != null) {
                      setState(() => _selectedAddress = result);
                    }
                  },
                  child: Text(locale?.change ?? 'Change'),
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Payment Method
            _buildSectionHeader(locale?.paymentMethod ?? 'Payment Method'),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: 'cash',
                    groupValue: _paymentMethod,
                    onChanged: (value) => setState(() => _paymentMethod = value!),
                    title: Text(locale?.cashOnDelivery ?? 'Cash on Delivery'),
                    secondary: const Icon(Icons.money),
                    activeColor: AppColors.primary,
                  ),
                  const Divider(height: 1),
                  RadioListTile<String>(
                    value: 'paypal',
                    groupValue: _paymentMethod,
                    onChanged: (value) => setState(() => _paymentMethod = value!),
                    title: const Text('PayPal'),
                    secondary: const Icon(Icons.payment),
                    activeColor: AppColors.primary,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Coupon Section
            _buildSectionHeader(locale?.applyCoupon ?? 'Apply Coupon'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  if (_appliedCoupon == null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _couponController,
                            decoration: InputDecoration(
                              hintText: locale?.enterCouponCode ?? 'Enter coupon code',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                            ),
                            textCapitalization: TextCapitalization.characters,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _isValidatingCoupon ? null : _validateCoupon,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                          child: _isValidatingCoupon
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(locale?.apply ?? 'Apply'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AvailableCouponsScreen(),
                          ),
                        ).then((selectedCode) {
                          if (selectedCode != null) {
                            _couponController.text = selectedCode;
                            _validateCoupon();
                          }
                        });
                      },
                      icon: const Icon(Icons.local_offer),
                      label: Text(locale?.viewAvailableCoupons ?? 'View Available Coupons'),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _appliedCoupon!.code,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                                Text(
                                  '${locale?.saved ?? 'Saved'} \$${_discount.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: _removeCoupon,
                            icon: const Icon(Icons.close, color: Colors.red),
                            tooltip: locale?.remove ?? 'Remove',
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Order Summary
            _buildSectionHeader(locale?.orderSummary ?? 'Order Summary'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(locale?.subtotal ?? 'Subtotal'),
                      Text('\$${cart.subtotal.toStringAsFixed(2)}'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(locale?.deliveryFee ?? 'Delivery Fee'),
                      const Text('\$5.00'),
                    ],
                  ),
                  if (_discount > 0) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          locale?.discount ?? 'Discount',
                          style: const TextStyle(color: Colors.green),
                        ),
                        Text(
                          '-\$${_discount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        locale?.total ?? 'Total',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        '\$${(cart.subtotal + 5.0 - _discount).toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Place Order Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        locale?.placeOrder ?? 'Place Order',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }

  Future<void> _validateCoupon() async {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final code = _couponController.text.trim();

    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a coupon code')),
      );
      return;
    }

    setState(() => _isValidatingCoupon = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      final result = await _couponService.validateCoupon(
        code: code,
        orderAmount: cart.subtotal + 5.0,
        marketId: cart.marketId,
        customerId: user?.uid,
      );

      if (mounted) {
        if (result['valid'] == true) {
          setState(() {
            _appliedCoupon = result['coupon'];
            _discount = result['discount'];
            _isValidatingCoupon = false;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message']),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          setState(() => _isValidatingCoupon = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message']),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isValidatingCoupon = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _removeCoupon() {
    setState(() {
      _appliedCoupon = null;
      _discount = 0.0;
      _couponController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Coupon removed'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }
}
