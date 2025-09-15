import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/db/wine_database.dart';

import '../core/constants/color_constants.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';


class LoginPage extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  const LoginPage({super.key, required this.onLoginSuccess});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _error;
  bool _showRegister = false;
  bool _showPassword = false;

  Future<void> _login() async {
    if (_isLoading) return;
    setState(() { _isLoading = true; _error = null; });
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    if (username.isEmpty || password.isEmpty) {
      setState(() {
        _error = 'Username and password required.';
        _isLoading = false;
      });
      return;
    }
    try {
      final hashedPassword = sha256.convert(utf8.encode(password)).toString();
      final user = await WineDatabase.getUserByUsername(username);
      if (user != null && user.password == hashedPassword) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('userId', user.userId!);
        await prefs.setString('username', user.username);
        widget.onLoginSuccess();
      } else {
        setState(() { _error = 'Invalid username or password.'; });
      }
    } catch (e) {
      setState(() { _error = 'Login failed. Please try again.'; });
    }
    setState(() { _isLoading = false; });
  }

  bool _isPasswordValid(String password) {
    final hasMinLength = password.length >= 8;
    final hasNumber = password.contains(RegExp(r'[0-9]'));
    final hasLower = password.contains(RegExp(r'[a-z]'));
    final hasUpper = password.contains(RegExp(r'[A-Z]'));
    return hasMinLength && hasNumber && hasLower && hasUpper;
  }

  Future<void> _register() async {
    if (_isLoading) return;
    setState(() { _isLoading = true; _error = null; });
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    if (username.isEmpty || password.isEmpty) {
      setState(() { _error = 'Username and password required.'; _isLoading = false; });
      return;
    }
    if (!_isPasswordValid(password)) {
      setState(() {
        _error = 'Password must be at least 8 characters, contain a number, a lowercase and uppercase letter.';
        _isLoading = false;
      });
      return;
    }
    try {
      final existing = await WineDatabase.getUserByUsername(username);
      if (existing != null) {
        setState(() { _error = 'Username already exists.'; _isLoading = false; });
        return;
      }
      final hashedPassword = sha256.convert(utf8.encode(password)).toString();
      final user = User(username: username, password: hashedPassword);
      final insertResult = await WineDatabase.insertUser(user);
      if (insertResult == -1) {
        setState(() { _error = 'Registration failed. Please try again.'; _isLoading = false; });
        return;
      }
      // Wait a moment to ensure DB is ready (fixes some async issues)
      await Future.delayed(const Duration(milliseconds: 100));
      final prefs = await SharedPreferences.getInstance();
      final newUser = await WineDatabase.getUserByUsername(username);
      if (newUser != null) {
        await prefs.setInt('userId', newUser.userId!);
        await prefs.setString('username', newUser.username);
        widget.onLoginSuccess();
      } else {
        setState(() { _error = 'Registration failed. Please try again.'; });
      }
    } catch (e) {
      setState(() { _error = 'Registration failed. Please try again.'; });
    }
    setState(() { _isLoading = false; });
  }

  @override
Widget build(BuildContext context) {
  final Duration animationDuration = const Duration(milliseconds: 400);
  return Scaffold(
    backgroundColor: AppColors.background(context),
    body: Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // App name as styled text instead of AppBar
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0, top: 8.0),
                child: Text(
                  'JWA',
                  style: TextStyle(
                    color: kRedAccent,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              AnimatedContainer(
                duration: animationDuration,
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  color: AppColors.dialog(context), // lighter gray card
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.18),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: AnimatedSwitcher(
                  duration: animationDuration,
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      key: ValueKey(_showRegister),
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 8),
                        Text(
                          _showRegister ? 'Register' : 'Login',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.white(context),
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 28),
                        TextFormField(
                          controller: _usernameController,
                          style: TextStyle(color: AppColors.white(context)),
                          decoration: InputDecoration(
                            hintText: 'Username',
                            hintStyle: TextStyle(color: AppColors.white54(context)),
                            filled: true,
                            fillColor: AppColors.inputFill(context), // lighter input
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Username required.';
                            if (v.trim().length < 3) return 'Username too short.';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: !_showPassword,
                          style: TextStyle(color: AppColors.white(context)),
                          decoration: InputDecoration(
                            hintText: 'Password',
                            hintStyle: TextStyle(color: AppColors.white54(context)),
                            filled: true,
                            fillColor: AppColors.inputFill(context), // lighter input
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                            suffixIcon: IconButton(
                              icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility, color: AppColors.white54(context)),
                              onPressed: () {
                                setState(() {
                                  _showPassword = !_showPassword;
                                });
                              },
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Password required.';
                            if (_showRegister && !_isPasswordValid(v)) {
                              return 'Password must be 8+ chars, number, lower & uppercase.';
                            }
                            return null;
                          },
                        ),
                        if (_showRegister) ...[
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
                            child: Text(
                              'Password must be at least 8 characters, contain a number, a lowercase and uppercase letter.',
                              style: TextStyle(color: AppColors.white54(context), fontSize: 13),
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Text(_error!, style: const TextStyle(color: kRedAccent, fontSize: 14), textAlign: TextAlign.center),
                          ),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kRedAccent,
                              foregroundColor: AppColors.white(context),
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: _isLoading
                                ? null
                                : () {
                                    if (_formKey.currentState?.validate() ?? false) {
                                      if (_showRegister) {
                                        _register();
                                      } else {
                                        _login();
                                      }
                                    }
                                  },
                            child: _isLoading
                                ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.white(context), strokeWidth: 2))
                                : Text(_showRegister ? 'Register' : 'Login', style: const TextStyle(fontSize: 18)),
                          ),
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: _isLoading
                              ? null
                              : () {
                                  setState(() {
                                    _showRegister = !_showRegister;
                                    _error = null;
                                  });
                                },
                          child: Text(
                            _showRegister ? 'Back to Login' : 'Register Here',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.white54(context),
                              fontSize: 14,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
}
// This file has been removed as user login/registration is no longer required.
