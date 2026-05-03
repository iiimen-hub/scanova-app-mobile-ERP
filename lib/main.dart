import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:scanova/widgets/auth/login_screen.dart';

// --- DÉFINITION DES CONSTANTES GLOBALES ---
// Ces variables doivent être HORS de toute classe pour être accessibles partout.
const kCrimson  = Color(0xFFB01254);
const kTextDark = Color(0xFF1A1A1A);
const kTextGrey = Color(0xFF9E9E9E);
const kBorder   = Color(0xFFE0E0E0);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    // options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SCANOVA ERP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: kCrimson, // Utilisation de la constante globale
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: kCrimson)),
          );
        }
        if (snapshot.hasData) {
          return const Scaffold(
            body: Center(child: Text("Bienvenue dans SCANOVA ERP")),
          );
        }
        return const LoginScreen();
      },
    );
  }
}