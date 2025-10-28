// lib/services/hive_service.dart

import 'package:hive_flutter/hive_flutter.dart';
import '../models/user.dart'; 

class HiveService {
  static const String _userBoxName = 'users';
  
  // 1. Inisialisasi Hive & Daftarkan Adapter
  static Future<void> initHive() async {
    await Hive.initFlutter();
    // Ini membutuhkan UserAdapter dari user.g.dart
    Hive.registerAdapter(UserAdapter()); 
  }

  // Fungsi pembantu untuk membuka Box
  Future<Box<User>> _openUserBox() async {
    return await Hive.openBox<User>(_userBoxName);
  }

  // 2. Insert/Register User
  Future<void> insertUser(User user) async {
    final box = await _openUserBox();
    await box.put(user.username, user); 
  }

  // 3. Read/Get User
  Future<User?> getUserByUsername(String username) async {
    final box = await _openUserBox();
    return box.get(username);
  }

  // 4. Update/Save User (untuk update points, timezone, dll.)
  Future<void> updateUser(User user) async {
    // Metode save() berfungsi karena properti User tidak 'final'
    await user.save(); 
  }
}