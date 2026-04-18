import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../models/market_model.dart';
import 'market_details_screen.dart';

class AllMarketsListScreen extends StatefulWidget {
  final String selectedCategory;

  const AllMarketsListScreen({
    super.key,
    required this.selectedCategory,
  });

  @override
  State<AllMarketsListScreen> createState() => _AllMarketsListScreenState();
}

class _AllMarketsListScreenState extends State<AllMarketsListScreen> {
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.selectedCategory;
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: Text(locale?.allMarkets ?? 'All Markets'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Category Filter
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildCategoryChip(locale?.allCategories ?? 'All', 'All'),
                _buildCategoryChip(
                    '🍱 ${locale?.homemadeFood ?? 'Homemade Food'}',
                    'أطعمة منزلية'),
                _buildCategoryChip(
                    '🍔 ${locale?.restaurants ?? 'Restaurants'}', 'مطاعم'),
                _buildCategoryChip('☕ ${locale?.cafes ?? 'Cafes'}', 'مقاهي'),
                _buildCategoryChip(
                    '🧁 ${locale?.desserts ?? 'Desserts'}', 'حلويات'),
                _buildCategoryChip(
                    '🧺 ${locale?.groceries ?? 'Groceries'}', 'بقالة'),
                _buildCategoryChip(
                    '🏠 ${locale?.household ?? 'Household'}', 'أدوات منزلية'),
                _buildCategoryChip(locale?.other ?? 'Other', 'أخرى'),
              ],
            ),
          ),

          // Markets Grid
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _getMarketsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.store_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          locale?.noMarketsFound ?? 'No markets found',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final markets = snapshot.data!.docs
                    .map((doc) => MarketModel.fromSnapshot(doc))
                    .toList();

                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: markets.length,
                  itemBuilder: (context, index) {
                    final market = markets[index];
                    return _buildMarketCard(market, locale);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, String value) {
    final isSelected = _selectedCategory == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = value;
          });
        },
        backgroundColor: Colors.white,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Stream<QuerySnapshot> _getMarketsStream() {
    Query query = FirebaseFirestore.instance
        .collection('markets')
        .where('isVerified', isEqualTo: true);

    if (_selectedCategory != 'All' && _selectedCategory != 'الكل') {
      query = query.where('category', isEqualTo: _selectedCategory);
    }

    return query.snapshots();
  }

  Widget _buildMarketCard(MarketModel market, AppLocalizations? locale) {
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
                        Expanded(
                          child: Container(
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
                                  ? (locale?.open ?? 'Open')
                                  : (locale?.closed ?? 'Closed'),
                              style: TextStyle(
                                fontSize: 10,
                                color: market.isVerified
                                    ? AppColors.success
                                    : Colors.grey,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
