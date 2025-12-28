import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Use shared_preferences
import 'package:http/http.dart' as http;
import 'dart:convert';

class PersonalInformationPage extends StatefulWidget {
  const PersonalInformationPage({super.key});

  @override
  State<PersonalInformationPage> createState() =>
      _PersonalInformationPageState();
}

class _PersonalInformationPageState extends State<PersonalInformationPage> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  late SharedPreferences prefs; // SharedPreferences for session management

  static const Color _bg = Color(0xFFF7F6FF);
  static const Color _text = Color(0xFF14121A);
  static const Color _muted = Color(0xFF6F6A7A);
  static const Color _border = Color(0xFFEAE7F2);

  static const LinearGradient _grad = LinearGradient(
    colors: [Color(0xFF6D5DF6), Color(0xFF9C59FF), Color(0xFFFF6FB1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  @override
  void initState() {
    super.initState();
    _initPrefs();
  }

  // Initialize SharedPreferences and load user data
  Future<void> _initPrefs() async {
    prefs = await SharedPreferences.getInstance();
    _loadUserData();
  }

  // Load user data from session (SharedPreferences)
  Future<void> _loadUserData() async {
    String? email = prefs.getString('email');
    String? username = prefs.getString('username');

    setState(() {
      _email.text = email ?? "Not available";
      _name.text = username ?? "Not available";
    });

    // Fetch user data from API
    await _fetchUserData();
  }

  // Fetch user data from the API
  Future<void> _fetchUserData() async {
    final email = prefs.getString('email');
    if (email == null) return;

    try {
      final response = await http.get(
        Uri.parse('http://localhost:9090/api/personalinfo/$email'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _name.text = data['username'] ?? _name.text;
          _email.text = data['email'] ?? _email.text;
        });
      } else {
        // Handle the error if the API response is not OK
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to fetch data from the server')),
        );
      }
    } catch (e) {
      // Handle exceptions (e.g., network issues)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  // Save user data to session (SharedPreferences)
  Future<void> _saveUserData() async {
    // Check if the email matches with the stored email in SharedPreferences
    String? email = prefs.getString('email');
    if (email != null && email == _email.text) {
      await prefs.setString('username', _name.text);
      await prefs.setString('phone', _phone.text);

      // Save data to the API
      await _updateUserData();
    } else {
      // Show error if email mismatch
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Email mismatch, cannot update data')),
      );
    }
  }

  // Update user data to API
  Future<void> _updateUserData() async {
    final email = prefs.getString('email');
    final username = _name.text;
    final phone = _phone.text;

    if (email == null) {
      return;
    }

    try {
      final response = await http.put(
        Uri.parse('http://localhost:9090/api/personalinfo/$email'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'username': username,
          'phone': phone,
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Saved successfully")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error updating user data")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text("Personal Information"),
        centerTitle: true,
        elevation: 0,
        foregroundColor: _text,
        backgroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _HeaderCard(
            title: "Update your profile",
            subtitle: "Keep your information correct & up to date.",
            gradient: _grad,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _field(
                    controller: _name,
                    label: "Full Name",
                    icon: Icons.person_outline,
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _email,
                    label: "Email",
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    enabled: false,  // Disable email editing
                  ),
                  const SizedBox(height: 12),
                  _field(
                    controller: _phone,
                    label: "Phone",
                    icon: Icons.call_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: _grad,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          // Save the updated data to session
                          _saveUserData();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        "Save Changes",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "You can connect this with API later.",
                    style: TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
      enabled: enabled,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF9F8FF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF6D5DF6), width: 1.6),
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final LinearGradient gradient;

  const _HeaderCard({
    required this.title,
    required this.subtitle,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.edit_note, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
