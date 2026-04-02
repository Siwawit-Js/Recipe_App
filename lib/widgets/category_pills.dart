import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CategoryPills extends StatelessWidget {
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const CategoryPills({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  static const List<Map<String, String>> _categories = [
    {'key': 'all', 'label': 'ทั้งหมด'},
    {'key': 'breakfast', 'label': 'อาหารเช้า'},
    {'key': 'thai', 'label': 'อาหารไทย'},
    {'key': 'healthy', 'label': 'สุขภาพ'},
    {'key': 'dessert', 'label': 'ของหวาน'},
    {'key': 'drinks', 'label': 'เครื่องดื่ม'},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isActive = selectedCategory == cat['key'];

          return GestureDetector(
            onTap: () => onCategorySelected(cat['key']!),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? AppColors.brand : AppColors.surface,
                borderRadius: BorderRadius.circular(AppShape.buttonRadius),
                border: Border.all(
                  color: isActive ? AppColors.brand : AppColors.border,
                  width: 1,
                ),
              ),
              child: Text(
                cat['label']!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isActive ? Colors.white : AppColors.mid,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
