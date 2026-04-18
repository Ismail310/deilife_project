import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../services/coupon_service.dart';
import '../../../models/coupon_model.dart';
import 'package:intl/intl.dart';
import '../../../widgets/skeleton_loader.dart';
import '../../../widgets/empty_state.dart';

class AvailableCouponsScreen extends StatefulWidget {
  final String? marketId;

  const AvailableCouponsScreen({
    super.key,
    this.marketId,
  });

  @override
  State<AvailableCouponsScreen> createState() => _AvailableCouponsScreenState();
}

class _AvailableCouponsScreenState extends State<AvailableCouponsScreen> {
  final CouponService _couponService = CouponService();
  List<CouponModel> _coupons = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCoupons();
  }

  Future<void> _loadCoupons() async {
    setState(() => _isLoading = true);

    try {
      final coupons = widget.marketId != null
          ? await _couponService.getMarketCoupons(widget.marketId!)
          : await _couponService.getActiveCoupons();

      if (mounted) {
        setState(() {
          _coupons = coupons;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading coupons: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _copyCouponCode(String code) {
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Coupon code "$code" copied!'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(locale?.availableCoupons ?? 'Available Coupons'),
        elevation: 0,
      ),


      body: _isLoading
          ? const ListSkeleton(itemCount: 4, itemHeight: 180)
          : RefreshIndicator(
              onRefresh: _loadCoupons,
              child: _coupons.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _coupons.length,
                      itemBuilder: (context, index) {
                        return _buildCouponCard(_coupons[index]);
                      },
                    ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return const EmptyState(
      title: 'No coupons available',
      message: 'Check back later for deals!',
      icon: Icons.local_offer_outlined,
    );
  }

  Widget _buildCouponCard(CouponModel coupon) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final daysLeft = coupon.validUntil.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppColors.primary.withOpacity(0.1),
              AppColors.secondary.withOpacity(0.05),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Discount Badge and Days Left
              Row(
                children: [
                  // Discount Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      coupon.discountType == 'percentage'
                          ? '${coupon.discountValue.toInt()}% OFF'
                          : '\$${coupon.discountValue.toStringAsFixed(0)} OFF',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Days Left
                  if (daysLeft <= 7)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: daysLeft <= 2 ? Colors.red : Colors.orange,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        daysLeft == 0
                            ? 'Expires Today'
                            : '$daysLeft ${daysLeft == 1 ? 'day' : 'days'} left',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // Description
              if (coupon.description != null && coupon.description!.isNotEmpty)
                Text(
                  coupon.description!,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),

              const SizedBox(height: 12),

              // Details
              _buildDetailRow(
                Icons.shopping_cart_outlined,
                'Min. order: \$${coupon.minOrderAmount.toStringAsFixed(2)}',
              ),
              if (coupon.maxDiscount != null) ...[
                const SizedBox(height: 6),
                _buildDetailRow(
                  Icons.trending_down,
                  'Max. discount: \$${coupon.maxDiscount!.toStringAsFixed(2)}',
                ),
              ],
              const SizedBox(height: 6),
              _buildDetailRow(
                Icons.calendar_today,
                'Valid until ${dateFormat.format(coupon.validUntil)}',
              ),
              if (coupon.usageLimit != null) ...[
                const SizedBox(height: 6),
                _buildDetailRow(
                  Icons.people_outline,
                  '${coupon.usageLimit! - coupon.usedCount} uses remaining',
                ),
              ],

              const SizedBox(height: 16),

              // Coupon Code and Copy Button
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.primary,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_offer,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        coupon.code,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _copyCouponCode(coupon.code),
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('Copy'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
            ),
          ),
        ),
      ],
    );
  }
}
