import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';

class SearchSuggestionItem extends StatelessWidget {
  final String query;
  final bool isHistory;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const SearchSuggestionItem({
    super.key,
    required this.query,
    this.isHistory = false,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Icon(
              isHistory ? Icons.history : Icons.search,
              color: Colors.grey[600],
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                query,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (isHistory && onDelete != null)
              IconButton(
                icon: Icon(
                  Icons.close,
                  color: Colors.grey[400],
                  size: 20,
                ),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
          ],
        ),
      ),
    );
  }
}
