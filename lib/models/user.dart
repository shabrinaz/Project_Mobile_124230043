// lib/models/user.dart

import 'package:hive_flutter/hive_flutter.dart';
// Ganti 'user.g.dart' jika nama file model Anda berbeda
part 'user.g.dart'; 

@HiveType(typeId: 0) // typeId harus unik
class User {
  @HiveField(0)
  String username; // Tidak final
  
  @HiveField(1)
  String hashedPassword; // Tidak final
  
  @HiveField(2)
  int points; // Tidak final
  
  @HiveField(3)
  String selectedTimezone; // Tidak final

  User({
    required this.username,
    required this.hashedPassword,
    this.points = 0,
    this.selectedTimezone = 'WIB',
  });
}