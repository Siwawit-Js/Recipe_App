import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';
import '../models/user.dart';

// ════════════════════════════════════
// CUSTOM EXCEPTION
// ════════════════════════════════════
class StrapiException implements Exception {
  final int statusCode;
  final String message;

  StrapiException(this.statusCode, this.message);

  @override
  String toString() => 'StrapiException($statusCode): $message';
}

// ════════════════════════════════════
// STRAPI SERVICE
// ════════════════════════════════════
class StrapiService {
  static const String _base      = 'http://localhost:1337/api';
  static const String _imageBase = 'http://localhost:1337';
  static const Duration _timeout = Duration(seconds: 12);
  static final http.Client _client = http.Client();

  /// Prepend imageBase to relative URLs.
  static String imageUrl(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    if (raw.startsWith('http')) return raw;
    return '$_imageBase$raw';
  }

  // Alias kept for backward compatibility
  static String fullImageUrl(String? raw) => imageUrl(raw);

  // ─── Private HTTP helpers ────────────────────────────────

  static Map<String, String> _headers({String? token}) => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  static Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, String>? params,
    String? token,
  }) async {
    final uri = Uri.parse('$_base$path').replace(queryParameters: params);
    final res = await _client
        .get(uri, headers: _headers(token: token))
        .timeout(_timeout);
    return _parse(res);
  }

  static Future<Map<String, dynamic>> _post(
    String path, {
    required Map<String, dynamic> body,
    String? token,
  }) async {
    final uri = Uri.parse('$_base$path');
    final res = await _client
        .post(uri, headers: _headers(token: token), body: json.encode(body))
        .timeout(_timeout);
    return _parse(res);
  }

  static Future<Map<String, dynamic>> _put(
    String path, {
    required Map<String, dynamic> body,
    String? token,
  }) async {
    final uri = Uri.parse('$_base$path');
    final res = await _client
        .put(uri, headers: _headers(token: token), body: json.encode(body))
        .timeout(_timeout);
    return _parse(res);
  }

  static Future<void> _delete(String path, {String? token}) async {
    final uri = Uri.parse('$_base$path');
    final res = await _client
        .delete(uri, headers: _headers(token: token))
        .timeout(_timeout);
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw StrapiException(res.statusCode, 'ลบข้อมูลล้มเหลว');
    }
  }

  static Future<Map<String, dynamic>> _postMultipart(
    String path, {
    required Map<String, dynamic> fields,
    File? imageFile,
    String? token,
  }) async {
    final uri = Uri.parse('$_base$path');
    final req = http.MultipartRequest('POST', uri);
    if (token != null) req.headers['Authorization'] = 'Bearer $token';

    req.fields['data'] = json.encode(fields);

    if (imageFile != null) {
      req.files.add(
        await http.MultipartFile.fromPath('files.image', imageFile.path),
      );
    }

    final streamed = await req.send().timeout(_timeout);
    final res = await http.Response.fromStream(streamed);
    return _parse(res);
  }

  static Future<Map<String, dynamic>> _putMultipart(
    String path, {
    required Map<String, dynamic> fields,
    File? imageFile,
    String? token,
  }) async {
    final uri = Uri.parse('$_base$path');
    final req = http.MultipartRequest('PUT', uri);
    if (token != null) req.headers['Authorization'] = 'Bearer $token';

    req.fields['data'] = json.encode(fields);

    if (imageFile != null) {
      req.files.add(
        await http.MultipartFile.fromPath('files.image', imageFile.path),
      );
    }

    final streamed = await req.send().timeout(_timeout);
    final res = await http.Response.fromStream(streamed);
    return _parse(res);
  }

  static Map<String, dynamic> _parse(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      String msg = 'เกิดข้อผิดพลาด (${res.statusCode})';
      try {
        final body = json.decode(res.body) as Map<String, dynamic>;
        final error = body['error'] as Map<String, dynamic>?;
        if (error != null) msg = error['message'] as String? ?? msg;
      } catch (_) {}
      throw StrapiException(res.statusCode, msg);
    }
    try {
      return json.decode(res.body) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  // ─── Auth ──────────────────────────────────────────────

  static Future<Map<String, dynamic>> login(
      String identifier, String password) async {
    return _post('/auth/local',
        body: {'identifier': identifier, 'password': password});
  }

  static Future<Map<String, dynamic>> register(
      String username, String email, String password) async {
    return _post('/auth/local/register',
        body: {'username': username, 'email': email, 'password': password});
  }

  // ─── Recipes ───────────────────────────────────────────

  static Future<List<Recipe>> getRecipes({
    String? search,
    String? category,
    String? difficulty,
    bool? isVegan,
    bool? isVegetarian,
    bool? isGlutenFree,
    int? caloriesLte,
    int? caloriesGte,
    int page = 1,
    int pageSize = 20,
    String? token,
  }) async {
    final params = <String, String>{
      'populate': 'image,tags,author',
      'pagination[page]': page.toString(),
      'pagination[pageSize]': pageSize.toString(),
      'sort': 'rating:desc',
    };

    if (category != null && category.isNotEmpty && category != 'all') {
      params['filters[category][\$eq]'] = category;
    }
    if (search != null && search.isNotEmpty) {
      params['filters[name][\$containsi]'] = search;
    }
    if (difficulty != null && difficulty.isNotEmpty) {
      params['filters[difficulty][\$eq]'] = difficulty;
    }
    if (isVegan == true) params['filters[is_vegan][\$eq]'] = 'true';
    if (isVegetarian == true) params['filters[is_vegetarian][\$eq]'] = 'true';
    if (isGlutenFree == true) params['filters[is_gluten_free][\$eq]'] = 'true';
    if (caloriesLte != null) params['filters[calories][\$lte]'] = caloriesLte.toString();
    if (caloriesGte != null) params['filters[calories][\$gte]'] = caloriesGte.toString();

    final body = await _get('/recipes', params: params, token: token);
    final List data = body['data'] as List? ?? [];
    return data.map((e) => Recipe.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<Recipe> getRecipeById(int id, {String? token}) async {
    final body = await _get(
      '/recipes/$id',
      params: {
        'populate': 'image,gallery,ingredients,tags,reviews.author,author',
      },
      token: token,
    );
    return Recipe.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<Recipe> createRecipe(
    Map<String, dynamic> fields, {
    File? imageFile,
    required String token,
  }) async {
    final body = await _postMultipart(
      '/recipes',
      fields: fields,
      imageFile: imageFile,
      token: token,
    );
    return Recipe.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<Recipe> updateRecipe(
    int id,
    Map<String, dynamic> fields, {
    File? imageFile,
    required String token,
  }) async {
    final body = await _putMultipart(
      '/recipes/$id',
      fields: fields,
      imageFile: imageFile,
      token: token,
    );
    return Recipe.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<void> deleteRecipe(int id, {required String token}) =>
      _delete('/recipes/$id', token: token);

  // ─── My Recipes ────────────────────────────────────────

  static Future<List<Recipe>> getMyRecipes(int userId,
      {required String token}) async {
    final body = await _get(
      '/recipes',
      params: {
        'populate': 'image,tags',
        'filters[author][id][\$eq]': userId.toString(),
        'sort': 'createdAt:desc',
      },
      token: token,
    );
    final List data = body['data'] as List? ?? [];
    return data.map((e) => Recipe.fromJson(e as Map<String, dynamic>)).toList();
  }

  // ─── Saved Recipes ─────────────────────────────────────

  static Future<List<SavedRecipe>> getSavedRecipes(int userId,
      {required String token}) async {
    final body = await _get(
      '/saved-recipes',
      params: {
        'filters[user][id][\$eq]': userId.toString(),
        'populate': 'recipe.image,recipe.tags',
      },
      token: token,
    );
    final List data = body['data'] as List? ?? [];
    return data
        .map((e) => SavedRecipe.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<SavedRecipe> saveRecipe(int recipeId, int userId,
      {required String token}) async {
    final body = await _post(
      '/saved-recipes',
      body: {
        'data': {'recipe': recipeId, 'user': userId},
      },
      token: token,
    );
    return SavedRecipe.fromJson(body['data'] as Map<String, dynamic>);
  }

  static Future<void> unsaveRecipe(int savedId, {required String token}) =>
      _delete('/saved-recipes/$savedId', token: token);

  // ─── Reviews ───────────────────────────────────────────

  static Future<void> addReview(
    int recipeId,
    int rating,
    String comment, {
    required String token,
  }) async {
    await _post(
      '/reviews',
      body: {
        'data': {'rating': rating, 'comment': comment, 'recipe': recipeId},
      },
      token: token,
    );
  }

  static Future<void> deleteReview(int reviewId,
      {required String token}) =>
      _delete('/reviews/$reviewId', token: token);

  // ─── Tags ──────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getTags({String? token}) async {
    final body = await _get('/tags', token: token);
    final List data = body['data'] as List? ?? [];
    return data.map((e) {
      final attr = (e['attributes'] as Map<String, dynamic>?) ?? {};
      return {
        'id': e['id'] as int,
        'label': attr['label'] as String? ?? '',
        'color_scheme': attr['color_scheme'] as String? ?? 'orange',
      };
    }).toList();
  }

  // ─── User stats ────────────────────────────────────────

  static Future<Map<String, int>> getUserStats(int userId,
      {required String token}) async {
    final recipes = await _get(
      '/recipes',
      params: {
        'filters[author][id][\$eq]': userId.toString(),
        'pagination[pageSize]': '1',
      },
      token: token,
    );
    final saved = await _get(
      '/saved-recipes',
      params: {
        'filters[user][id][\$eq]': userId.toString(),
        'pagination[pageSize]': '1',
      },
      token: token,
    );
    final reviews = await _get(
      '/reviews',
      params: {
        'filters[author][id][\$eq]': userId.toString(),
        'pagination[pageSize]': '1',
      },
      token: token,
    );

    int countTotal(Map<String, dynamic> body) {
      final meta = body['meta'] as Map<String, dynamic>?;
      final pagination = meta?['pagination'] as Map<String, dynamic>?;
      return pagination?['total'] as int? ?? 0;
    }

    return {
      'recipes': countTotal(recipes),
      'saved': countTotal(saved),
      'reviews': countTotal(reviews),
    };
  }

  // ─── Change password ───────────────────────────────────

  static Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
    required String token,
  }) async {
    await _post(
      '/auth/change-password',
      body: {
        'currentPassword': currentPassword,
        'password': password,
        'passwordConfirmation': passwordConfirmation,
      },
      token: token,
    );
  }

  // ─── Update profile ────────────────────────────────────

  static Future<AppUser> updateProfile(
    int userId, {
    required String username,
    required String email,
    required String token,
  }) async {
    final body = await _put(
      '/users/$userId',
      body: {'username': username, 'email': email},
      token: token,
    );
    return AppUser.fromJson(body);
  }
}
