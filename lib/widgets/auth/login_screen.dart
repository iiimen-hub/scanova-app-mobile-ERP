import 'package:flutter/material.dart';
import 'package:scanova/main.dart';
import 'package:scanova/theme/wave_header.dart';
import 'package:scanova/widgets/auth/auth_text_field.dart';
import 'package:scanova/widgets/primary_button.dart';

import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl    = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _rememberMe    = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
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
            const WaveHeader(height: 200),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 0),

                  // Title
                  const Text(
                    'Sign in',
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
                  const SizedBox(height: 16),

                  // Remember me + Forgot password
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () =>
                                setState(() => _rememberMe = !_rememberMe),
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: _rememberMe
                                    ? kCrimson
                                    : Colors.transparent,
                                border: Border.all(
                                  color:
                                      _rememberMe ? kCrimson : kTextGrey,
                                  width: 1.5,
                                ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: _rememberMe
                                  ? const Icon(Icons.check,
                                      size: 12, color: Colors.white)
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Remember Me',
                            style: TextStyle(
                                fontSize: 13, color: kTextGrey),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          // TODO: forgot password
                        },
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(
                            fontSize: 13,
                            color: kCrimson,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),

                  // Login button
                  PrimaryButton(
                    label: 'Login',
                    onTap: () {
                      // TODO: login logic
                    },
                  ),
                  const SizedBox(height: 24),

                  // Sign up link
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an Account ? ",
                          style: TextStyle(
                              fontSize: 13, color: kTextGrey),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SignUpScreen()),
                          ),
                          child: const Text(
                            'Sign up',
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