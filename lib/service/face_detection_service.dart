// lib/services/face_detection_service.dart
// ============================================================
// Service : Détection de visage avec Google ML Kit (Version Corrigée)
// ============================================================

import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart'; // ← Import important pour WriteBuffer
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:flutter/material.dart';

class FaceDetectionService {
  late FaceDetector _faceDetector;
  bool _isInitialized = false;

  /// Initialise le détecteur ML Kit avec les options souhaitées
  void initialize() {
    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        enableContours: true,         // contours précis du visage
        enableLandmarks: true,        // yeux, nez, bouche…
        enableClassification: true,   // yeux ouverts / sourire
        enableTracking: true,         // suivi entre frames (ID unique)
        minFaceSize: 0.15,            // taille minimale (15 % de l'image)
        performanceMode: FaceDetectorMode.accurate,
      ),
    );
    _isInitialized = true;
  }

  /// Analyse un [CameraImage] provenant du flux caméra
  /// [camera] : description de la caméra (pour la rotation)
  Future<FaceDetectionResult> detectFacesFromCameraImage({
    required CameraImage cameraImage,
    required CameraDescription camera,
  }) async {
    if (!_isInitialized) initialize();

    try {
      final inputImage = _buildInputImageFromCameraImage(
        cameraImage: cameraImage,
        camera: camera,
      );

      if (inputImage == null) {
        return FaceDetectionResult(
          faces: [],
          status: FaceDetectionStatus.error,
          message: 'Impossible de traiter l\'image',
        );
      }

      final List<Face> faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        return FaceDetectionResult(
          faces: [],
          status: FaceDetectionStatus.noFace,
          message: 'Aucun visage détecté',
        );
      }

      // Vérifications de qualité sur le premier visage détecté
      final Face primaryFace = faces.first;
      final qualityCheck = _checkFaceQuality(primaryFace);

      if (!qualityCheck.isValid) {
        return FaceDetectionResult(
          faces: faces,
          status: FaceDetectionStatus.lowQuality,
          message: qualityCheck.reason,
          primaryFace: primaryFace,
        );
      }

      return FaceDetectionResult(
        faces: faces,
        status: FaceDetectionStatus.detected,
        message: '${faces.length} visage(s) détecté(s)',
        primaryFace: primaryFace,
        isEyeOpen: _areEyesOpen(primaryFace),
        smileProbability: primaryFace.smilingProbability ?? 0.0,
      );
    } catch (e) {
      return FaceDetectionResult(
        faces: [],
        status: FaceDetectionStatus.error,
        message: 'Erreur de détection : $e',
      );
    }
  }

  /// Analyse une image statique (File)
  Future<FaceDetectionResult> detectFacesFromFile(File imageFile) async {
    if (!_isInitialized) initialize();

    try {
      final inputImage = InputImage.fromFile(imageFile);
      final List<Face> faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        return FaceDetectionResult(
          faces: [],
          status: FaceDetectionStatus.noFace,
          message: 'Aucun visage dans l\'image',
        );
      }

      return FaceDetectionResult(
        faces: faces,
        status: FaceDetectionStatus.detected,
        message: '${faces.length} visage(s) trouvé(s)',
        primaryFace: faces.first,
        isEyeOpen: _areEyesOpen(faces.first),
        smileProbability: faces.first.smilingProbability ?? 0.0,
      );
    } catch (e) {
      return FaceDetectionResult(
        faces: [],
        status: FaceDetectionStatus.error,
        message: 'Erreur : $e',
      );
    }
  }

  // ---- Helpers internes (MODIFIÉS POUR FIXER LE CRASH) ----

  InputImage? _buildInputImageFromCameraImage({
    required CameraImage cameraImage,
    required CameraDescription camera,
  }) {
    final InputImageRotation rotation = _rotationFromCameraDescription(camera);
    final InputImageFormat? format = _formatFromCameraImage(cameraImage);
    if (format == null) return null;

    // FIX: Fusionner tous les planes de l'image caméra dans un seul tableau de bytes
    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in cameraImage.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    // On récupère le premier plane pour les métadonnées de structure
    final plane = cameraImage.planes.first;

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(
          cameraImage.width.toDouble(),
          cameraImage.height.toDouble(),
        ),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  InputImageRotation _rotationFromCameraDescription(CameraDescription camera) {
    final sensorOrientation = camera.sensorOrientation;
    switch (sensorOrientation) {
      case 90:
        return InputImageRotation.rotation90deg;
      case 180:
        return InputImageRotation.rotation180deg;
      case 270:
        return InputImageRotation.rotation270deg;
      default:
        return InputImageRotation.rotation0deg;
    }
  }

  InputImageFormat? _formatFromCameraImage(CameraImage image) {
    switch (image.format.group) {
      case ImageFormatGroup.yuv420:
        return InputImageFormat.nv21;
      case ImageFormatGroup.bgra8888:
        return InputImageFormat.bgra8888;
      default:
        return null;
    }
  }

  _FaceQuality _checkFaceQuality(Face face) {
    // Vérifier que le visage est assez grand
    final faceArea = face.boundingBox.width * face.boundingBox.height;
    if (faceArea < 5000) {
      return _FaceQuality(false, 'Rapprochez-vous de la caméra');
    }

    // Vérifier que la tête n'est pas trop inclinée
    final headEulerY = face.headEulerAngleY ?? 0.0;
    final headEulerX = face.headEulerAngleX ?? 0.0;
    if (headEulerY.abs() > 30 || headEulerX.abs() > 20) {
      return _FaceQuality(false, 'Regardez droit vers la caméra');
    }

    return _FaceQuality(true, 'OK');
  }

  bool _areEyesOpen(Face face) {
    final leftEyeOpen = face.leftEyeOpenProbability ?? 0.0;
    final rightEyeOpen = face.rightEyeOpenProbability ?? 0.0;
    return leftEyeOpen > 0.5 && rightEyeOpen > 0.5;
  }

  /// Libère les ressources du détecteur
  void dispose() {
    if (_isInitialized) {
      _faceDetector.close();
      _isInitialized = false;
    }
  }
}

// ---- Modèles de résultat ----

enum FaceDetectionStatus { detected, noFace, lowQuality, error }

class FaceDetectionResult {
  final List<Face> faces;
  final FaceDetectionStatus status;
  final String message;
  final Face? primaryFace;
  final bool isEyeOpen;
  final double smileProbability;

  bool get isSuccess => status == FaceDetectionStatus.detected;

  FaceDetectionResult({
    required this.faces,
    required this.status,
    required this.message,
    this.primaryFace,
    this.isEyeOpen = false,
    this.smileProbability = 0.0,
  });
}

class _FaceQuality {
  final bool isValid;
  final String reason;
  _FaceQuality(this.isValid, this.reason);
}