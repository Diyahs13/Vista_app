import 'package:flutter/material.dart';
import '../models/user_model.dart'; // This will show an error until you create user_model.dart

class AuthProvider with ChangeNotifier {
  UserModel? _user;
  UserModel? get user => _user;

  Future<void> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network call
    _user = UserModel(id: 'driver01', name: 'John Doe', email: email);
    notifyListeners();
  }

  Future<void> logout() async {
    _user = null;
    notifyListeners();
  }
}
