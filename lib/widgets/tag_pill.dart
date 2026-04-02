import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class TagPill extends StatelessWidget {
  final String label;
  final String colorScheme;

  const TagPill({
    super.key,
    required this.label,
    this.colorScheme = 'orange',
  });

  @override
  Widget build(BuildContext context) {
    final colors =
        AppColors.tagColors[colorScheme] ?? AppColors.tagColors['orange']!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
