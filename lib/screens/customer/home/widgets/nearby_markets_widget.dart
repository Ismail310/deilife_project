import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/colors.dart';
import '../../../../models/market_model.dart';
import '../../markets/market_details_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class NearbyMarketsWidget extends StatelessWidget {
  final String selectedCategory;

  const NearbyMarketsWidget({
    super.key,
    required this.selectedCategory,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _getMarketsStream(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildError();
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoading();
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmpty();
        }

        final markets = snapshot.data!.docs
            .map((doc) => MarketModel.fromSnapshot(doc))
            .where((market) => market.isVerified)
            .toList();

        if (markets.isEmpty) {
          return _buildEmpty();
        }

        return SizedBox(
          height: 240,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: markets.length > 10 ? 10 : markets.length,
            itemBuilder: (context, index) {
              return _MarketCard(market: markets[index]);
            },
          ),
        );
      },
    );
  }

  Stream<QuerySnapshot> _getMarketsStream() {
    Query query = FirebaseFirestore.instance
        .collection('markets')
        .where('isVerified', isEqualTo: true);

    // Filter by category if not "All"
    if (selectedCategory != 'الكل' && selectedCategory != 'All') {
      query = query.where('category', isEqualTo: selectedCategory);
    }

    return query.limit(10).snapshots();
  }

  Widget _buildLoading() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(32),
      child: const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildError() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(32),
      child: const Center(
        child: Text(
          'Failed to load markets',
          style: TextStyle(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      height: 200,
      padding: const EdgeInsets.all(32),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.store_outlined,
              size: 48,
              color: Colors.grey,
            ),
            SizedBox(height: 12),
            Text(
              'No markets available',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarketCard extends StatelessWidget {
  final MarketModel market;

  const _MarketCard({required this.market});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(left: 12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: () {
            // TODO: Navigate to market details
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MarketDetailsScreen(marketId: market.uid),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Market Image
              ClipRRect(
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
                child: market.coverURL != null && market.coverURL!.isNotEmpty
                    ? CachedNetworkImage(
                  imageUrl: market.coverURL!,
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) =>
                      Container(
                        height: 120,
                        color: Colors.grey[200],
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                  errorWidget: (context, url, error) =>
                      Container(
                        height: 120,
                        color: Colors.grey[200],
                        child: const Icon(Icons.store, size: 48),
                      ),
                )
                    : Container(
                  height: 120,
                  color: Colors.grey[200],
                  child: const Icon(Icons.store, size: 48),
                ),
              ),

              // Market Info
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name & Status
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            market.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        _buildStatusBadge(),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Category
                    Text(
                      market.category,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Rating & Distance
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          market.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '~2.5 km', // TODO: Calculate real distance
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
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

  Widget _buildStatusBadge() {
    if (!market.isOpen) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.red[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text(
          'Closed',
          style: TextStyle(
            fontSize: 10,
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.green[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Open',
        style: TextStyle(
          fontSize: 10,
          color: Colors.green,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
