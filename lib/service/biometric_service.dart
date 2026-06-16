// lib/services/biometric_service.dart
// ============================================================
// Service : Authentification par empreinte digitale (local_auth)
// ============================================================

import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth/error_codes.dart' as auth_error;

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  /// Vérifie si le matériel biométrique est disponible
  Future<bool> isBiometricAvailable() async {
    try {
      final bool isAvailable = await _auth.canCheckBiometrics;
      final bool isDeviceSupported = await _auth.isDeviceSupported();
      return isAvailable && isDeviceSupported;
    } on PlatformException {
      return false;
    }
  }

  /// Retourne les types biométriques disponibles sur l'appareil
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException {
      return [];
    }
  }

  /// Lance l'authentification biométrique (empreinte / Face ID natif)
  /// Retourne un [BiometricResult] avec le statut et le message
  Future<BiometricResult> authenticate({
    String reason = 'Veuillez vous authentifier pour accéder à Scanova',
  }) async {
    try {
      final bool authenticated = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          stickyAuth: true,        // garde la boîte de dialogue ouverte si l'app passe en arrière-plan
          biometricOnly: true,     // n'autorise pas le PIN/mot de passe comme secours
          sensitiveTransaction: true,
          useErrorDialogs: true,
        ),
      );

      if (authenticated) {
        return BiometricResult(
          success: true,
          message: 'Authentification réussie',
        );
      } else {
        return BiometricResult(
          success: false,
          message: 'Authentification annulée',
        );
      }
    } on PlatformException catch (e) {
      return _handlePlatformException(e);
    }
  }

  BiometricResult _handlePlatformException(PlatformException e) {
    switch (e.code) {
      case auth_error.notAvailable:
        return BiometricResult(
          success: false,
          message: 'Biométrie non disponible sur cet appareil',
          errorCode: e.code,
        );
      case auth_error.notEnrolled:
        return BiometricResult(
          success: false,
          message: 'Aucune empreinte enregistrée. Veuillez en ajouter dans les paramètres.',
          errorCode: e.code,
        );
      case auth_error.lockedOut:
        return BiometricResult(
          success: false,
          message: 'Trop de tentatives. Réessayez dans quelques instants.',
          errorCode: e.code,
        );
      case auth_error.permanentlyLockedOut:
        return BiometricResult(
          success: false,
          message: 'Biométrie bloquée. Déverrouillez via PIN/mot de passe.',
          errorCode: e.code,
        );
      default:
        return BiometricResult(
          success: false,
          message: 'Erreur : ${e.message ?? e.code}',
          errorCode: e.code,
        );
    }
  }
}

/// Résultat de l'authentification biométrique
class BiometricResult {
  final bool success;
  final String message;
  final String? errorCode;

  BiometricResult({
    required this.success,
    required this.message,
    this.errorCode,
  });
}
