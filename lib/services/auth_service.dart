// lib/services/auth_service.dart
import 'package:flutter/material.dart';

class AuthService with ChangeNotifier {
  final Map<String, String> _users = {
    'user@aquaarogya.com': 'password123',
    'test@example.com': 'test123',
    'admin@aquaarogya.com': 'admin123',
  };
  String? _currentUser;
  String _selectedLanguage = 'English';

  // Get current user
  String? get currentUser => _currentUser;

  // Get selected language
  String get selectedLanguage => _selectedLanguage;

  // Set language
  void setLanguage(String language) {
    _selectedLanguage = language;
    notifyListeners();
  }

  // Register new user
  bool registerUser(String email, String password, String fullName) {
    if (_users.containsKey(email)) {
      return false; // User already exists
    }
    _users[email] = password;
    debugPrint('Registered user: $email, Total users: ${_users.length}');
    return true;
  }

  // Login user
  bool loginUser(String email, String password) {
    debugPrint('Attempting login: $email, Available users: ${_users.keys}');
    if (_users.containsKey(email) && _users[email] == password) {
      _currentUser = email;
      notifyListeners();
      return true;
    }
    return false;
  }

  // Check if user exists
  bool userExists(String email) {
    return _users.containsKey(email);
  }

  // Get all users (for debugging)
  Map<String, String> get allUsers => Map.from(_users);
}