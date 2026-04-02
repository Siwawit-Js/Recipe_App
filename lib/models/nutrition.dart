/// Nutrition value object — convenient grouping for macro display.
class Nutrition {
  final double proteinG;
  final double carbsG;
  final double fatG;
  final int calories;

  const Nutrition({
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.calories = 0,
  });

  double get totalMacroG => proteinG + carbsG + fatG;

  double get proteinFraction =>
      totalMacroG > 0 ? proteinG / totalMacroG : 0;

  double get carbsFraction =>
      totalMacroG > 0 ? carbsG / totalMacroG : 0;

  double get fatFraction =>
      totalMacroG > 0 ? fatG / totalMacroG : 0;

  int get proteinPercent => (proteinFraction * 100).round();
  int get carbsPercent => (carbsFraction * 100).round();
  int get fatPercent => (fatFraction * 100).round();
}
