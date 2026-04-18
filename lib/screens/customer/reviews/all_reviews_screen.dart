import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../services/review_service.dart';
import '../../../services/auth_service.dart';
import '../../../models/review_model.dart';
import '../../../models/rating_model.dart';
import 'widgets/review_card.dart';
import 'widgets/rating_summary.dart';

class AllReviewsScreen extends StatefulWidget {
  final String targetId;
  final String targetType; // 'market' or 'product'
  final String targetName;

  const AllReviewsScreen({
    super.key,
    required this.targetId,
    required this.targetType,
    required this.targetName,
  });

  @override
  State<AllReviewsScreen> createState() => _AllReviewsScreenState();
}

class _AllReviewsScreenState extends State<AllReviewsScreen> {
  final ReviewService _reviewService = ReviewService();
  final AuthService _authService = AuthService();

  String _sortBy = 'recent';
  int? _filterRating;
  List<ReviewModel> _reviews = [];
  RatingModel? _ratingModel;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final reviews = await _reviewService.getReviews(
        targetId: widget.targetId,
        sortBy: _sortBy,
        minRating: _filterRating,
      );

      final rating = await _reviewService.getRating(
        widget.targetId,
        widget.targetType,
      );

      if (mounted) {
        setState(() {
          _reviews = reviews;
          _ratingModel = rating;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading reviews: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sort By',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...[
              {'value': 'recent', 'label': 'Most Recent'},
              {'value': 'helpful', 'label': 'Most Helpful'},
              {'value': 'rating_high', 'label': 'Highest Rating'},
              {'value': 'rating_low', 'label': 'Lowest Rating'},
            ].map((option) {
              final isSelected = _sortBy == option['value'];
              return ListTile(
                title: Text(option['label']!),
                trailing: isSelected
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() {
                    _sortBy = option['value']!;
                  });
                  Navigator.pop(context);
                  _loadData();
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter by Rating',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('All Ratings'),
              trailing: _filterRating == null
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () {
                setState(() {
                  _filterRating = null;
                });
                Navigator.pop(context);
                _loadData();
              },
            ),
            ...List.generate(5, (index) {
              final rating = 5 - index;
              final isSelected = _filterRating == rating;
              return ListTile(
                title: Row(
                  children: [
                    ...List.generate(
                      rating,
                      (i) => const Icon(Icons.star, size: 16, color: Colors.amber),
                    ),
                    const SizedBox(width: 8),
                    Text('$rating Stars'),
                  ],
                ),
                trailing: isSelected
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() {
                    _filterRating = rating;
                  });
                  Navigator.pop(context);
                  _loadData();
                },
              );
            }),
          ],
        ),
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
        title: Text(locale?.reviews ?? 'Reviews'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: _showSortOptions,
          ),
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.filter_list),
                if (_filterRating != null)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: _showFilterOptions,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: _reviews.isEmpty
                  ? _buildEmptyState()
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Rating Summary
                        if (_ratingModel != null && _ratingModel!.hasRatings)
                          RatingSummary(rating: _ratingModel!),
                        
                        const SizedBox(height: 24),

                        // Reviews Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_reviews.length} ${_reviews.length == 1 ? 'Review' : 'Reviews'}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_filterRating != null)
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _filterRating = null;
                                  });
                                  _loadData();
                                },
                                child: const Text('Clear Filter'),
                              ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Reviews List
                        ..._reviews.map((review) => ReviewCard(
                              review: review,
                              onHelpful: () => _markAsHelpful(review.reviewId),
                            )),
                      ],
                    ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.rate_review_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No reviews yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Be the first to review!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _markAsHelpful(String reviewId) async {
    try {
      final user = _authService.getCurrentUser();
      if (user == null) return;

      await _reviewService.markAsHelpful(reviewId, user.uid);
      await _loadData(); // Reload to show updated helpful count
    } catch (e) {
      debugPrint('Error marking as helpful: $e');
    }
  }
}
