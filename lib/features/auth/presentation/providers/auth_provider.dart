import 'package:flutter/material.dart';
import '../../data/models/user_model.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/auto_login_usecase.dart';

class AuthProvider extends ChangeNotifier {
  final RegisterUseCase registerUseCase;
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final AutoLoginUseCase autoLoginUseCase;

  bool _isLoading = true;
  bool _isAuthenticated = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get errorMessage => _errorMessage;

  AuthProvider({
    required this.registerUseCase,
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.autoLoginUseCase,
  }) {
    checkAuthentication();
  }

  void clearErrors() {
    _errorMessage = null;
    notifyListeners();
  }

  // 🔥 Auto Login Controller (App startup par check karne ke liye)
  Future<void> checkAuthentication() async {
    _isLoading = true;
    notifyListeners();
    try {
      final isLogged = await autoLoginUseCase.execute();
      _isAuthenticated = isLogged;
    } catch (e) {
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🔑 Login Function (Email aur Password only)
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await loginUseCase.execute(email, password);
      if (success) {
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = "Invalid email or password";
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll("Exception: ", "");
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // 📝 Register Function
  Future<bool> register(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final success = await registerUseCase.execute(email, password);
      if (success) {
        _isAuthenticated = true;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = "Registration failed. User might already exist.";
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll("Exception: ", "");
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // 🚪 Logout Function (FIXED State Flush Routine)
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      final success = await logoutUseCase.execute();
      if (success) {
        _isAuthenticated = false; // 🔥 Token clean state change
        _errorMessage = null;
      }
    } catch (e) {
      debugPrint("Logout Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners(); // 🔥 Trigger screen refresh inside Gate
    }
  }
}