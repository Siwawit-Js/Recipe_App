import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';
import '../services/strapi_service.dart';

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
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

  String _categoryEmoji(String? cat) {
    switch (cat) {
      case 'thai':
        return '🍜';
      case 'breakfast':
        return '🥞';
      case 'healthy':
        return '🥗';
      case 'dessert':
        return '🍰';
      case 'drinks':
        return '🥤';
      default:
        return '🍽️';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pastelBg = AppColors.categoryBg(recipe.category);
    final hasImage = recipe.imageUrl != null && recipe.imageUrl!.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppShape.cardRadius),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Image Area ────────────────────
            Container(
              height: 106,
              width: double.infinity,
              decoration: BoxDecoration(
                color: pastelBg,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(AppShape.cardRadius),
                  topRight: Radius.circular(AppShape.cardRadius),
                ),
              ),
              child: hasImage
                  ? ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(AppShape.cardRadius),
                        topRight: Radius.circular(AppShape.cardRadius),
                      ),
                      child: CachedNetworkImage(
                        imageUrl:
                            StrapiService.fullImageUrl(recipe.imageUrl),
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (_, __) => Container(
                          color: pastelBg,
                          child: Center(
                            child: Text(
                              _categoryEmoji(recipe.category),
                              style: const TextStyle(fontSize: 36),
                            ),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Center(
                          child: Text(
                            _categoryEmoji(recipe.category),
                            style: const TextStyle(fontSize: 36),
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        _categoryEmoji(recipe.category),
                        style: const TextStyle(fontSize: 36),
                      ),
                    ),
            ),

            // ─── Info Area ─────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    recipe.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.dark,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Calories
                  Text(
                    '${recipe.calories} kcal',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.brand,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Tag pills
                  Row(
                    children: [
                      _TagPill(
                        label: '${recipe.cookTimeMinutes} นาที',
                        colorScheme: 'blue',
                      ),
                      const SizedBox(width: 6),
                      _TagPill(
                        label: _difficultyLabel(recipe.difficulty),
                        colorScheme: 'green',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  final String label;
  final String colorScheme;

  const _TagPill({
    required this.label,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.tagColors[colorScheme] ??
        AppColors.tagColors['orange']!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colors[0],
        borderRadius: BorderRadius.circular(AppShape.buttonRadius),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w600,
          color: colors[1],
        ),
      ),
    );
  }
}
