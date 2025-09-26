import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';

// import file page yang sudah kamu buat
import 'pages/Preventive.dart';
import 'pages/Corrective.dart';
import 'pages/Installation.dart';
import 'pages/Pullout.dart';

class DashboardPage extends StatelessWidget {
  final String userName;

  const DashboardPage({super.key, required this.userName});

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("username"); // konsisten pakai key yg sama

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hi $userName\nMari Kita Mulai\nPekerjaan hari ini",
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              // Search bar
              TextField(
                decoration: InputDecoration(
                  hintText: "Cari SPK Yang Ingin Dikerjakan",
                  prefixIcon: const Icon(Icons.search),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Menu Grid
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildMenuCard(
                      context,
                      title: "PM",
                      color: Colors.lightBlue.shade100,
                      page: const PreventivePage(),
                    ),
                    _buildMenuCard(
                      context,
                      title: "CM",
                      color: Colors.grey.shade200,
                      page: const CorrectivePage(),
                    ),
                    _buildMenuCard(
                      context,
                      title: "Install",
                      color: Colors.green.shade100,
                      page: const InstallationPage(),
                    ),
                    _buildMenuCard(
                      context,
                      title: "Pullout",
                      color: Colors.yellow.shade100,
                      page: const PulloutPage(),
                    ),
                  ],
                ),
              ),

              // Mode Aktif switch (sementara dummy)
              Row(
                children: [
                  Switch(
                    value: true,
                    onChanged: (val) {
                      // nanti kalau perlu state, ubah ke StatefulWidget
                    },
                  ),
                  const Text("Mode Aktif"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required Color color,
    required Widget page,
  }) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
