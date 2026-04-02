import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/strapi_service.dart';

class SavedProvider extends ChangeNotifier {
  List<SavedRecipe> _saved = [];
  final Set<int> _savedRecipeIds = {};
  bool _loading = false;
  String? _error;

  List<SavedRecipe> get saved => _saved;
  bool get loading => _loading;
  String? get error => _error;

  bool isSaved(int recipeId) => _savedRecipeIds.contains(recipeId);

  int savedIdFor(int recipeId) {
    try {
      return _saved.firstWhere((s) => s.recipe.id == recipeId).savedId;
    } catch (_) {
      return -1;
    }
  }

  Future<void> fetchSaved(int userId, String token) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _saved = await StrapiService.getSavedRecipes(userId, token: token);
      _savedRecipeIds
        ..clear()
        ..addAll(_saved.map((s) => s.recipe.id));
      _error = null;
    } on StrapiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'เกิดข้อผิดพลาด';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> save(int recipeId, int userId, String token) async {
    try {
      final saved = await StrapiService.saveRecipe(recipeId, userId, token: token);
      _saved.add(saved);
      _savedRecipeIds.add(recipeId);
      notifyListeners();
    } catch (_) {}
  }

  Future<void> unsave(int savedId, int recipeId, String token) async {
    try {
      await StrapiService.unsaveRecipe(savedId, token: token);
      _saved.removeWhere((s) => s.savedId == savedId);
      _savedRecipeIds.remove(recipeId);
      notifyListeners();
    } catch (_) {}
  }

  void clear() {
    _saved = [];
    _savedRecipeIds.clear();
    notifyListeners();
  }
}
