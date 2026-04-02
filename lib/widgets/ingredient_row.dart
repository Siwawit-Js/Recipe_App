import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';

class IngredientRow extends StatelessWidget {
  final RecipeIngredient ingredient;
  final int currentServings;
  final int baseServings;

  const IngredientRow({
    super.key,
    required this.ingredient,
    required this.currentServings,
    required this.baseServings,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ingredient.name,
                  style: const TextStyle(fontSize: 13, color: AppColors.dark),
                ),
                if (ingredient.note.isNotEmpty)
                  Text(
                    ingredient.note,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.muted),
                  ),
              ],
            ),
          ),
          Text(
            ingredient.displayAmount(currentServings, baseServings),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.mid,
            ),
          ),
        ],
      ),
    );
  }
}
