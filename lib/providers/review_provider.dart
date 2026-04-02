import 'package:flutter/material.dart';
import '../services/strapi_service.dart';

class ReviewProvider extends ChangeNotifier {
  bool _saving = false;
  String? _error;

  bool get saving => _saving;
  String? get error => _error;

  Future<bool> addReview(
    int recipeId,
    int rating,
    String comment,
    String token,
  ) async {
    _saving = true;
    _error = null;
    notifyListeners();
    try {
      await StrapiService.addReview(recipeId, rating, comment, token: token);
      return true;
    } on StrapiException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = 'เกิดข้อผิดพลาด';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteReview(int reviewId, String token) async {
    try {
      await StrapiService.deleteReview(reviewId, token: token);
      return true;
    } catch (_) {
      return false;
    }
  }
}
