import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ Inisialisasi Supabase
  await Supabase.initialize(
    url: "https://cheuedunbbtnmlgvmhyg.supabase.co",  // ganti URL project kamu
    anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNoZXVlZHVuYmJ0bm1sZ3ZtaHlnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY1NjMwMTAsImV4cCI6MjA3MjEzOTAxMH0.9Yvf8UKfhXbKhy69081WwFlHZ9tZOAWjWKtR-PlbKJQ",                   // ganti anon key kamu
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Controler CCTV',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const AuthGate(),
    );
  }
}
