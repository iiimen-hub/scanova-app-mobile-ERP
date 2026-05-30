import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scanova/widgets/splash_screen.dart';
import 'package:scanova/theme/language_provider.dart';

const kCrimson  = Color(0xFFB01254);
const kTextDark = Color(0xFF1A1A1A);
const kTextGrey = Color(0xFF9E9E9E);
const kBorder   = Color(0xFFE0E0E0);
const kBackgroundLight = Color(0xFFF8F9FA);
const kSuccess  = Color(0xFF4CAF50);
const kWarning  = Color(0xFFFFC107);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SCANOVA ERP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: kCrimson,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: const ColorScheme.light(
          primary: kCrimson,
          secondary: kCrimson,
          background: Colors.white,
        ),
        fontFamily: 'Roboto',
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kCrimson,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}