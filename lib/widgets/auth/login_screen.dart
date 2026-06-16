import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scanova/widgets/home/home_screen.dart';
import '../../main.dart';
import '../../service/auth_service.dart';
import '../../theme/language_provider.dart';
import '../../theme/wave_header.dart';
import '../primary_button.dart';
import '../translated_text.dart';
import 'auth_text_field.dart';
import 'signup_screen.dart';
import 'fingerprint_auth_screen .dart';
import 'face_auth_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() async {
    setState(() => _isLoading = true);
    dynamic result = await _authService.signInWithEmail(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: TranslatedText(
                "Échec de la connexion. Vérifiez vos identifiants.")),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  // ── 2. NAVIGATION EMPREINTE ────────────────────────────────────
  void _launchFingerprint() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FingerprintAuthScreen(
          onSuccess: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          },
          onCancel: () => Navigator.pop(context),
        ),
      ),
    );
  }

  // ── 3. NAVIGATION VISAGE ───────────────────────────────────────
  void _launchFaceId() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FaceAuthScreen(
          onSuccess: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          },
          onCancel: () => Navigator.pop(context),
        ),
      ),
    );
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
              padding: const EdgeInsets.symmetric(horizontal: 28.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 28),
                  const TranslatedText(
                    'Login',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: kTextDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(width: 36, height: 3, color: kCrimson),
                  const SizedBox(height: 32),
                  AuthTextField(
                    label: languageProvider.translateSync('Email'),
                    hint: languageProvider.translateSync('enter your email'),
                    controller: _emailController,
                    prefixIcon: Icons.mail_outline,
                  ),
                  const SizedBox(height: 20),
                  AuthTextField(
                    label: languageProvider.translateSync('Password'),
                    hint: languageProvider.translateSync('enter your password'),
                    controller: _passwordController,
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: TranslatedText(
                        'Forgot Password?',
                        style: TextStyle(
                          color: kCrimson,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(color: kCrimson))
                      : PrimaryButton(
                          label: languageProvider.translateSync('Login'),
                          onTap: _login,
                        ),
                  const SizedBox(height: 28),

                  // ── 4. SÉPARATEUR "ou se connecter" ───────────────────────
                  Row(
                    children: [
                      Expanded(
                          child: Divider(color: Colors.grey.shade300, thickness: 1)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: TranslatedText(
                          'ou se connecter',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                        ),
                      ),
                      Expanded(
                          child: Divider(color: Colors.grey.shade300, thickness: 1)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // ── 5. BOUTONS BIOMÉTRIQUES ────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _BiometricTile(
                          icon: Icons.fingerprint,
                          label: 'Empreinte',
                          onTap: _launchFingerprint,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _BiometricTile(
                          icon: Icons.face_retouching_natural,
                          label: 'Visage',
                          onTap: _launchFaceId,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // ── 6. SIGN UP ─────────────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const TranslatedText(
                        "Don't have an Account! ",
                        style: TextStyle(color: kTextGrey, fontSize: 13),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SignUpScreen()),
                          );
                        },
                        child: const TranslatedText(
                          "Sign up",
                          style: TextStyle(
                            color: kCrimson,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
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

// ── 7. WIDGET TUILE BIOMÉTRIQUE (dans le même fichier) ────────────
class _BiometricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BiometricTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: const Color(0xFFFCE8EF),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: kCrimson.withOpacity(0.18),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: kCrimson, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: kCrimson,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
