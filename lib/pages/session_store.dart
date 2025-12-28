import 'package:shared_preferences/shared_preferences.dart';

class SessionStore {
  // Store session data (username and userId)
  static Future<void> saveSession(String username, String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true); // Mark as logged in
    await prefs.setString('username', username);
    await prefs.setString('userId', userId);
  }

  // Retrieve session data (username and userId)
  static Future<Map<String, String?>> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    String? username = prefs.getString('username');
    String? userId = prefs.getString('userId');

    return {
      'username': username,
      'userId': userId,
    };
  }

  // Check if the user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false; // Default is false if not set
  }

  // Clear session data (logout)
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('isLoggedIn');
    await prefs.remove('username');
    await prefs.remove('userId');
  }
}
