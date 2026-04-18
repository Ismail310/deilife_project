import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/localization/app_localizations.dart';

class CategoriesChips extends StatelessWidget {
  final String selectedCategory;
  final Function(String) onCategorySelected;

  const CategoriesChips({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  List<Map<String, String>> _getCategories(AppLocalizations? locale) {
    return [
      {
        'nameEn': 'All',
        'nameAr': 'الكل',
        'icon': '🏪',
      },
      {
        'nameEn': 'Restaurants',
        'nameAr': 'مطاعم',
        'icon': '🍔',
      },
      {
        'nameEn': 'Homemade Food',
        'nameAr': 'أطعمة منزلية',
        'icon': '🍱',
      },
      {
        'nameEn': 'Drinks',
        'nameAr': 'مشروبات',
        'icon': '☕',
      },
      {
        'nameEn': 'Desserts',
        'nameAr': 'حلويات',
        'icon': '🍰',
      },
      {
        'nameEn': 'Other',
        'nameAr': 'أخرى',
        'icon': '🔧',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final categories = _getCategories(locale);

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final categoryName = locale?.isEnglish == true
              ? category['nameEn']!
              : category['nameAr']!;
          final isSelected = selectedCategory == categoryName ||
              (selectedCategory == 'الكل' && category['nameEn'] == 'All') ||
              (selectedCategory == 'All' && category['nameAr'] == 'الكل');

          return Padding(
            padding: EdgeInsets.only(
                left: locale?.isEnglish == true ? 8 : 0,
                right: locale?.isEnglish == true ? 0 : 8),
            child: ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(category['icon']!),
                  const SizedBox(width: 6),
                  Text(
                    categoryName,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                      fontWeight:
                      isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  onCategorySelected(categoryName);
                }
              },
              selectedColor: AppColors.primary,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: isSelected ? AppColors.primary : Colors.grey.shade300,
                width: 1,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          );
        },
      ),
    );
  }
}
