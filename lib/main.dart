import 'package:flutter/material.dart';
import 'package:gallery_app/screens/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://pieppjbkgilhteycrqmf.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBpZXBwamJrZ2lsaHRleWNycW1mIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzUxOTc0NzgsImV4cCI6MjA5MDc3MzQ3OH0.cStncS1uuONNjuV2NN-6xMze4FEF6NCFXQ-VJSQIZKc',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}