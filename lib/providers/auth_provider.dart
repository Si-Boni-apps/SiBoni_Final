import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_services.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;

  Future<void> login(String id, String name, String photoSourcePath) async {
    _isLoading = true;
    notifyListeners();

    try {
      final savedPath = await StorageService.savePhoto(id, photoSourcePath);
      _user = await _authService.login(id, name, savedPath);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUser(String id) async {
    _user = await _authService.getUser(id);
    notifyListeners();
  }

  Future<List<UserModel>> getAllUsers() => _authService.getAllUsers();

  void logout() {
    _authService.logout();
    _user = null;
    notifyListeners();
  }
}
