import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../services/search_service.dart';
import '../../../services/auth_service.dart';
import '../../../models/search_history_model.dart';
import 'search_results_screen.dart';
import 'widgets/search_suggestion_item.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final SearchService _searchService = SearchService();
  final AuthService _authService = AuthService();
  final TextEditingController _searchController = TextEditingController();

  List<SearchHistoryModel> _searchHistory = [];
  List<String> _suggestions = [];
  bool _isLoadingHistory = true;
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSearchHistory() async {
    setState(() => _isLoadingHistory = true);

    try {
      final user = _authService.getCurrentUser();
      if (user != null) {
        final history = await _searchService.getSearchHistory(user.uid);
        if (mounted) {
          setState(() {
            _searchHistory = history;
            _isLoadingHistory = false;
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading search history: $e');
      if (mounted) {
        setState(() => _isLoadingHistory = false);
      }
    }
  }

  Future<void> _loadSuggestions(String query) async {
    try {
      final user = _authService.getCurrentUser();
      if (user != null) {
        final suggestions =
            await _searchService.getSearchSuggestions(user.uid, query);
        if (mounted) {
          setState(() {
            _suggestions = suggestions;
            _showSuggestions = true;
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading suggestions: $e');
    }
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) return;

    // Save to history
    final user = _authService.getCurrentUser();
    if (user != null) {
      _searchService.saveSearchHistory(user.uid, query, 'all');
    }

    // Navigate to results
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchResultsScreen(query: query),
      ),
    );
  }

  Future<void> _clearHistory() async {
    try {
      final user = _authService.getCurrentUser();
      if (user != null) {
        await _searchService.clearSearchHistory(user.uid);
        await _loadSearchHistory();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Search history cleared')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _deleteHistoryItem(String searchId) async {
    try {
      await _searchService.deleteSearchHistory(searchId);
      await _loadSearchHistory();
    } catch (e) {
      debugPrint('Error deleting history: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: Text(locale?.search ?? 'Search'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: locale?.searchMarketsProducts ?? 'Search markets, products...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _showSuggestions = false;
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withOpacity(0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              onChanged: (value) {
                setState(() {});
                if (value.isNotEmpty) {
                  _loadSuggestions(value);
                } else {
                  setState(() => _showSuggestions = false);
                }
              },
              onSubmitted: _performSearch,
            ),
          ),

          // Content
          Expanded(
            child: _showSuggestions && _suggestions.isNotEmpty
                ? _buildSuggestions()
                : _buildSearchHistory(),
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = _suggestions[index];
        return SearchSuggestionItem(
          query: suggestion,
          onTap: () {
            _searchController.text = suggestion;
            _performSearch(suggestion);
          },
        );
      },
    );
  }

  Widget _buildSearchHistory() {
    if (_isLoadingHistory) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_searchHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Start searching for markets and products',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Searches',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: _clearHistory,
                child: const Text('Clear All'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _searchHistory.length,
            itemBuilder: (context, index) {
              final history = _searchHistory[index];
              return SearchSuggestionItem(
                query: history.query,
                isHistory: true,
                onTap: () {
                  _searchController.text = history.query;
                  _performSearch(history.query);
                },
                onDelete: () => _deleteHistoryItem(history.searchId),
              );
            },
          ),
        ),
      ],
    );
  }
}
