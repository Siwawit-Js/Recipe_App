import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/nutrition.dart';

class MacroBar extends StatelessWidget {
  final Nutrition nutrition;

  const MacroBar({super.key, required this.nutrition});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'สัดส่วนสารอาหาร',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.dark,
          ),
        ),
        const SizedBox(height: 10),

        // ─── Stacked horizontal bar ────────
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 9,
            child: Row(
              children: [
                // Protein
                Expanded(
                  flex: (nutrition.proteinFraction * 100).round().clamp(1, 100),
                  child: Container(color: AppColors.proteinBlue),
                ),
                // Carbs
                Expanded(
                  flex: (nutrition.carbsFraction * 100).round().clamp(1, 100),
                  child: Container(color: AppColors.carbsAmber),
                ),
                // Fat
                Expanded(
                  flex: (nutrition.fatFraction * 100).round().clamp(1, 100),
                  child: Container(color: AppColors.fatOrange),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // ─── Legend row ────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _LegendDot(
              color: AppColors.proteinBlue,
              label: 'โปรตีน',
              percent: nutrition.proteinPercent,
            ),
            _LegendDot(
              color: AppColors.carbsAmber,
              label: 'คาร์บ',
              percent: nutrition.carbsPercent,
            ),
            _LegendDot(
              color: AppColors.fatOrange,
              label: 'ไขมัน',
              percent: nutrition.fatPercent,
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final int percent;

  const _LegendDot({
    required this.color,
    required this.label,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$label $percent%',
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.mid,
          ),
        ),
      ],
    );
  }
}
