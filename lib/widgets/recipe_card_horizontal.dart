import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';
import '../services/strapi_service.dart';

class RecipeCardHorizontal extends StatelessWidget {
  final Recipe recipe;
  final String? personalNote;
  final VoidCallback onTap;

  const RecipeCardHorizontal({
    super.key,
    required this.recipe,
    this.personalNote,
    required this.onTap,
  });

  String _categoryEmoji(String? cat) {
    switch (cat) {
      case 'thai':      return '🍜';
      case 'breakfast': return '🥞';
      case 'healthy':   return '🥗';
      case 'dessert':   return '🍰';
      case 'drinks':    return '🥤';
      default:          return '🍽️';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = recipe.imageUrl != null && recipe.imageUrl!.isNotEmpty;
    final pastelBg = AppColors.categoryBg(recipe.category);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppShape.cardRadius),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Row(
          children: [
            // ─── Image ──────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppShape.cardRadius),
                bottomLeft: Radius.circular(AppShape.cardRadius),
              ),
              child: Container(
                width: 90,
                height: 90,
                color: pastelBg,
                child: hasImage
                    ? CachedNetworkImage(
                        imageUrl: StrapiService.imageUrl(recipe.imageUrl),
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Center(
                          child: Text(_categoryEmoji(recipe.category),
                              style: const TextStyle(fontSize: 32)),
                        ),
                        errorWidget: (_, __, ___) => Center(
                          child: Text(_categoryEmoji(recipe.category),
                              style: const TextStyle(fontSize: 32)),
                        ),
                      )
                    : Center(
                        child: Text(_categoryEmoji(recipe.category),
                            style: const TextStyle(fontSize: 32)),
                      ),
              ),
            ),
            // ─── Info ───────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                    if (personalNote != null && personalNote!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        personalNote!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '${recipe.calories} kcal',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brand,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('·',
                            style: TextStyle(
                                fontSize: 11, color: AppColors.muted)),
                        const SizedBox(width: 8),
                        Text(
                          '${recipe.cookTimeMinutes} นาที',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.border, size: 20),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
