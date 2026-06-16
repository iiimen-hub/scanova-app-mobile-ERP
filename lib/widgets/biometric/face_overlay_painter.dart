// lib/widgets/face_overlay_painter.dart
// ============================================================
// Widget : Dessin des contours de visage sur le preview caméra
// ============================================================

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceOverlayPainter extends CustomPainter {
  final List<Face> faces;
  final Size imageSize;
  final Size screenSize;
  final bool isFrontCamera;
  final Color primaryColor;

  FaceOverlayPainter({
    required this.faces,
    required this.imageSize,
    required this.screenSize,
    required this.isFrontCamera,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (imageSize == Size.zero) return;

    // ---- Guide ovale au centre ----
    _drawFaceGuide(canvas, size);

    // ---- Contours des visages détectés ----
    for (final face in faces) {
      _drawFaceBoundingBox(canvas, size, face);
      _drawFaceLandmarks(canvas, size, face);
    }
  }

  void _drawFaceGuide(Canvas canvas, Size size) {
    final Paint guidePaint = Paint()
      ..color = primaryColor.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Ovale centré
    final center = Offset(size.width / 2, size.height * 0.42);
    final ovalRect = Rect.fromCenter(
      center: center,
      width: size.width * 0.62,
      height: size.height * 0.38,
    );

    // Fond semi-transparent autour de l'ovale
    final backgroundPaint = Paint()..color = Colors.black45;
    final outerPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final ovalPath = Path()..addOval(ovalRect);
    canvas.drawPath(
      Path.combine(PathOperation.difference, outerPath, ovalPath),
      backgroundPaint,
    );

    // Bord de l'ovale
    canvas.drawOval(ovalRect, guidePaint);

    // Coins décoratifs (style scan)
    _drawCornerMarkers(canvas, ovalRect, primaryColor);
  }

  void _drawCornerMarkers(Canvas canvas, Rect rect, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    const len = 20.0;
    final corners = [
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ];
    final directions = [
      [Offset(len, 0), Offset(0, len)],
      [Offset(-len, 0), Offset(0, len)],
      [Offset(len, 0), Offset(0, -len)],
      [Offset(-len, 0), Offset(0, -len)],
    ];

    for (int i = 0; i < corners.length; i++) {
      final c = corners[i];
      canvas.drawLine(c, c + directions[i][0], paint);
      canvas.drawLine(c, c + directions[i][1], paint);
    }
  }

  void _drawFaceBoundingBox(Canvas canvas, Size size, Face face) {
    final paint = Paint()
      ..color = primaryColor.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final Rect mappedRect = _mapBoundingBox(face.boundingBox, size);
    canvas.drawRRect(
      RRect.fromRectAndRadius(mappedRect, const Radius.circular(8)),
      paint,
    );

    // Étiquette de confiance / état
    _drawLabel(canvas, mappedRect, face);
  }

  void _drawLabel(Canvas canvas, Rect rect, Face face) {
    final eyeOpen = (face.leftEyeOpenProbability ?? 0) > 0.5 &&
        (face.rightEyeOpenProbability ?? 0) > 0.5;

    final label = eyeOpen ? '✓ Vivant' : '○ Clignez des yeux';
    final color = eyeOpen ? Colors.green : Colors.orange;

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          backgroundColor: Colors.black54,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(rect.left + 4, rect.top - 20),
    );
  }

  void _drawFaceLandmarks(Canvas canvas, Size size, Face face) {
    final landmarkPaint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..style = PaintingStyle.fill;

    // Points des landmarks principaux
    final landmarks = [
      FaceLandmarkType.leftEye,
      FaceLandmarkType.rightEye,
      FaceLandmarkType.noseBase,
      FaceLandmarkType.leftMouth,
      FaceLandmarkType.rightMouth,
    ];

    for (final type in landmarks) {
      final landmark = face.landmarks[type];
      if (landmark != null) {
        final mapped = _mapPoint(
          Offset(landmark.position.x.toDouble(), landmark.position.y.toDouble()),
          size,
        );
        canvas.drawCircle(mapped, 3.5, landmarkPaint);
      }
    }
  }

  // ---- Mappings coordonnées ML Kit → écran ----

  Offset _mapPoint(Offset point, Size canvasSize) {
    final scaleX = canvasSize.width / imageSize.width;
    final scaleY = canvasSize.height / imageSize.height;

    double x = point.dx * scaleX;
    double y = point.dy * scaleY;

    // Miroir horizontal pour caméra frontale
    if (isFrontCamera) x = canvasSize.width - x;

    return Offset(x, y);
  }

  Rect _mapBoundingBox(Rect rect, Size canvasSize) {
    final topLeft = _mapPoint(rect.topLeft, canvasSize);
    final bottomRight = _mapPoint(rect.bottomRight, canvasSize);

    return Rect.fromLTRB(
      math.min(topLeft.dx, bottomRight.dx),
      math.min(topLeft.dy, bottomRight.dy),
      math.max(topLeft.dx, bottomRight.dx),
      math.max(topLeft.dy, bottomRight.dy),
    );
  }

  @override
  bool shouldRepaint(FaceOverlayPainter oldDelegate) {
    return oldDelegate.faces != faces || oldDelegate.imageSize != imageSize;
  }
}
