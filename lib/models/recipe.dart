import 'user.dart';
import 'review.dart';

// ══════════════════════════════════════════════════════════
// รองรับทั้ง Strapi v4 (attributes wrapper) และ v5 (flat)
// ══════════════════════════════════════════════════════════
Map<String, dynamic> _attr(Map<String, dynamic> json) {
  // v4: { id, attributes: { ... } }
  // v5: { id, documentId, ... }
  if (json.containsKey('attributes') && json['attributes'] is Map) {
    return json['attributes'] as Map<String, dynamic>;
  }
  return json;
}

class Recipe {
  final int id;
  final String documentId;
  final String name;
  final String description;
  final String category;
  final String difficulty;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final int calories;
  final double rating;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final int reviewCount;
  final bool isGlutenFree;
  final bool isVegan;
  final bool isVegetarian;
  final String tips;
  final List<String> steps;
  final String? imageUrl;
  final List<String> gallery;
  final List<RecipeIngredient> ingredients;
  final List<RecipeTag> tags;
  final List<Review> reviews;
  final AppUser? author;

  const Recipe({
    required this.id,
    this.documentId = '',
    required this.name,
    this.description = '',
    this.category = '',
    this.difficulty = 'easy',
    this.prepTimeMinutes = 0,
    this.cookTimeMinutes = 0,
    this.servings = 1,
    this.calories = 0,
    this.rating = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.fiberG = 0,
    this.reviewCount = 0,
    this.isGlutenFree = false,
    this.isVegan = false,
    this.isVegetarian = false,
    this.tips = '',
    this.steps = const [],
    this.imageUrl,
    this.gallery = const [],
    this.ingredients = const [],
    this.tags = const [],
    this.reviews = const [],
    this.author,
  });

  int get totalTimeMinutes => prepTimeMinutes + cookTimeMinutes;

  String get dietaryBadge {
    if (isVegan) return 'วีแกน';
    if (isVegetarian) return 'มังสวิรัติ';
    if (isGlutenFree) return 'กลูเตนฟรี';
    return 'ทั่วไป';
  }

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final int id = json['id'] as int? ?? 0;
    final String documentId = json['documentId'] as String? ?? '';
    final attr = _attr(json);

    // --- image ---
    String? imageUrl;
    final imageData = attr['image'];
    if (imageData is Map) {
      // v5: image อาจเป็น { url, formats, ... } หรือ { data: { attributes: { url } } }
      final data = imageData['data'];
      if (data is Map) {
        final imgAttr = _attr(data as Map<String, dynamic>);
        imageUrl = imgAttr['url'] as String?;
      } else if (imageData['url'] is String) {
        imageUrl = imageData['url'] as String;
      }
    }

    // --- gallery ---
    List<String> gallery = [];
    final galleryData = attr['gallery'];
    if (galleryData is Map) {
      final list = galleryData['data'];
      if (list is List) {
        for (final item in list) {
          if (item is Map) {
            final gAttr = _attr(item as Map<String, dynamic>);
            final url = gAttr['url'] as String?;
            if (url != null) gallery.add(url);
          }
        }
      }
    } else if (galleryData is List) {
      // v5 flat list
      for (final item in galleryData) {
        if (item is Map) {
          final url = (item as Map<String, dynamic>)['url'] as String?;
          if (url != null) gallery.add(url);
        }
      }
    }

    // --- ingredients ---
    List<RecipeIngredient> ingredients = [];
    final ingData = attr['ingredients'];
    if (ingData is Map) {
      final list = ingData['data'];
      if (list is List) {
        ingredients = list
            .map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } else if (ingData is List) {
      ingredients = ingData
          .map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // --- tags ---
    List<RecipeTag> tags = [];
    final tagData = attr['tags'];
    if (tagData is Map) {
      final list = tagData['data'];
      if (list is List) {
        tags = list
            .map((e) => RecipeTag.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } else if (tagData is List) {
      tags = tagData
          .map((e) => RecipeTag.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // --- reviews ---
    List<Review> reviews = [];
    final reviewData = attr['reviews'];
    if (reviewData is Map) {
      final list = reviewData['data'];
      if (list is List) {
        reviews = list
            .map((e) => Review.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } else if (reviewData is List) {
      reviews = reviewData
          .map((e) => Review.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    // --- author ---
    AppUser? author;
    final authorData = attr['author'];
    if (authorData is Map) {
      final data = authorData['data'];
      if (data is Map) {
        final authorAttr = _attr(data as Map<String, dynamic>);
        author = AppUser(
          id: data['id'] as int? ?? 0,
          username: authorAttr['username'] as String? ?? '',
          email: authorAttr['email'] as String? ?? '',
        );
      } else if (authorData['id'] != null) {
        // v5 flat
        author = AppUser(
          id: authorData['id'] as int? ?? 0,
          username: authorData['username'] as String? ?? '',
          email: authorData['email'] as String? ?? '',
        );
      }
    }

    // --- steps ---
    List<String> steps = [];
    final stepsRaw = attr['steps'];
    if (stepsRaw is List) {
      steps = stepsRaw.map((e) => e.toString()).toList();
    }

    return Recipe(
      id: id,
      documentId: documentId,
      name: (attr['name'] as String?) ?? '',
      description: (attr['description'] as String?) ?? '',
      category: (attr['category'] as String?) ?? '',
      difficulty: (attr['difficulty'] as String?) ?? 'easy',
      prepTimeMinutes: (attr['prep_time_minutes'] as int?) ?? 0,
      cookTimeMinutes: (attr['cook_time_minutes'] as int?) ?? 0,
      servings: (attr['servings'] as int?) ?? 1,
      calories: (attr['calories'] as int?) ?? 0,
      rating: _toDouble(attr['rating']),
      proteinG: _toDouble(attr['protein_g']),
      carbsG: _toDouble(attr['carbs_g']),
      fatG: _toDouble(attr['fat_g']),
      fiberG: _toDouble(attr['fiber_g']),
      reviewCount: (attr['review_count'] as int?) ?? reviews.length,
      isGlutenFree: (attr['is_gluten_free'] as bool?) ?? false,
      isVegan: (attr['is_vegan'] as bool?) ?? false,
      isVegetarian: (attr['is_vegetarian'] as bool?) ?? false,
      tips: (attr['tips'] as String?) ?? '',
      steps: steps,
      imageUrl: imageUrl,
      gallery: gallery,
      ingredients: ingredients,
      tags: tags,
      reviews: reviews,
      author: author,
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0;
    return 0;
  }
}

class RecipeIngredient {
  final int id;
  final String name;
  final String unit;
  final double amount;
  final String note;

  const RecipeIngredient({
    required this.id,
    required this.name,
    this.unit = '',
    this.amount = 0,
    this.note = '',
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    final int id = json['id'] as int? ?? 0;
    final attr = _attr(json);
    return RecipeIngredient(
      id: id,
      name: (attr['name'] as String?) ?? '',
      unit: (attr['unit'] as String?) ?? '',
      amount: Recipe._toDouble(attr['amount']),
      note: (attr['note'] as String?) ?? '',
    );
  }

  double scaledAmount(int currentServings, int baseServings) {
    if (baseServings <= 0) return amount;
    return (amount / baseServings) * currentServings;
  }

  String displayAmount(int currentServings, int baseServings) {
    final scaled = scaledAmount(currentServings, baseServings);
    final isWhole = scaled == scaled.roundToDouble();
    final formatted =
        isWhole ? scaled.toInt().toString() : scaled.toStringAsFixed(1);
    return unit.isEmpty ? formatted : '$formatted $unit';
  }
}

class RecipeTag {
  final int id;
  final String label;
  final String colorScheme;

  const RecipeTag({
    required this.id,
    required this.label,
    this.colorScheme = 'orange',
  });

  factory RecipeTag.fromJson(Map<String, dynamic> json) {
    final int id = json['id'] as int? ?? 0;
    final attr = _attr(json);
    return RecipeTag(
      id: id,
      label: (attr['label'] as String?) ?? '',
      colorScheme: (attr['color_scheme'] as String?) ?? 'orange',
    );
  }
}

class SavedRecipe {
  final int savedId;
  final Recipe recipe;
  final String note;

  const SavedRecipe({
    required this.savedId,
    required this.recipe,
    this.note = '',
  });

  factory SavedRecipe.fromJson(Map<String, dynamic> json) {
    final int savedId = json['id'] as int? ?? 0;
    final attr = _attr(json);

    Recipe recipe = const Recipe(id: 0, name: '');
    final recipeData = attr['recipe'];
    if (recipeData is Map) {
      final data = recipeData['data'];
      if (data is Map) {
        recipe = Recipe.fromJson(data as Map<String, dynamic>);
      } else if (recipeData['id'] != null) {
        // v5 flat
        recipe = Recipe.fromJson(recipeData as Map<String, dynamic>);
      }
    }

    return SavedRecipe(
      savedId: savedId,
      recipe: recipe,
      note: (attr['note'] as String?) ?? '',
    );
  }
}
