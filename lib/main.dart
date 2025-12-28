// ✅ File: lib/main.dart
import 'package:flutter/material.dart';
import 'pages/splashscreen.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Mumma's Kitchen",
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),

      // ✅ Splash → Login
      home: const SplashScreen(
        nextPage: LoginPage(),
        duration: Duration(seconds: 3),
      ),
    );
  }
}
