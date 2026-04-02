import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../services/strapi_service.dart';

class AuthProvider extends ChangeNotifier {
  AppUser? _currentUser;
  String? _token;
  bool _isLoading = false;
  String? _error;

  AppUser? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null && _token != null;

  Future<void> tryAutoLogin() async {
    final jwt = await StorageService.getToken();
    final user = await StorageService.getUser();
    if (jwt != null && user != null) {
      _token = jwt;
      _currentUser = user;
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await AuthService.login(email, password);
      _token = res['jwt'] as String;
      _currentUser = res['user'] as AppUser;
      await StorageService.saveToken(_token!);
      await StorageService.saveUser(_currentUser!);
      return true;
    } on StrapiException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = 'เกิดข้อผิดพลาด กรุณาลองใหม่';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(
      String username, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await AuthService.register(username, email, password);
      _token = res['jwt'] as String;
      _currentUser = res['user'] as AppUser;
      await StorageService.saveToken(_token!);
      await StorageService.saveUser(_currentUser!);
      return true;
    } on StrapiException catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = 'เกิดข้อผิดพลาด กรุณาลองใหม่';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _token = null;
    _error = null;
    await StorageService.clear();
    notifyListeners();
  }

  Future<bool> changePassword({
    required String current,
    required String newPw,
    required String confirm,
  }) async {
    if (_token == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await StrapiService.changePassword(
        currentPassword: current,
        password: newPw,
        passwordConfirmation: confirm,
        token: _token!,
      );
      return true;
    } on StrapiException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(String username, String email) async {
    if (_token == null || _currentUser == null) return false;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final updated = await StrapiService.updateProfile(
        _currentUser!.id,
        username: username,
        email: email,
        token: _token!,
      );
      _currentUser = updated;
      await StorageService.saveUser(updated);
      return true;
    } on StrapiException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
