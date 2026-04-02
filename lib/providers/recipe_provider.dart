import 'dart:async';
import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/strapi_service.dart';

class RecipeProvider extends ChangeNotifier {
  List<Recipe> _recipes = [];
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  String _selectedCategory = 'all';
  String _searchQuery = '';
  String? _difficulty;
  bool? _isVegan;
  bool? _isVegetarian;
  bool? _isGlutenFree;
  int? _caloriesLte;
  int? _caloriesGte;

  int _page = 1;
  bool _hasMore = true;

  final Map<String, List<Recipe>> _cache = {};
  Timer? _debounce;

  // ─── Getters ─────────────────────────────────────────
  List<Recipe> get recipes => _recipes;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  String? get error => _error;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String? get difficulty => _difficulty;
  bool get hasMore => _hasMore;

  String get _cacheKey =>
      '$_selectedCategory|$_searchQuery|$_difficulty|$_isVegan|$_isVegetarian|$_isGlutenFree|$_caloriesLte|$_caloriesGte';

  // ─── Actions ─────────────────────────────────────────

  void setCategory(String cat) {
    if (_selectedCategory == cat) return;
    _selectedCategory = cat;
    notifyListeners();
    fetchRecipes(refresh: true);
  }

  void setSearch(String q) {
    _debounce?.cancel();
    _searchQuery = q;
    notifyListeners();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      fetchRecipes(refresh: true);
    });
  }

  void setDifficulty(String? diff) {
    _difficulty = diff;
    notifyListeners();
    fetchRecipes(refresh: true);
  }

  void setFilter(String key, dynamic value) {
    switch (key) {
      case 'isVegan':
        _isVegan = value as bool?;
        break;
      case 'isVegetarian':
        _isVegetarian = value as bool?;
        break;
      case 'isGlutenFree':
        _isGlutenFree = value as bool?;
        break;
      case 'caloriesLte':
        _caloriesLte = value as int?;
        break;
      case 'caloriesGte':
        _caloriesGte = value as int?;
        break;
    }
    notifyListeners();
    fetchRecipes(refresh: true);
  }

  Future<void> fetchRecipes({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
      _cache.remove(_cacheKey);
    }

    if (_cache.containsKey(_cacheKey)) {
      _recipes = _cache[_cacheKey]!;
      _error = null;
      notifyListeners();
      return;
    }

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await StrapiService.getRecipes(
        category: _selectedCategory == 'all' ? null : _selectedCategory,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        difficulty: _difficulty,
        isVegan: _isVegan,
        isVegetarian: _isVegetarian,
        isGlutenFree: _isGlutenFree,
        caloriesLte: _caloriesLte,
        caloriesGte: _caloriesGte,
        page: _page,
        pageSize: 20,
      );
      _recipes = results;
      _hasMore = results.length == 20;
      _cache[_cacheKey] = results;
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

  Future<void> loadMore() async {
    if (_loadingMore || !_hasMore) return;
    _loadingMore = true;
    _page++;
    notifyListeners();
    try {
      final results = await StrapiService.getRecipes(
        category: _selectedCategory == 'all' ? null : _selectedCategory,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        difficulty: _difficulty,
        isVegan: _isVegan,
        isVegetarian: _isVegetarian,
        isGlutenFree: _isGlutenFree,
        caloriesLte: _caloriesLte,
        caloriesGte: _caloriesGte,
        page: _page,
        pageSize: 20,
      );
      _recipes = [..._recipes, ...results];
      _hasMore = results.length == 20;
    } catch (_) {
      _page--;
    } finally {
      _loadingMore = false;
      notifyListeners();
    }
  }

  void invalidateCache() {
    _cache.clear();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
