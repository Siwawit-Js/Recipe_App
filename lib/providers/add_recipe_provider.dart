import 'dart:io';
import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/strapi_service.dart';

class IngredientForm {
  String name;
  String amount;
  String unit;
  IngredientForm({this.name = '', this.amount = '', this.unit = ''});
}

class AddRecipeProvider extends ChangeNotifier {
  // ─── Form fields ─────────────────────────────────────
  String name = '';
  String description = '';
  String category = 'thai';
  String difficulty = 'easy';
  int prepTimeMinutes = 0;
  int cookTimeMinutes = 0;
  int servings = 2;
  int calories = 0;
  double proteinG = 0;
  double carbsG = 0;
  double fatG = 0;
  double fiberG = 0;
  bool isGlutenFree = false;
  bool isVegan = false;
  bool isVegetarian = false;
  String tips = '';

  List<IngredientForm> ingredients = [IngredientForm()];
  List<String> steps = [''];
  List<int> selectedTagIds = [];
  File? pickedImage;

  bool saving = false;
  String? error;

  // ─── Load from existing recipe (edit mode) ───────────
  void loadFromRecipe(Recipe recipe) {
    name = recipe.name;
    description = recipe.description;
    category = recipe.category.isEmpty ? 'thai' : recipe.category;
    difficulty = recipe.difficulty;
    prepTimeMinutes = recipe.prepTimeMinutes;
    cookTimeMinutes = recipe.cookTimeMinutes;
    servings = recipe.servings;
    calories = recipe.calories;
    proteinG = recipe.proteinG;
    carbsG = recipe.carbsG;
    fatG = recipe.fatG;
    fiberG = recipe.fiberG;
    isGlutenFree = recipe.isGlutenFree;
    isVegan = recipe.isVegan;
    isVegetarian = recipe.isVegetarian;
    tips = recipe.tips;
    steps = recipe.steps.isEmpty ? [''] : List<String>.from(recipe.steps);
    ingredients = recipe.ingredients.isEmpty
        ? [IngredientForm()]
        : recipe.ingredients
            .map((i) => IngredientForm(
                  name: i.name,
                  amount: i.amount == 0 ? '' : i.amount.toStringAsFixed(
                      i.amount == i.amount.roundToDouble() ? 0 : 1),
                  unit: i.unit,
                ))
            .toList();
    selectedTagIds = recipe.tags.map((t) => t.id).toList();
    pickedImage = null;
    notifyListeners();
  }

  void reset() {
    name = '';
    description = '';
    category = 'thai';
    difficulty = 'easy';
    prepTimeMinutes = 0;
    cookTimeMinutes = 0;
    servings = 2;
    calories = 0;
    proteinG = 0;
    carbsG = 0;
    fatG = 0;
    fiberG = 0;
    isGlutenFree = false;
    isVegan = false;
    isVegetarian = false;
    tips = '';
    ingredients = [IngredientForm()];
    steps = [''];
    selectedTagIds = [];
    pickedImage = null;
    saving = false;
    error = null;
    notifyListeners();
  }

  // ─── Ingredients ─────────────────────────────────────
  void addIngredient() {
    ingredients = [...ingredients, IngredientForm()];
    notifyListeners();
  }

  void removeIngredient(int index) {
    if (ingredients.length <= 1) return;
    ingredients = List.from(ingredients)..removeAt(index);
    notifyListeners();
  }

  void reorderIngredient(int oldIndex, int newIndex) {
    final list = List<IngredientForm>.from(ingredients);
    if (newIndex > oldIndex) newIndex--;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    ingredients = list;
    notifyListeners();
  }

  // ─── Steps ───────────────────────────────────────────
  void addStep() {
    steps = [...steps, ''];
    notifyListeners();
  }

  void removeStep(int index) {
    if (steps.length <= 1) return;
    steps = List.from(steps)..removeAt(index);
    notifyListeners();
  }

  void reorderStep(int oldIndex, int newIndex) {
    final list = List<String>.from(steps);
    if (newIndex > oldIndex) newIndex--;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    steps = list;
    notifyListeners();
  }

  // ─── Tags ─────────────────────────────────────────────
  void toggleTag(int tagId) {
    if (selectedTagIds.contains(tagId)) {
      selectedTagIds = selectedTagIds.where((id) => id != tagId).toList();
    } else {
      selectedTagIds = [...selectedTagIds, tagId];
    }
    notifyListeners();
  }

  // ─── Validation ───────────────────────────────────────
  /// Call any mutation that needs to trigger a UI rebuild from outside the provider.
  void update(VoidCallback fn) {
    fn();
    notifyListeners();
  }

  bool validate() {
    if (name.trim().isEmpty) {
      error = 'กรุณาระบุชื่อสูตรอาหาร';
      notifyListeners();
      return false;
    }
    if (ingredients.every((i) => i.name.trim().isEmpty)) {
      error = 'กรุณาเพิ่มวัตถุดิบอย่างน้อย 1 รายการ';
      notifyListeners();
      return false;
    }
    if (steps.every((s) => s.trim().isEmpty)) {
      error = 'กรุณาเพิ่มวิธีทำอย่างน้อย 1 ขั้นตอน';
      notifyListeners();
      return false;
    }
    error = null;
    return true;
  }

  // ─── Save ─────────────────────────────────────────────
  Future<bool> saveRecipe({Recipe? existing, required String token}) async {
    if (!validate()) return false;
    saving = true;
    error = null;
    notifyListeners();

    final validIngredients = ingredients
        .where((i) => i.name.trim().isNotEmpty)
        .map((i) => {
              'name': i.name.trim(),
              'amount': double.tryParse(i.amount) ?? 0,
              'unit': i.unit.trim(),
            })
        .toList();

    final validSteps =
        steps.where((s) => s.trim().isNotEmpty).toList();

    final fields = <String, dynamic>{
      'name': name.trim(),
      'description': description.trim(),
      'category': category,
      'difficulty': difficulty,
      'prep_time_minutes': prepTimeMinutes,
      'cook_time_minutes': cookTimeMinutes,
      'servings': servings,
      'calories': calories,
      'protein_g': proteinG,
      'carbs_g': carbsG,
      'fat_g': fatG,
      'fiber_g': fiberG,
      'is_gluten_free': isGlutenFree,
      'is_vegan': isVegan,
      'is_vegetarian': isVegetarian,
      'tips': tips.trim(),
      'steps': validSteps,
      'ingredients': validIngredients,
      if (selectedTagIds.isNotEmpty) 'tags': selectedTagIds,
    };

    try {
      if (existing == null) {
        await StrapiService.createRecipe(fields,
            imageFile: pickedImage, token: token);
      } else {
        await StrapiService.updateRecipe(existing.id, fields,
            imageFile: pickedImage, token: token);
      }
      return true;
    } on StrapiException catch (e) {
      error = e.message;
      return false;
    } catch (e) {
      error = 'เกิดข้อผิดพลาด กรุณาลองใหม่';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
