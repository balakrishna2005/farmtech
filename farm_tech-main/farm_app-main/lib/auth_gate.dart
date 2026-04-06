import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/login_page.dart';
import 'screens/signup_page.dart'; // Adjust the path if needed
import 'screens/home_page.dart'; // Make sure this path and file exist and contains HomePage class

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // 🕐 Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ✅ User is logged in -> Go to HomePage
        if (snapshot.hasData) {
          return const HomePage(); // Replace with your actual HomePage class
        }

        // ❌ Not logged in -> Show LoginPage
        return const LoginPage(); // Replace with your actual LoginPage class
      },
    );
  }
}
