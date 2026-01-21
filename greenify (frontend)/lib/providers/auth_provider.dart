import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/ibu_kantin/dashboard_screen.dart';
import '../utils/secure_storage.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;
  bool _isLoading = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get userId => _user?.id.toString(); // Fix null-aware operator

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    _user = await _authService.getCurrentUser();

    _isLoading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.login(email: email, password: password);

    if (result['success']) {
      _user = result['user'];
      // Store user ID in secure storage
      if (_user?.id != null) {
        await SecureStorage.setUserId(_user!.id.toString());
      }
    }

    _isLoading = false;
    notifyListeners();

    return result;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    String role = 'mahasiswa',
  }) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.register(
      name: name,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      role: role,
    );

    if (result['success']) {
      _user = result['user'];
    }

    _isLoading = false;
    notifyListeners();

    return result;
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authService.logout();
    _user = null;

    _isLoading = false;
    notifyListeners();
  }

  Future<void> handleAuthNavigation(BuildContext context) async {
    if (isAuthenticated) {
      if (user?.role == 'ibu_kantin') {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const IbuKantinDashboardScreen(),
          ),
        );
      } else {
        // Handle other roles' navigation here
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder:
                (context) => const HomeScreen(), // Your default home screen
          ),
        );
      }
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }
}
