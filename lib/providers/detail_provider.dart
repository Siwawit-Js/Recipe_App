import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/strapi_service.dart';

class DetailProvider extends ChangeNotifier {
  Recipe? _recipe;
  bool _loading = false;
  String? _error;
  int _servings = 1;

  // ─── Getters ─────────────────────────
  Recipe? get recipe => _recipe;
  bool get loading => _loading;
  String? get error => _error;
  int get servings => _servings;

  /// Returns ingredient amounts scaled to current [_servings].
  List<RecipeIngredient> get scaledIngredients {
    if (_recipe == null) return [];
    return _recipe!.ingredients;
  }

  /// Get a scaled amount for a specific ingredient.
  double scaledAmount(RecipeIngredient ingredient) {
    if (_recipe == null || _recipe!.servings <= 0) return ingredient.amount;
    return ingredient.scaledAmount(_servings, _recipe!.servings);
  }

  // ─── Actions ─────────────────────────

  Future<void> loadRecipe(int id) async {
    _loading = true;
    _error = null;
    _recipe = null;
    notifyListeners();

    try {
      final result = await StrapiService.getRecipeById(id);
      _recipe = result;
      _servings = result.servings > 0 ? result.servings : 1;
      _error = null;
    } on StrapiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'เกิดข้อผิดพลาด: $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void incrementServings() {
    _servings++;
    notifyListeners();
  }

  void decrementServings() {
    if (_servings > 1) {
      _servings--;
      notifyListeners();
    }
  }

  void reset() {
    _recipe = null;
    _loading = false;
    _error = null;
    _servings = 1;
    notifyListeners();
  }
}
