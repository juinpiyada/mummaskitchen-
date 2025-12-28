import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// Import shared_preferences package for local storage
import 'package:shared_preferences/shared_preferences.dart';
// Import flutter_secure_storage package for session storage (secure data storage)
import 'package:flutter_secure_storage/flutter_secure_storage.dart'; 
import 'meals_home_page.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.onLogin});

  final void Function(String usernameOrEmail, String password)? onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _userCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();

  bool _obscure = true;
  bool _loading = false;

  // Initialize FlutterSecureStorage for secure storage
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  // ✅ LOGIC: SAVE SESSION VARIABLES
  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    final u = _userCtrl.text.trim();
    final p = _passCtrl.text;

    if (u.isEmpty || p.isEmpty) {
      _showSnack("Please enter username/email and password");
      return;
    }

    setState(() => _loading = true);

    try {
      // NOTE: Use '10.0.2.2' instead of 'localhost' if testing on Android Emulator
      final url = Uri.parse('http://localhost:9090/api/login');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'email': u, 'password': p}),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200) {
        final username = responseData['username'];
        final userId = responseData['user_id'].toString(); // Convert to string for storage

        // ✅ 1. Store the session variables using SharedPreferences for persistent storage
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('username', username);
        await prefs.setString('email', u);
        await prefs.setString('user_id', userId);

        // ✅ 2. Store the session variables securely using FlutterSecureStorage
        await secureStorage.write(key: 'username', value: username);
        await secureStorage.write(key: 'email', value: u);
        await secureStorage.write(key: 'user_id', value: userId);

        _showSnack("Login successful");

        // ✅ 3. Navigate to home
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => MealsHomePage(
              userId: userId,
              username: username,
            ),
          ),
        );
      } else {
        _showSnack(responseData['message'] ?? "Invalid credentials");
      }
    } catch (error) {
      debugPrint('Login error: $error');
      _showSnack("Server connection failed. Check if backend is running.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Show snack bar for notifications
  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final w = mq.size.width;
    final double sidePad = (w * 0.06).clamp(16.0, 22.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(sidePad, 14, sidePad, 10),
                  child: _HeaderCard(),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: sidePad, vertical: 6),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text("Sign in", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF151515))),
                        const SizedBox(height: 4),
                        const Text("Welcome back! Login to continue.", style: TextStyle(color: Color(0xFF6E6E6E), fontSize: 14)),
                        const SizedBox(height: 24),

                        _ColorField(
                          controller: _userCtrl,
                          label: "Username / Email",
                          hint: "Enter your email",
                          icon: Icons.alternate_email_rounded,
                        ),
                        const SizedBox(height: 16),

                        _ColorPasswordField(
                          controller: _passCtrl,
                          label: "Password",
                          hint: "Enter password",
                          obscure: _obscure,
                          onToggle: () => setState(() => _obscure = !_obscure),
                          onSubmitted: (_) => _handleLogin(),
                        ),

                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {},
                            child: const Text("Forgot password?", style: TextStyle(color: Color(0xFF6A5AE0), fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Login Button
                        SizedBox(
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFF6A00),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              elevation: 0,
                            ),
                            child: _loading
                                ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                : const Text("Login", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                        ),

                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Don’t have an account? ", style: TextStyle(color: Color(0xFF6E6E6E))),
                            InkWell(
                              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignUpPage())),
                              child: const Text("Sign up", style: TextStyle(color: Color(0xFF0E7CFF), fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ],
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

// ---------------- UI COMPONENTS ----------------

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF0E7CFF), Color(0xFF6A5AE0), Color(0xFFFF6A00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.restaurant_menu, color: Colors.white, size: 40),
          SizedBox(height: 10),
          Text("Mumma's Kitchen", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          Text("Healthy • Homemade • On-time", style: TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }
}

class _ColorField extends StatelessWidget {
  final TextEditingController controller;
  final String label, hint;
  final IconData icon;

  const _ColorField({required this.controller, required this.label, required this.hint, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF6A5AE0)),
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF6F7FB),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}

class _ColorPasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String label, hint;
  final bool obscure;
  final VoidCallback onToggle;
  final ValueChanged<String>? onSubmitted;

  const _ColorPasswordField({required this.controller, required this.label, required this.hint, required this.obscure, required this.onToggle, this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFFFF6A00)),
            suffixIcon: IconButton(onPressed: onToggle, icon: Icon(obscure ? Icons.visibility_off : Icons.visibility)),
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF6F7FB),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }
}
