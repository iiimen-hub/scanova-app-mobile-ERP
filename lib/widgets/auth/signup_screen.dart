import 'package:flutter/material.dart';
import 'package:scanova/main.dart';
import 'package:scanova/theme/wave_header.dart';
import 'package:scanova/widgets/auth/auth_text_field.dart';
import 'package:scanova/widgets/primary_button.dart';


class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _emailCtrl           = TextEditingController();
  final _passwordCtrl        = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  @override
  void dispose() {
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

                  // Title
                  const Text(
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

                  // Email
                  AuthTextField(
                    label: 'Email',
                    hint: 'enter your email',
                    controller: _emailCtrl,
                    prefixIcon: Icons.mail_outline,
                  ),
                  const SizedBox(height: 22),

                  // Password
                  AuthTextField(
                    label: 'Password',
                    hint: 'enter your password',
                    isPassword: true,
                    controller: _passwordCtrl,
                    prefixIcon: Icons.lock_outline,
                  ),
                  const SizedBox(height: 22),

                  // Confirm Password
                  AuthTextField(
                    label: 'Confirm Password',
                    hint: 'confirm your password',
                    isPassword: true,
                    controller: _confirmPasswordCtrl,
                    prefixIcon: Icons.lock_outline,
                  ),
                  const SizedBox(height: 36),

                  // Create Account button
                  PrimaryButton(
                    label: 'Create Account',
                    onTap: () {
                      // TODO: signup logic
                    },
                  ),
                  const SizedBox(height: 24),

                  // Login link
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Already have an Account! ',
                          style: TextStyle(
                              fontSize: 13, color: kTextGrey),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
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