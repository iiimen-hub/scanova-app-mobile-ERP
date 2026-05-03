import 'package:flutter/material.dart';
import '../../service/auth_service.dart';
import 'auth_text_field.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // 1. Définir les contrôleurs
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Mot de passe'),
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                // 2. Insérer la logique ici
                dynamic result = await _authService.signInWithEmail(
                  _emailController.text.trim(),
                  _passwordController.text.trim(),
                );

                if (result == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Échec de la connexion. Vérifiez vos identifiants.")),
                  );
                }
                // Si réussi, le AuthWrapper dans main.dart s'occupe de la redirection
              },
              child: const Text("Se connecter"),
            ),
          ],
        ),
      ),
    );
  }
}