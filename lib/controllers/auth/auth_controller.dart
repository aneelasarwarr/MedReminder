import 'package:flutter/material.dart';
import '../../models/auth/user_model.dart';
import '../../services/database/database_service.dart';
import '../../services/firebase/firebase_service.dart';

/// MVC Controller managing authentication, registration, Firebase sync, and user profile.
class AuthController extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;

  Future<UserModel?> login(String email, String password, String role) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await DatabaseService.instance.login(email, password, role);
      if (user != null) {
        _currentUser = user;
        await FirebaseService.instance.syncAuthSignIn(email.trim(), password.trim());
        await FirebaseService.instance.syncUserToCloud(user);
      } else {
        _errorMessage = 'Invalid $role credentials. Try demo login below!';
      }
      return user;
    } catch (e) {
      _errorMessage = 'Database error: $e';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(UserModel newUser) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final exists = await DatabaseService.instance.isEmailRegistered(newUser.email);
      if (exists) {
        _errorMessage = 'An account with this email already exists!';
        return false;
      }
      final id = await DatabaseService.instance.register(newUser);
      final savedUser = newUser.copyWith(id: id);
      await FirebaseService.instance.syncAuthRegister(savedUser.email, savedUser.password);
      await FirebaseService.instance.syncUserToCloud(savedUser);
      return true;
    } catch (e) {
      _errorMessage = 'Registration failed: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(UserModel updatedUser) async {
    _isLoading = true;
    notifyListeners();
    try {
      await DatabaseService.instance.updateUser(updatedUser);
      _currentUser = updatedUser;
      await FirebaseService.instance.syncUserToCloud(updatedUser);
      return true;
    } catch (e) {
      _errorMessage = 'Update failed: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }
}
