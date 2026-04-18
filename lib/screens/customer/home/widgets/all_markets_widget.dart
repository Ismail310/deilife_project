import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../models/market_model.dart';
import '../../markets/market_details_screen.dart';
import '../../../../widgets/skeleton_loader.dart';
import '../../../../widgets/empty_state.dart';

class AllMarketsWidget extends StatelessWidget {
  final String selectedCategory;
  final VoidCallback? onViewAll;

  const AllMarketsWidget({
    super.key,
    required this.selectedCategory,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                locale?.allMarkets ?? '🏬 جميع المتاجر',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: onViewAll,
                child: Text(
                  locale?.viewAll ?? 'عرض الكل',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),



        // Markets Grid
        StreamBuilder<QuerySnapshot>(
          stream: _getMarketsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: 4,
                  itemBuilder: (context, index) {
                    return const CardSkeleton(width: double.infinity, height: 200);
                  },
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return EmptyState(
                title: locale?.noMarketsFound ?? 'لا توجد متاجر',
                icon: Icons.store_outlined,
                isSmall: true,
              );
            }

            final markets = snapshot.data!.docs
                .map((doc) => MarketModel.fromSnapshot(doc))
                .toList();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.8,
                ),
                itemCount: markets.length > 6 ? 6 : markets.length,
                itemBuilder: (context, index) {
                  final market = markets[index];
                  return _buildMarketCard(context, market, locale);
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Stream<QuerySnapshot> _getMarketsStream() {
    Query query = FirebaseFirestore.instance
        .collection('markets')
        .where('isVerified', isEqualTo: true);

    if (selectedCategory != 'All' && selectedCategory != 'الكل') {
      query = query.where('category', isEqualTo: selectedCategory);
    }

    return query.limit(6).snapshots();
  }

  Widget _buildMarketCard(BuildContext context, MarketModel market,
      AppLocalizations? locale) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  MarketDetailsScreen(
                    marketId: market.uid,
                  ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Market Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: market.logoURL != null && market.logoURL!.isNotEmpty
                  ? Image.network(
                market.logoURL!,
                height: 100,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 100,
                    color: Colors.grey[200],
                    child: const Icon(
                      Icons.store,
                      size: 48,
                      color: Colors.grey,
                    ),
                  );
                },
              )
                  : Container(
                height: 100,
                color: Colors.grey[200],
                child: const Icon(
                  Icons.store,
                  size: 48,
                  color: Colors.grey,
                ),
              ),
            ),

            // Market Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Market Name
                    Text(
                      market.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // Rating
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 14,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          market.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Status
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: market.isVerified
                                ? AppColors.success.withValues(alpha: 0.1)
                                : Colors.grey.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            market.isVerified
                                ? (locale?.open ?? 'مفتوح')
                                : (locale?.closed ?? 'مغلق'),
                            style: TextStyle(
                              fontSize: 10,
                              color: market.isVerified
                                  ? AppColors.success
                                  : Colors.grey,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // Category
                    Text(
                      market.category,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
