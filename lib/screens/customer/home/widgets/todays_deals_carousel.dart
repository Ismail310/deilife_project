import 'package:flutter/material.dart';
import 'dart:async';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../models/product_model.dart';
import '../../../../services/product_service.dart';

class TodaysDealsCarousel extends StatefulWidget {
  const TodaysDealsCarousel({super.key});

  @override
  State<TodaysDealsCarousel> createState() => _TodaysDealsCarouselState();
}

class _TodaysDealsCarouselState extends State<TodaysDealsCarousel> {
  final ProductService _productService = ProductService();
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _timer;
  int _totalPages = 0;
  List<ProductModel>? _cachedDeals;

  @override
  void initState() {
    super.initState();
    // Don't start auto-scroll immediately
  }

  void _startAutoScroll() {
    _timer?.cancel();
    if (_totalPages <= 1) return; // Don't auto-scroll if only one item

    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_pageController.hasClients && _totalPages > 0) {
        final nextPage = (_currentPage + 1) % _totalPages;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            locale?.todaysDeals ?? '🔥 Today\'s Deals',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Carousel
        StreamBuilder<List<ProductModel>>(
          stream: _productService.getTodaysDeals(limit: 5),
          builder: (context, snapshot) {
            // Only update cache if data actually changed
            if (snapshot.hasData && snapshot.data!.isNotEmpty) {
              if (_cachedDeals == null ||
                  _cachedDeals!.length != snapshot.data!.length ||
                  _cachedDeals!.first.productId !=
                      snapshot.data!.first.productId) {
                _totalPages = snapshot.data!.length;
                _cachedDeals = snapshot.data;

                // Only start auto-scroll once
                if (_timer == null || !_timer!.isActive) {
                  _startAutoScroll();
                }
              }
            }

            if (snapshot.connectionState == ConnectionState.waiting &&
                _cachedDeals == null) {
              return _buildLoading();
            }

            // Use cached data to prevent rebuilds
            final deals = _cachedDeals ?? snapshot.data;
            if (deals == null || deals.isEmpty) {
              return _buildEmpty(locale);
            }

            return Column(
              children: [
                SizedBox(
                  height: 220,
                  child: PageView.builder(
                    key: PageStorageKey('todays_deals_carousel'),
                    controller: _pageController,
                    onPageChanged: (page) {
                      setState(() {
                        _currentPage = page % deals.length;
                      });
                    },
                    itemCount: deals.length,
                    itemBuilder: (context, index) {
                      final deal = deals[index];
                      return _buildDealCard(deal, locale);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                // Page Indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    deals.length,
                        (index) =>
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: index == _currentPage ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: index == _currentPage
                                ? AppColors.primary
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildDealCard(ProductModel deal, AppLocalizations? locale) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: () {
            // TODO: Navigate to product details
            debugPrint('Deal tapped: ${deal.name}');
          },
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Product Image
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: deal.images.isNotEmpty
                    ? Image.network(
                  deal.images.first,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildPlaceholderImage();
                  },
                )
                    : _buildPlaceholderImage(),
              ),

              // Gradient Overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withAlpha(70),
                      ],
                    ),
                  ),
                ),
              ),

              // Content
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Discount Badge
                    if (deal.hasDiscount)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${deal.calculatedDiscountPercentage}% ${locale
                              ?.off ?? 'OFF'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),

                    // Product Name
                    Text(
                      deal.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),

                    // Price
                    Row(
                      children: [
                        Text(
                          '${deal.finalPrice.toStringAsFixed(2)} ${locale
                              ?.sar ?? 'SAR'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (deal.hasDiscount) ...[
                          const SizedBox(width: 8),
                          Text(
                            '${deal.price.toStringAsFixed(2)} ${locale?.sar ??
                                'SAR'}',
                            style: TextStyle(
                              color: Colors.white.withAlpha(140),
                              fontSize: 16,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Countdown Timer (if deal has end date)
                    if (deal.dealEndsAt != null)
                      _CountdownTimer(
                        endDate: deal.dealEndsAt!,
                        locale: locale,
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

  Widget _buildPlaceholderImage() {
    return Container(
      height: 220,
      width: double.infinity,
      color: Colors.grey[200],
      child: const Center(
        child: Icon(
          Icons.shopping_bag_outlined,
          size: 64,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Container(
      height: 220,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildEmpty(AppLocalizations? locale) {
    return Container(
      height: 220,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.local_offer_outlined,
                size: 48,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 8),
              Text(
                locale?.noProductsFound ?? 'No deals available',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Countdown Timer Widget
class _CountdownTimer extends StatefulWidget {
  final DateTime endDate;
  final AppLocalizations? locale;

  const _CountdownTimer({
    required this.endDate,
    required this.locale,
  });

  @override
  State<_CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<_CountdownTimer> {
  Timer? _timer;
  Duration _remainingTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateRemainingTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateRemainingTime();
    });
  }

  void _updateRemainingTime() {
    final now = DateTime.now();
    final remaining = widget.endDate.difference(now);

    if (remaining.isNegative) {
      _timer?.cancel();
      setState(() {
        _remainingTime = Duration.zero;
      });
    } else {
      setState(() {
        _remainingTime = remaining;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_remainingTime == Duration.zero) {
      return const SizedBox.shrink();
    }

    final hours = _remainingTime.inHours;
    final minutes = _remainingTime.inMinutes % 60;
    final seconds = _remainingTime.inSeconds % 60;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withAlpha(140),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.access_time,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          Text(
            '${widget.locale?.endsIn ?? 'Ends in'} ${hours.toString().padLeft(
                2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds
                .toString().padLeft(2, '0')}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
