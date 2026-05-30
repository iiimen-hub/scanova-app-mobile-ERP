import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../main.dart';
import '../../service/auth_service.dart';
import '../../theme/language_provider.dart';
import '../../theme/wave_header.dart';
import '../primary_button.dart';
import '../translated_text.dart';
import 'auth_text_field.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _signup() async {
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: TranslatedText("Veuillez entrer votre nom")),
      );
      return;
    }

    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: TranslatedText("Les mots de passe ne correspondent pas")),
      );
      return;
    }

    setState(() => _isLoading = true);
    final user = await _authService.registerWithEmail(
      _emailCtrl.text.trim(),
      _passwordCtrl.text.trim(),
    );

    if (!mounted) return;

    if (user != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'name': _nameCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        print('Error saving user data: $e');
      }

      if (!mounted) return;
      setState(() => _isLoading = false);
      Navigator.pop(context); 
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: TranslatedText("Échec de l'inscription")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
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
                  const TranslatedText(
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
                  AuthTextField(
                    label: languageProvider.translateSync('Nom complet'),
                    hint: languageProvider.translateSync('entrez votre nom'),
                    controller: _nameCtrl,
                    prefixIcon: Icons.person_outline,
                  ),
                  const SizedBox(height: 20),
                  AuthTextField(
                    label: languageProvider.translateSync('Email'),
                    hint: languageProvider.translateSync('enter your email'),
                    controller: _emailCtrl,
                    prefixIcon: Icons.mail_outline,
                  ),
                  const SizedBox(height: 20),
                  AuthTextField(
                    label: languageProvider.translateSync('Password'),
                    hint: languageProvider.translateSync('enter your password'),
                    isPassword: true,
                    controller: _passwordCtrl,
                    prefixIcon: Icons.lock_outline,
                  ),
                  const SizedBox(height: 20),
                  AuthTextField(
                    label: languageProvider.translateSync('Confirm Password'),
                    hint: languageProvider.translateSync('confirm your password'),
                    isPassword: true,
                    controller: _confirmPasswordCtrl,
                    prefixIcon: Icons.lock_outline,
                  ),
                  const SizedBox(height: 36),
                  _isLoading
                      ? const Center(child: CircularProgressIndicator(color: kCrimson))
                      : PrimaryButton(
                          label: languageProvider.translateSync('Create Account'),
                          onTap: _signup,
                        ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const TranslatedText(
                        'Already have an Account! ',
                        style: TextStyle(fontSize: 13, color: kTextGrey),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const TranslatedText(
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