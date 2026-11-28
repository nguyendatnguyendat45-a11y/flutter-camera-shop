import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';

// ======================================================================
// NOTIFIER: người dùng đang đăng nhập
// ======================================================================
class AuthNotifier extends ChangeNotifier {
  User? user;
  bool isLoading = false;
  String? error;

  // true = đăng nhập thành công (điều hướng là việc của màn hình)
  Future<bool> login(String username, String password) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      user = await ApiService.login(username, password);
    } catch (e) {
      error = errorMessage(e);
    }
    isLoading = false;
    notifyListeners();
    return user != null;
  }

  void logout() {
    ApiService.logout();
    user = null;
    error = null;
    notifyListeners();
  }
}
