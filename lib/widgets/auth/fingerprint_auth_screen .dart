// lib/widgets/auth/fingerprint_auth_screen.dart

import 'package:flutter/material.dart';
import 'package:scanova/service/biometric_service.dart';
import 'package:scanova/main.dart';

// ── États (Déplacé ici pour être visible par le State) ─────────────────
enum _FingerprintState { idle, scanning, success, failed, unavailable }

class FingerprintAuthScreen extends StatefulWidget {
  final VoidCallback? onSuccess;
  final VoidCallback? onCancel;

  const FingerprintAuthScreen({
    super.key,
    this.onSuccess,
    this.onCancel,
  });

  @override
  State<FingerprintAuthScreen> createState() => _FingerprintAuthScreenState();
}

class _FingerprintAuthScreenState extends State<FingerprintAuthScreen>
    with SingleTickerProviderStateMixin {

  final BiometricService _biometricService = BiometricService();

  _FingerprintState _state = _FingerprintState.idle;
  String _statusMessage = 'Appuyez sur le bouton pour scanner votre empreinte';
  bool _isLoading = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // FIX: Lance la vérification après le premier frame pour éviter tout conflit d'initialisation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBiometricAvailability();
    });
  }

  Future<void> _checkBiometricAvailability() async {
    final available = await _biometricService.isBiometricAvailable();
    if (!available && mounted) {
      setState(() {
        _state = _FingerprintState.unavailable;
        _statusMessage = 'Aucun capteur biométrique disponible sur cet appareil';
      });
    }
  }

  Future<void> _authenticate() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _state = _FingerprintState.scanning;
      _statusMessage = 'Scan en cours…';
    });

    final result = await _biometricService.authenticate(
      reason: 'Confirmez votre identité pour accéder à Scanova',
    );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result.success) {
        _state = _FingerprintState.success;
        _statusMessage = 'Empreinte reconnue !';
      } else {
        _state = _FingerprintState.failed;
        _statusMessage = result.message;
      }
    });

    if (result.success) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) widget.onSuccess?.call();
    }
  }

  void _reset() {
    setState(() {
      _state = _FingerprintState.idle;
      _statusMessage = 'Appuyez sur le bouton pour scanner votre empreinte';
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: const BoxDecoration(
        color: kCrimson,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _TopoPatternPainter()),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: widget.onCancel ?? () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Empreinte digitale',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          _buildFingerprintIcon(),
          const SizedBox(height: 40),
          _buildStatusMessage(),
          const SizedBox(height: 48),
          if (_state == _FingerprintState.failed) _buildRetryButton(),
          if (_state != _FingerprintState.failed &&
              _state != _FingerprintState.unavailable)
            _buildScanButton(),
          const SizedBox(height: 24),
          _buildCancelLink(),
        ],
      ),
    );
  }

  Widget _buildFingerprintIcon() {
    final Color iconColor = switch (_state) {
      _FingerprintState.success    => Colors.green,
      _FingerprintState.failed     => Colors.redAccent,
      _FingerprintState.scanning   => kCrimson.withOpacity(0.7),
      _                            => kCrimson,
    };

    final IconData icon = _state == _FingerprintState.success
        ? Icons.check_circle_outline_rounded
        : Icons.fingerprint;

    return ScaleTransition(
      scale: _state == _FingerprintState.scanning
          ? _pulseAnimation
          : const AlwaysStoppedAnimation(1.0),
      child: Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: iconColor.withOpacity(0.1),
          border: Border.all(color: iconColor.withOpacity(0.3), width: 2),
        ),
        child: Icon(icon, size: 80, color: iconColor),
      ),
    );
  }

  Widget _buildStatusMessage() {
    final Color textColor = switch (_state) {
      _FingerprintState.success  => Colors.green.shade700,
      _FingerprintState.failed   => Colors.red.shade700,
      _FingerprintState.scanning => kCrimson,
      _                          => Colors.grey.shade700,
    };

    return Column(
      children: [
        Text(
          switch (_state) {
            _FingerprintState.success     => 'Accès accordé',
            _FingerprintState.failed      => 'Échec de la vérification',
            _FingerprintState.scanning    => 'Vérification…',
            _FingerprintState.unavailable => 'Non disponible',
            _FingerprintState.idle        => 'Scanner l\'empreinte',
          },
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _statusMessage,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey.shade600,
            height: 1.5,
         ),
        ),
      ],
    );
  }

  Widget _buildScanButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _authenticate,
        style: ElevatedButton.styleFrom(
          backgroundColor: kCrimson,
          disabledBackgroundColor: kCrimson.withOpacity(0.6),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.fingerprint, size: 22),
                  SizedBox(width: 10),
                  Text(
                    'Scanner l\'empreinte',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildRetryButton() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () {
              _reset();
              Future.delayed(const Duration(milliseconds: 100), _authenticate);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: kCrimson,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: const Text(
              'Réessayer',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCancelLink() {
    return GestureDetector(
      onTap: widget.onCancel ?? () => Navigator.pop(context),
      child: const Text(
        'Utiliser le mot de passe',
        style: TextStyle(
          color: kCrimson,
          fontWeight: FontWeight.w600,
          fontSize: 15,
          decoration: TextDecoration.underline,
          decorationColor: kCrimson,
        ),
      ),
    );
  }
}

// ── Painter décoratif ──────────────────────────────────────────────
class _TopoPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (int i = 0; i < 6; i++) {
      final path = Path();
      final offset = i * 28.0;
      path.moveTo(0, size.height * 0.3 + offset);
      path.quadraticBezierTo(
        size.width * 0.3, size.height * 0.1 + offset,
        size.width * 0.6, size.height * 0.4 + offset,
      );
      path.quadraticBezierTo(
        size.width * 0.8, size.height * 0.6 + offset,
        size.width, size.height * 0.35 + offset,
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_TopoPatternPainter oldDelegate) => false;
}