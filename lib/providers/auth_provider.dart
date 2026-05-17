import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';

class AuthProvider extends ChangeNotifier {
  final UserRepository userRepository;
  User? _currentUser;
  bool _isLoading = false;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider({required this.userRepository}) {
    checkSession();
  }

  Future<void> checkSession() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final cachedUserId = prefs.getInt('userId');
    final cachedEmail = prefs.getString('userEmail');

    if (cachedUserId != null && cachedEmail != null) {
      _currentUser = User(id: cachedUserId, email: cachedEmail, password: '');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final user = await userRepository.authenticate(email, password);

    if (user != null) {
      _currentUser = user;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('userId', user.id!);
      await prefs.setString('userEmail', user.email);

      _isLoading = false;
      notifyListeners();
      return true;
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<int> signUp(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    // Check if user already exists
    final existingUser = await userRepository.findByEmail(email);
    if (existingUser != null) {
      _isLoading = false;
      notifyListeners();
      return -2; // Indicates duplicate email
    }

    final newUser = User(email: email, password: password);
    final result = await userRepository.register(newUser);

    _isLoading = false;
    notifyListeners();
    return result; // returns new user ID or -1 on general failure
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('userId');
    await prefs.remove('userEmail');
    notifyListeners();
  }
}
