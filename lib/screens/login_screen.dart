import 'package:flutter/material.dart';
import 'package:civiccomplaints/services/api.dart';

import 'citizen_dashboard.dart';
import 'authority_dashboard.dart';
import 'citizen_signup_screen.dart';

class LoginScreen extends StatefulWidget {
  final String role; // 'citizen' or 'authority'
  final String? initialEmail;
  final String? initialPassword;
  final bool autoLogin;

  const LoginScreen({super.key, required this.role, this.initialEmail, this.initialPassword, this.autoLogin = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null) emailController.text = widget.initialEmail!;
    if (widget.initialPassword != null) passwordController.text = widget.initialPassword!;
    if (widget.autoLogin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _doLogin();
      });
    }
  }

  void handleLogin() {
    _doLogin();
  }

  Future<void> _doLogin() async {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email and password are required')));
      return;
    }

    final res = await Api.login(email, password, widget.role);
    if (res['ok'] == true) {
      if (widget.role == 'citizen') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => CitizenDashboard(citizenName: email),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AuthorityDashboard(authorityName: email),
          ),
        );
      }
    } else {
      final error = res['error'];
      String msg = 'Login failed';
      if (error is Map) {
        if (error.containsKey('error')) {
          msg = error['error'].toString();
        } else if (error.containsKey('detail')) msg = error['detail'].toString();
        else msg = error.toString();
      } else if (error is String) {
        if (error.trim().startsWith('<')) {
          msg = 'Server error';
        } else {
          msg = error;
        }
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Remove default app bar to make gradient full-screen
      body: Stack(
        children: [
          // 🔹 Gradient Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // 🔹 Content
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title
                    Text(
                      widget.role == 'citizen'
                          ? 'Citizen Login'
                          : 'Authority Login',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            offset: Offset(2, 2),
                            blurRadius: 4,
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 50),

                    // Email Field
                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        hintText: 'Email or ID',
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(
                          Icons.person,
                          color: Color(0xFF2575FC),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Password Field
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: 'Password',
                        filled: true,
                        fillColor: Colors.white,
                        prefixIcon: const Icon(
                          Icons.lock,
                          color: Color(0xFF2575FC),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 35),

                    // Login Button
                    GestureDetector(
                      onTap: handleLogin,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 10,
                              offset: Offset(0, 5),
                            )
                          ],
                        ),
                        child: Center(
                          child: Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: widget.role == 'citizen'
                                  ? const Color(0xFF2575FC)
                                  : const Color(0xFF6A11CB),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Signup link only for Citizen
                    if (widget.role == 'citizen')
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CitizenSignupScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          "Don't have an account? Signup",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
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
    );
  }
}
