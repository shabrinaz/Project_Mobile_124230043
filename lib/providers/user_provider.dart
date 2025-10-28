// lib/providers/user_provider.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/hive_service.dart'; 
import '../utils/crypto_util.dart';

class UserProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoggedIn = false;
  bool _isLoading = true; 
  
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String get currentUsername => _currentUser?.username ?? 'Guest';
  int get currentPoints => _currentUser?.points ?? 0;
  // Zona waktu kini diambil dari objek user
  String get selectedTimezone => _currentUser?.selectedTimezone ?? 'WIB';

  final HiveService _hiveService = HiveService();
  static const String _sessionKey = 'loggedInUsername';

  UserProvider() {
    _checkLoginStatus();
  }
  
  // Cek sesi login persisten
  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString(_sessionKey);

    if (username != null) {
      _currentUser = await _hiveService.getUserByUsername(username);
      if (_currentUser != null) {
        _isLoggedIn = true;
      }
    }
    _isLoading = false;
    notifyListeners();
  }

  // FUNGSI LOGIN DENGAN HIVE & CRYPTO
  Future<String?> login(String username, String rawPassword) async {
    final user = await _hiveService.getUserByUsername(username);

    if (user != null) {
      final hashedPassword = hashPassword(rawPassword);
      if (user.hashedPassword == hashedPassword) { 
          _currentUser = user;
          _isLoggedIn = true;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_sessionKey, username);
          notifyListeners();
          return null; // Sukses
      }
    }
    return "Username atau Password salah.";
  }

  // FUNGSI REGISTER DENGAN HIVE
  Future<String?> register(String username, String rawPassword) async {
    if (await _hiveService.getUserByUsername(username) != null) {
      return "Username sudah digunakan!";
    }

    final hashedPassword = hashPassword(rawPassword);
    // Buat user baru dengan setting default Timezone = WIB
    final newUser = User(username: username, hashedPassword: hashedPassword);
    await _hiveService.insertUser(newUser);
    
    await login(username, rawPassword); 
    return null; 
  }
  
  // UPDATE POIN
  Future<void> addPoints(int amount) async {
    if (_currentUser == null) return;
    _currentUser!.points += amount;
    await _hiveService.updateUser(_currentUser!); 
    notifyListeners();
  }

  // UPDATE ZONA WAKTU
  Future<void> updateTimezone(String newTimezone) async {
    if (_currentUser == null) return;
    _currentUser!.selectedTimezone = newTimezone;
    await _hiveService.updateUser(_currentUser!); 
    notifyListeners();
  }
  
  // LOGOUT
  Future<void> logout() async {
    _currentUser = null;
    _isLoggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    notifyListeners();
  }
}