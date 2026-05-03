import 'package:flutter/material.dart';
import 'package:scanova/main.dart';
import 'package:scanova/theme/wave_header.dart';
import 'package:scanova/widgets/auth/auth_text_field.dart';
import 'package:scanova/widgets/primary_button.dart';

import '../../service/auth_service.dart';


class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // Contrôleurs pour récupérer les saisies utilisateur
  final _emailCtrl           = TextEditingController();
  final _passwordCtrl        = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  // Instance du service d'authentification Firebase
  final _authService         = AuthService();

  @override
  void dispose() {
    // Libération de la mémoire
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const WaveHeader(height: 220),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 28),

                  // Titre avec les couleurs globales de main.dart
                  Text(
                    'Sign up',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: kTextDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(width: 36, height: 3, color: kCrimson),
                  const SizedBox(height: 28),

                  // Champ Email
                  AuthTextField(
                    label: 'Email',
                    hint: 'enter your email',
                    controller: _emailCtrl,
                    prefixIcon: Icons.mail_outline,
                  ),
                  const SizedBox(height: 22),

                  // Champ Mot de passe
                  AuthTextField(
                    label: 'Password',
                    hint: 'enter your password',
                    isPassword: true,
                    controller: _passwordCtrl,
                    prefixIcon: Icons.lock_outline,
                  ),
                  const SizedBox(height: 22),

                  // Confirmation Mot de passe
                  AuthTextField(
                    label: 'Confirm Password',
                    hint: 'confirm your password',
                    isPassword: true,
                    controller: _confirmPasswordCtrl,
                    prefixIcon: Icons.lock_outline,
                  ),
                  const SizedBox(height: 36),

                  // Bouton d'inscription avec logique Firebase
                  PrimaryButton(
                    label: 'Create Account',
                    onTap: () async {
                      if (_passwordCtrl.text == _confirmPasswordCtrl.text) {
                        final user = await _authService.registerWithEmail(
                          _emailCtrl.text.trim(),
                          _passwordCtrl.text.trim(),
                        );

                        // Correction des "async gaps" (image_4e9bbe.jpg)
                        if (!mounted) return;

                        if (user != null) {
                          Navigator.pop(context); // Retour au login en cas de succès
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Échec de l'inscription")),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Les mots de passe ne correspondent pas")),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 24),

                  // Lien vers la page de connexion
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an Account! ',
                          style: TextStyle(fontSize: 13, color: kTextGrey),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text(
                            'Login',
                            style: TextStyle(
                              fontSize: 13,
                              color: kCrimson,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}