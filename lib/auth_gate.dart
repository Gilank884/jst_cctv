import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dashboard.dart';
import 'login_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  Future<String?> _getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("userName");
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _getSavedUser(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final savedName = snapshot.data;
        if (savedName != null) {
          return DashboardPage(userName: savedName);
        } else {
          return const LoginPage();
        }
      },
    );
  }
}
