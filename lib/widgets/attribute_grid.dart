import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AttributeGrid extends StatelessWidget {
  final int cookTimeMinutes;
  final int calories;
  final String difficulty;
  final int servings;
  final double proteinG;
  final bool isGlutenFree;

  const AttributeGrid({
    super.key,
    required this.cookTimeMinutes,
    required this.calories,
    required this.difficulty,
    required this.servings,
    required this.proteinG,
    required this.isGlutenFree,
  });

  String _difficultyLabel(String d) {
    switch (d) {
      case 'easy':
        return 'ง่าย';
      case 'medium':
        return 'ปานกลาง';
      case 'hard':
        return 'ยาก';
      default:
        return d;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      _AttrItem(emoji: '⏱', value: '$cookTimeMinutes นาที'),
      _AttrItem(emoji: '🔥', value: '$calories kcal'),
      _AttrItem(emoji: '👨‍🍳', value: _difficultyLabel(difficulty)),
      _AttrItem(emoji: '🍽', value: '$servings ที่'),
      _AttrItem(emoji: '💪', value: '${proteinG.toStringAsFixed(0)}g โปรตีน'),
      _AttrItem(
        emoji: '🌾',
        value: isGlutenFree ? 'กลูเตนฟรี' : 'มีกลูเตน',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 1.2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Circle icon
              Container(
                width: AppShape.attributeIconSize,
                height: AppShape.attributeIconSize,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Center(
                  child: Text(
                    item.emoji,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              // Label
              Text(
                item.value,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mid,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AttrItem {
  final String emoji;
  final String value;
  const _AttrItem({required this.emoji, required this.value});
}
