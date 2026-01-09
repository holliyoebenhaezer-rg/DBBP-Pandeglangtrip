import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _api = ApiService();
  bool _isLoggedIn = false;
  String _userEmail = "";

  bool get isLoggedIn => _isLoggedIn;
  String get userEmail => _userEmail;

  Future<bool> login(String email, String password) async {
    try {
      final result = await _api.login(email, password);
      if (result['success']) {
        _isLoggedIn = true;
        _userEmail = email;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLogin', true);
        await prefs.setString('email', email);
        notifyListeners();
        return true;
      }
    } catch (e) {
      print("Login Error: $e");
    }
    return false;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}