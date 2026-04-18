import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../models/market_model.dart';
import '../../../services/market_service.dart';
import 'edit_market_profile_screen.dart';

class MarketProfileViewScreen extends StatelessWidget {
  const MarketProfileViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final marketService = MarketService();

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text('معلومات المتجر'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditMarketProfileScreen(),
                ),
              );
              // Refresh if edited
              if (result == true) {
                // Stream will auto-update
              }
            },
            tooltip: 'تعديل',
          ),
        ],
      ),
      body: StreamBuilder<MarketModel?>(
        stream: marketService.getMarketStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'حدث خطأ في تحميل البيانات',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          final market = snapshot.data;
          if (market == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.store_outlined,
                    size: 64,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'لم يتم العثور على المتجر',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Cover Image with Logo
                _buildHeaderSection(context, market),

                const SizedBox(height: 16),

                // Market Info Cards
                _buildInfoSection(market),

                const SizedBox(height: 16),

                // Stats Section
                _buildStatsSection(market),

                const SizedBox(height: 16),

                // Edit Button
                _buildEditButton(context),

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, MarketModel market) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Cover Image
        Container(
          width: double.infinity,
          height: 200,
          decoration: BoxDecoration(
            color: AppColors.primary,
            image: market.coverURL != null
                ? DecorationImage(
              image: NetworkImage(market.coverURL!),
              fit: BoxFit.cover,
            )
                : null,
          ),
          child: market.coverURL == null
              ? Center(
            child: Icon(
              Icons.image,
              size: 64,
              color: Colors.white.withOpacity(0.5),
            ),
          )
              : null,
        ),

        // Logo (overlapping)
        Positioned(
          bottom: -40,
          right: 16,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              image: market.logoURL != null
                  ? DecorationImage(
                image: NetworkImage(market.logoURL!),
                fit: BoxFit.cover,
              )
                  : null,
            ),
            child: market.logoURL == null
                ? Icon(
              Icons.store,
              size: 48,
              color: AppColors.primary,
            )
                : null,
          ),
        ),

        // Verification Badge
        if (market.isVerified)
          Positioned(
            top: 16,
            left: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.success,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.verified,
                    color: Colors.white,
                    size: 16,
                  ),
                  SizedBox(width: 4),
                  Text(
                    'موثق',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildInfoSection(MarketModel market) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 48), // Space for logo overlap

          // Name and Rating
          Row(
            children: [
              Expanded(
                child: Text(
                  market.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Rating
          Row(
            children: [
              const Icon(Icons.star, color: AppColors.accent, size: 20),
              const SizedBox(width: 4),
              Text(
                market.rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: market.isOpen
                      ? AppColors.success.withOpacity(0.1)
                      : AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      market.isOpen ? Icons.check_circle : Icons.cancel,
                      size: 16,
                      color: market.isOpen ? AppColors.success : AppColors
                          .error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      market.isOpen ? 'مفتوح' : 'مغلق',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: market.isOpen ? AppColors.success : AppColors
                            .error,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Description Card
          _buildInfoCard(
            icon: Icons.description,
            title: 'الوصف',
            content: market.description,
          ),
          const SizedBox(height: 12),

          // Address Card
          _buildInfoCard(
            icon: Icons.location_on,
            title: 'العنوان',
            content: market.address,
          ),
          const SizedBox(height: 12),

          // Phone Card
          _buildInfoCard(
            icon: Icons.phone,
            title: 'رقم الهاتف',
            content: market.phone,
          ),
          const SizedBox(height: 12),

          // Category Card
          _buildInfoCard(
            icon: Icons.store,
            title: 'نوع المتجر',
            content: _getCategoryName(market.category),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(MarketModel market) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.analytics, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text(
                  'الإحصائيات',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.inventory_2,
                    label: 'المنتجات',
                    value: '${market.categories.length}',
                    color: AppColors.info,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatItem(
                    icon: Icons.star,
                    label: 'التقييم',
                    value: market.rating.toStringAsFixed(1),
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ElevatedButton.icon(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const EditMarketProfileScreen(),
            ),
          );
          if (result == true) {
            // Success
          }
        },
        icon: const Icon(Icons.edit),
        label: const Text('تعديل المعلومات'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  String _getCategoryName(String category) {
    switch (category) {
      case 'restaurant':
        return 'مطعم';
      case 'home_cook':
        return 'طاهي منزلي';
      case 'store':
        return 'متجر';
      default:
        return category;
    }
  }
}
