// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart'; 
import 'services/hive_service.dart';
import 'providers/user_provider.dart'; 

// HAPUS SEMUA VARIABEL GLOBAL userPoints DAN selectedIndonesiaTimezone

Future<void> main() async { 
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.initHive(); // Inisialisasi Hive
  
  runApp(
    ChangeNotifierProvider( // Tambahkan Provider di level atas
      create: (context) => UserProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ... (kode ThemeData)
    
    return MaterialApp(
      // ... (title, theme)
      
      // Tentukan home berdasarkan status Provider
      home: Consumer<UserProvider>(
        builder: (context, userProvider, child) {
          if (userProvider.isLoading) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          // Jika sudah login (sesi ada), langsung ke Home
          return userProvider.isLoggedIn ? const HomeScreen() : const LoginScreen();
        },
      ),
    );
  }
}