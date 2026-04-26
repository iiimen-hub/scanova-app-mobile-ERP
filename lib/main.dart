import 'package:flutter/material.dart';
import 'package:scanova/widgets/auth/login_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Auth',
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(),
    );
  }
}

const kCrimson    = Color(0xFFB01254);
const kTextDark   = Color(0xFF1A1A1A);
const kTextGrey   = Color(0xFF9E9E9E);
const kBorder     = Color(0xFFE0E0E0);