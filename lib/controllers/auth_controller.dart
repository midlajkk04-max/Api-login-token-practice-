import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthController extends ChangeNotifier {
  final ApiService apiService = ApiService();

  bool isLoading = false;
  String? errorMessage;
  Map<String, dynamic>? userData;

  Future<bool> loginUser(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    final success = await apiService.login(
      email: email,
      password: password,
    );

    isLoading = false;

    if (!success) {
      errorMessage = 'Invalid email or password';
    }

    notifyListeners();
    return success;
  }

  Future<void> getUserData() async {
    isLoading = true;
    notifyListeners();

    userData = await apiService.getUserMe();

    isLoading = false;
    notifyListeners();
  }

  Future<bool> checkLoginStatus() async {
    final result = await apiService.isLoggedIn();
    return result;
  }

  Future<void> logoutUser() async {
    await apiService.logout();

    userData = null;
    notifyListeners();
  }
}