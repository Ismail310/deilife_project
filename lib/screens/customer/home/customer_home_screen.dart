import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../services/auth_service.dart';
import '../../../services/customer_service.dart';
import '../../../models/customer_model.dart';
import 'widgets/search_bar_widget.dart';
import 'widgets/categories_chips.dart';
import 'widgets/all_markets_widget.dart';
import 'widgets/offers_banner.dart';
import 'widgets/recent_orders_widget.dart';
import 'widgets/ride_booking_card.dart';
import 'widgets/todays_deals_carousel.dart';
import '../cart/customer_cart_screen.dart';
import '../markets/all_markets_list_screen.dart';
import '../notifications/notifications_screen.dart';
import '../../../widgets/skeleton_loader.dart';
import '../../../widgets/notification_badge.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final AuthService _authService = AuthService();
  final CustomerService _customerService = CustomerService();

  CustomerModel? _customer;
  bool _isLoading = true;
  String _selectedCategory = '';

  @override
  void initState() {
    super.initState();
    _loadCustomerData();
  }

  Future<void> _loadCustomerData() async {
    setState(() => _isLoading = true);

    try {
      final user = _authService.getCurrentUser();
      if (user != null) {
        final customer = await _customerService.getCustomerProfile(user.uid);
        if (mounted) {
          setState(() {
            _customer = customer;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      debugPrint('Error loading customer data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
    });
  }

  String _getFirstName() {
    if (_customer == null || _customer!.fullName.isEmpty) {
      return 'User';
    }
    return _customer!.fullName.split(' ').first;
  }



  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    if (_selectedCategory.isEmpty) {
      _selectedCategory = locale?.isEnglish == true ? 'All' : 'الكل';
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadCustomerData,
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                snap: true,
                backgroundColor: AppColors.primary,
                expandedHeight: 100,
                collapsedHeight: 100,
                flexibleSpace: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${locale?.welcome ?? 'مرحباً'}, ${_getFirstName()}! 👋',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  locale?.appTagline ??
                                      'Your Delivery & Marketplace Partner',
                                  style: TextStyle(
                                    color: Colors.white.withAlpha(229),
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          // Notification Icon
                          const NotificationBadge(),
                          // Cart Icon
                          IconButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const CustomerCartScreen(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.shopping_cart_outlined,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: _isLoading
                    ? _buildLoadingState()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),

                          // Search Bar
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: SearchBarWidget(),
                          ),

                          const SizedBox(height: 20),

                          // Categories
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              locale?.categories ?? 'التصنيفات',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          CategoriesChips(
                            selectedCategory: _selectedCategory,
                            onCategorySelected: _onCategorySelected,
                          ),

                          const SizedBox(height: 24),

                          // Todays Deals Carousel
                          const TodaysDealsCarousel(),

                          const SizedBox(height: 24),

                          // Special Offers Banner
                          const OffersBanner(),

                          const SizedBox(height: 24),

                          // Ride Booking Card
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: RideBookingCard(),
                          ),

                          const SizedBox(height: 24),

                          // All Markets
                          AllMarketsWidget(
                            selectedCategory: _selectedCategory,
                            onViewAll: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AllMarketsListScreen(
                                    selectedCategory: _selectedCategory,
                                  ),
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 24),

                          // Recent Orders
                          if (_customer != null)
                            RecentOrdersWidget(
                              customerId: _customer!.customerId,
                            ),

                          const SizedBox(height: 32),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonLoader(width: double.infinity, height: 50), // Search bar
          const SizedBox(height: 24),
          const SkeletonLoader(width: 100, height: 20), // Category title
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              4,
              (index) => const Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: SkeletonLoader(width: 80, height: 32, borderRadius: 16),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SkeletonLoader(width: double.infinity, height: 180), // Carousel
          const SizedBox(height: 24),
          const SkeletonLoader(width: double.infinity, height: 120), // Banner
          const SizedBox(height: 24),
          const SkeletonLoader(width: 150, height: 20), // Markets title
          const SizedBox(height: 12),
          Column(
            children: List.generate(
              3,
              (index) => const Padding(
                padding: EdgeInsets.only(bottom: 16.0),
                child: Row(
                  children: [
                    SkeletonLoader(width: 80, height: 80),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SkeletonLoader(width: 150, height: 16),
                          SizedBox(height: 8),
                          SkeletonLoader(width: 100, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
