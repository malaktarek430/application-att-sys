import 'package:flutter/material.dart';
import 'package:mongo_dart/mongo_dart.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class AuthProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get isInstructor => _currentUser?.role == 'instructor';

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _dbService.connect();
      
      final userMap = await _dbService.usersCollection.findOne(where.eq('email', email));
      
      if (userMap == null) {
        _errorMessage = 'User not found';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final user = UserModel.fromJson(userMap);
      
      // separate check for password - simplified for this project
      // Assuming plain text match for "passwordHash" based on "simple" requirement
      if (user.passwordHash != password) {
        _errorMessage = 'Invalid password';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Login failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    _dbService.close();
    notifyListeners();
  }
}
