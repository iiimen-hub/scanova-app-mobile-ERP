// lib/screens/face_auth_screen.dart
// ============================================================
// Écran : Authentification par visage — ML Kit + Camera
// ============================================================

import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:scanova/service/face_detection_service.dart';
import 'package:scanova/widgets/biometric/face_overlay_painter.dart';

class FaceAuthScreen extends StatefulWidget {
  final VoidCallback? onSuccess;
  final VoidCallback? onCancel;

  const FaceAuthScreen({
    super.key,
    this.onSuccess,
    this.onCancel,
  });

  @override
  State<FaceAuthScreen> createState() => _FaceAuthScreenState();
}

class _FaceAuthScreenState extends State<FaceAuthScreen>
    with WidgetsBindingObserver {
  // ---- Couleurs Scanova ----
  static const _primary = Color(0xFFB0305A);
  static const _white = Colors.white;

  // ---- Caméra & ML Kit ----
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  final FaceDetectionService _faceService = FaceDetectionService();
  bool _isProcessingFrame = false;

  // ---- État UI ----
  _FaceAuthState _state = _FaceAuthState.initializing;
  String _instruction = 'Initialisation de la caméra…';
  List<Face> _detectedFaces = [];
  Size _imageSize = Size.zero;
  bool _isFrontCamera = true;
  int _successFrameCount = 0;
  static const int _requiredSuccessFrames = 8; // frames consécutives requises

  // ---- Anti-spoofing simple : liveness check ----
  bool _livenessCheckPassed = false;
  bool _blinkRequired = true;
  Timer? _instructionTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _faceService.initialize();
    _initCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      _stopCamera();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  // ---- Initialisation caméra ----

  Future<void> _initCamera() async {
    // Permission caméra
    final status = await Permission.camera.request();
    if (status.isDenied && mounted) {
      setState(() {
        _state = _FaceAuthState.permissionDenied;
        _instruction = 'Permission caméra requise';
      });
      return;
    }

    _cameras = await availableCameras();
    if (_cameras == null || _cameras!.isEmpty) {
      if (mounted) {
        setState(() {
          _state = _FaceAuthState.error;
          _instruction = 'Aucune caméra disponible';
        });
      }
      return;
    }

    // Sélectionner la caméra frontale par défaut
    final CameraDescription camera = _cameras!.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => _cameras!.first,
    );

    await _startCamera(camera);
  }

  Future<void> _startCamera(CameraDescription camera) async {
    _cameraController = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );

    try {
      await _cameraController!.initialize();
      if (!mounted) return;

      setState(() {
        _state = _FaceAuthState.scanning;
        _instruction = 'Placez votre visage dans le cadre';
        _imageSize = Size(
          _cameraController!.value.previewSize!.height,
          _cameraController!.value.previewSize!.width,
        );
      });

      // Démarrer le stream d'images
      await _cameraController!.startImageStream(_onCameraFrame);
      _startInstructionCycle();
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = _FaceAuthState.error;
          _instruction = 'Erreur caméra : $e';
        });
      }
    }
  }

  void _stopCamera() {
    _cameraController?.stopImageStream();
    _cameraController?.dispose();
    _cameraController = null;
  }

  // ---- Traitement des frames ML Kit ----

  Future<void> _onCameraFrame(CameraImage image) async {
    if (_isProcessingFrame || _state != _FaceAuthState.scanning) return;
    _isProcessingFrame = true;

    try {
      final camera = _cameras!.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras!.first,
      );

      final result = await _faceService.detectFacesFromCameraImage(
        cameraImage: image,
        camera: camera,
      );

      if (!mounted) return;

      setState(() {
        _detectedFaces = result.faces;
      });

      if (result.isSuccess) {
        _handleFaceDetected(result);
      } else {
        _successFrameCount = 0;
        if (mounted) {
          setState(() => _instruction = result.message);
        }
      }
    } finally {
      _isProcessingFrame = false;
    }
  }

  void _handleFaceDetected(FaceDetectionResult result) {
    // Liveness check : détection du clignotement
    if (_blinkRequired) {
      final eyesClosed = !result.isEyeOpen;
      if (eyesClosed) {
        _blinkRequired = false;
        _livenessCheckPassed = true;
        if (mounted) setState(() => _instruction = 'Parfait ! Restez immobile…');
      } else {
        if (mounted) {
          setState(() => _instruction = 'Clignez des yeux pour confirmer votre présence');
        }
        return; // Attente du clignotement
      }
    }

    _successFrameCount++;

    if (_successFrameCount >= _requiredSuccessFrames && _livenessCheckPassed) {
      _onAuthSuccess();
    } else {
      final progress = (_successFrameCount / _requiredSuccessFrames * 100).round();
      if (mounted) setState(() => _instruction = 'Vérification… $progress%');
    }
  }

  void _onAuthSuccess() {
    if (_state == _FaceAuthState.success) return;

    _cameraController?.stopImageStream();
    _instructionTimer?.cancel();

    setState(() {
      _state = _FaceAuthState.success;
      _instruction = 'Visage reconnu !';
    });

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) widget.onSuccess?.call();
    });
  }

  void _startInstructionCycle() {
    _instructionTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) {
        if (_state == _FaceAuthState.scanning && _detectedFaces.isEmpty) {
          if (mounted) {
            setState(() {
              _instruction = 'Assurez-vous d\'être dans un endroit bien éclairé';
            });
          }
        }
      },
    );
  }

  // ---- Actions UI ----

  void _retryCamera() {
    setState(() {
      _state = _FaceAuthState.initializing;
      _successFrameCount = 0;
      _livenessCheckPassed = false;
      _blinkRequired = true;
      _detectedFaces = [];
    });
    _initCamera();
  }

  void _switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;
    _stopCamera();
    _isFrontCamera = !_isFrontCamera;
    final camera = _cameras!.firstWhere(
      (c) => c.lensDirection ==
          (_isFrontCamera
              ? CameraLensDirection.front
              : CameraLensDirection.back),
      orElse: () => _cameras!.first,
    );
    await _startCamera(camera);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _instructionTimer?.cancel();
    _stopCamera();
    _faceService.dispose();
    super.dispose();
  }

  // ---- Build ----

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildCameraPreview(),
          _buildTopBar(),
          _buildFaceOverlay(),
          _buildBottomPanel(),
          if (_state == _FaceAuthState.success) _buildSuccessOverlay(),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFFB0305A)),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: CameraPreview(_cameraController!),
    );
  }

  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Bouton retour
            GestureDetector(
              onTap: () {
                _stopCamera();
                widget.onCancel != null ? widget.onCancel!() : Navigator.pop(context);
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: _white,
                  size: 20,
                ),
              ),
            ),
            const Text(
              'Reconnaissance faciale',
              style: TextStyle(
                color: _white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            // Bouton retournement caméra
            GestureDetector(
              onTap: _switchCamera,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.flip_camera_ios_outlined,
                  color: _white,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaceOverlay() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const SizedBox.shrink();
    }

    return CustomPaint(
      painter: FaceOverlayPainter(
        faces: _detectedFaces,
        imageSize: _imageSize,
        screenSize: MediaQuery.of(context).size,
        isFrontCamera: _isFrontCamera,
        primaryColor: _primary,
      ),
      child: const SizedBox.expand(),
    );
  }

  Widget _buildBottomPanel() {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
        decoration: const BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Indicateur de progression
            if (_state == _FaceAuthState.scanning)
              _buildProgressBar(),

            const SizedBox(height: 16),

            // Message d'instruction
            Text(
              _instruction,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _state == _FaceAuthState.error
                    ? Colors.redAccent
                    : _white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 20),

            if (_state == _FaceAuthState.error ||
                _state == _FaceAuthState.permissionDenied)
              _buildRetryButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    final progress = _successFrameCount / _requiredSuccessFrames;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Vérification',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            Text(
              '${(progress * 100).round()}%',
              style: const TextStyle(
                color: _white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white24,
            valueColor: const AlwaysStoppedAnimation<Color>(_primary),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildRetryButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: _retryCamera,
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: _white,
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
    );
  }

  Widget _buildSuccessOverlay() {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green.withOpacity(0.15),
                border: Border.all(color: Colors.green, width: 2),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.green,
                size: 60,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Identité vérifiée',
              style: TextStyle(
                color: _white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Accès accordé à Scanova',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}

enum _FaceAuthState {
  initializing,
  scanning,
  success,
  error,
  permissionDenied,
}
