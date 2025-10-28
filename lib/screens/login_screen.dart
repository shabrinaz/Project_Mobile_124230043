// lib/screens/login_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
// HAPUS import '../utils/crypto_util.dart'; (karena sudah di dalam Provider)

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _isRegister = true; // Set default ke register agar user bisa buat akun

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    String? errorMessage;
    
    if (_isRegister) {
      errorMessage = await userProvider.register(username, password);
    } else {
      errorMessage = await userProvider.login(username, password); 
    }

    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: Colors.red),
      );
    } 
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                _isRegister ? 'Daftar Akun Baru (Hive)' : 'Masuk Akun',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primaryColor),
              ),
              const SizedBox(height: 40),
              
              TextField(controller: _usernameController, decoration: InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.person, color: primaryColor))),
              const SizedBox(height: 20),
              TextField(controller: _passwordController, obscureText: true, decoration: InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock, color: primaryColor))),
              const SizedBox(height: 30),
              
              _isLoading
                  ? Center(child: CircularProgressIndicator(color: primaryColor))
                  : ElevatedButton(
                      onPressed: _submit,
                      child: Text(_isRegister ? 'DAFTAR' : 'LOGIN', style: const TextStyle(fontSize: 18)),
                    ),
              
              TextButton(
                onPressed: () { setState(() { _isRegister = !_isRegister; }); },
                child: Text(_isRegister ? 'Sudah punya akun? Login di sini' : 'Belum punya akun? Daftar sekarang', style: TextStyle(color: primaryColor.withOpacity(0.7))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}