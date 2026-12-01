import 'dart:math' as math;
import 'package:flutter/material.dart';

/// CustomPainter that draws an Automotive Engineering Blueprint / Technical Sketch
/// featuring a heavy truck, passenger sedan, and coach bus on a perspective grid.
class BlueprintVehiclesPainter extends CustomPainter {
  final Color lineColor;
  final Color accentColor;
  final Color gridColor;

  const BlueprintVehiclesPainter({
    required this.lineColor,
    required this.accentColor,
    required this.gridColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawBlueprintGrid(canvas, size);
    _drawTechnicalArcs(canvas, size);

    // Scale drawing proportionally to available width/height
    final w = size.width;
    final h = size.height;

    // 1. Heavy Cargo Truck (left-back)
    _drawTruck(
      canvas,
      Offset(w * 0.04, h * 0.22),
      Size(w * 0.44, h * 0.62),
    );

    // 2. Coach Bus (right-back)
    _drawBus(
      canvas,
      Offset(w * 0.48, h * 0.24),
      Size(w * 0.48, h * 0.56),
    );

    // 3. Passenger Sedan (center-front, overlapping)
    _drawCar(
      canvas,
      Offset(w * 0.23, h * 0.50),
      Size(w * 0.48, h * 0.40),
    );
  }

  void _drawBlueprintGrid(Canvas canvas, Size size) {
    final minorPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.14)
      ..strokeWidth = 0.7;

    final majorPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.26)
      ..strokeWidth = 1.0;

    const step = 24.0;
    for (double x = 0; x <= size.width; x += step) {
      final isMajor = (x ~/ step) % 4 == 0;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        isMajor ? majorPaint : minorPaint,
      );
    }
    for (double y = 0; y <= size.height; y += step) {
      final isMajor = (y ~/ step) % 4 == 0;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        isMajor ? majorPaint : minorPaint,
      );
    }

    // Ground baseline
    final groundPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(0, size.height * 0.88),
      Offset(size.width, size.height * 0.88),
      groundPaint,
    );
  }

  void _drawTechnicalArcs(Canvas canvas, Size size) {
    final arcPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width * 0.50, size.height * 0.55),
        radius: size.width * 0.42,
      ),
      -math.pi * 0.85,
      math.pi * 0.65,
      false,
      arcPaint,
    );

    // Diagonal engineering construction lines
    final diagPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.12)
      ..strokeWidth = 0.8;
    canvas.drawLine(
      Offset(0, size.height * 0.92),
      Offset(size.width * 0.35, size.height * 0.05),
      diagPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.65, size.height * 0.95),
      Offset(size.width, size.height * 0.12),
      diagPaint,
    );
  }

  Paint get _primaryStroke => Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round;

  Paint get _detailStroke => Paint()
        ..color = accentColor.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeJoin = StrokeJoin.round;

  Paint get _fillTint => Paint()
        ..color = accentColor.withValues(alpha: 0.07)
        ..style = PaintingStyle.fill;

  void _drawWheel(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(center, radius, _fillTint);
    canvas.drawCircle(center, radius, _primaryStroke);
    canvas.drawCircle(center, radius * 0.62, _detailStroke);
    canvas.drawCircle(center, radius * 0.24, _primaryStroke);
    // Spokes
    for (int i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i;
      canvas.drawLine(
        Offset(
          center.dx + math.cos(angle) * radius * 0.24,
          center.dy + math.sin(angle) * radius * 0.24,
        ),
        Offset(
          center.dx + math.cos(angle) * radius * 0.62,
          center.dy + math.sin(angle) * radius * 0.62,
        ),
        _detailStroke,
      );
    }
  }

  void _drawTruck(Canvas canvas, Offset origin, Size box) {
    final x = origin.dx;
    final y = origin.dy;
    final w = box.width;
    final h = box.height;

    // Cargo trailer box (perspective)
    final trailer = Path()
      ..moveTo(x + w * 0.30, y + h * 0.12)
      ..lineTo(x + w * 0.96, y + h * 0.04)
      ..lineTo(x + w * 0.96, y + h * 0.66)
      ..lineTo(x + w * 0.30, y + h * 0.72)
      ..close();
    canvas.drawPath(trailer, _fillTint);
    canvas.drawPath(trailer, _primaryStroke);

    // Trailer vertical ribs
    for (int i = 1; i <= 5; i++) {
      final t = i / 6.0;
      final rx = x + w * (0.30 + t * 0.66);
      final topY = y + h * (0.12 - t * 0.08);
      final botY = y + h * (0.72 - t * 0.06);
      canvas.drawLine(Offset(rx, topY), Offset(rx, botY), _detailStroke);
    }

    // Cab outline
    final cab = Path()
      ..moveTo(x + w * 0.03, y + h * 0.42)
      ..lineTo(x + w * 0.08, y + h * 0.16)
      ..lineTo(x + w * 0.29, y + h * 0.14)
      ..lineTo(x + w * 0.29, y + h * 0.76)
      ..lineTo(x + w * 0.03, y + h * 0.76)
      ..close();
    canvas.drawPath(cab, _fillTint);
    canvas.drawPath(cab, _primaryStroke);

    // Windshield
    final windshield = Path()
      ..moveTo(x + w * 0.06, y + h * 0.40)
      ..lineTo(x + w * 0.10, y + h * 0.21)
      ..lineTo(x + w * 0.25, y + h * 0.20)
      ..lineTo(x + w * 0.25, y + h * 0.40)
      ..close();
    canvas.drawPath(windshield, _detailStroke);

    // Grille lines
    for (int i = 0; i < 4; i++) {
      final gy = y + h * (0.50 + i * 0.045);
      canvas.drawLine(
        Offset(x + w * 0.06, gy),
        Offset(x + w * 0.22, gy),
        _detailStroke,
      );
    }

    // Wheels
    _drawWheel(canvas, Offset(x + w * 0.16, y + h * 0.78), w * 0.085);
    _drawWheel(canvas, Offset(x + w * 0.44, y + h * 0.75), w * 0.078);
    _drawWheel(canvas, Offset(x + w * 0.80, y + h * 0.71), w * 0.072);
  }

  void _drawBus(Canvas canvas, Offset origin, Size box) {
    final x = origin.dx;
    final y = origin.dy;
    final w = box.width;
    final h = box.height;

    // Bus body
    final body = Path()
      ..moveTo(x + w * 0.05, y + h * 0.14)
      ..lineTo(x + w * 0.90, y + h * 0.08)
      ..quadraticBezierTo(
        x + w * 0.97,
        y + h * 0.10,
        x + w * 0.96,
        y + h * 0.22,
      )
      ..lineTo(x + w * 0.96, y + h * 0.72)
      ..lineTo(x + w * 0.05, y + h * 0.76)
      ..close();
    canvas.drawPath(body, _fillTint);
    canvas.drawPath(body, _primaryStroke);

    // Side windows strip
    final winStrip = Path()
      ..moveTo(x + w * 0.08, y + h * 0.20)
      ..lineTo(x + w * 0.76, y + h * 0.15)
      ..lineTo(x + w * 0.76, y + h * 0.40)
      ..lineTo(x + w * 0.08, y + h * 0.43)
      ..close();
    canvas.drawPath(winStrip, _detailStroke);

    // Window dividers
    for (int i = 1; i <= 5; i++) {
      final t = i / 6.0;
      final wx = x + w * (0.08 + t * 0.68);
      canvas.drawLine(
        Offset(wx, y + h * (0.20 - t * 0.05)),
        Offset(wx, y + h * (0.43 - t * 0.03)),
        _detailStroke,
      );
    }

    // Front windshield
    final frontWin = Path()
      ..moveTo(x + w * 0.79, y + h * 0.15)
      ..lineTo(x + w * 0.93, y + h * 0.16)
      ..lineTo(x + w * 0.93, y + h * 0.44)
      ..lineTo(x + w * 0.79, y + h * 0.44)
      ..close();
    canvas.drawPath(frontWin, _detailStroke);

    // Wheels
    _drawWheel(canvas, Offset(x + w * 0.24, y + h * 0.77), w * 0.075);
    _drawWheel(canvas, Offset(x + w * 0.78, y + h * 0.74), w * 0.075);
  }

  void _drawCar(Canvas canvas, Offset origin, Size box) {
    final x = origin.dx;
    final y = origin.dy;
    final w = box.width;
    final h = box.height;

    // Sedan silhouette
    final carBody = Path()
      ..moveTo(x + w * 0.04, y + h * 0.64)
      ..lineTo(x + w * 0.07, y + h * 0.46)
      ..lineTo(x + w * 0.24, y + h * 0.42)
      ..quadraticBezierTo(
        x + w * 0.36,
        y + h * 0.14,
        x + w * 0.56,
        y + h * 0.14,
      )
      ..lineTo(x + w * 0.78, y + h * 0.38)
      ..quadraticBezierTo(
        x + w * 0.96,
        y + h * 0.42,
        x + w * 0.97,
        y + h * 0.60,
      )
      ..lineTo(x + w * 0.95, y + h * 0.72)
      ..lineTo(x + w * 0.05, y + h * 0.72)
      ..close();
    canvas.drawPath(carBody, _fillTint);
    canvas.drawPath(carBody, _primaryStroke);

    // Side greenhouse windows
    final windows = Path()
      ..moveTo(x + w * 0.27, y + h * 0.40)
      ..quadraticBezierTo(
        x + w * 0.38,
        y + h * 0.19,
        x + w * 0.54,
        y + h * 0.19,
      )
      ..lineTo(x + w * 0.70, y + h * 0.38)
      ..close();
    canvas.drawPath(windows, _detailStroke);

    // B-pillar
    canvas.drawLine(
      Offset(x + w * 0.49, y + h * 0.19),
      Offset(x + w * 0.49, y + h * 0.39),
      _detailStroke,
    );

    // Shoulder character line
    canvas.drawLine(
      Offset(x + w * 0.10, y + h * 0.52),
      Offset(x + w * 0.88, y + h * 0.52),
      _detailStroke,
    );

    // Wheels
    _drawWheel(canvas, Offset(x + w * 0.23, y + h * 0.73), w * 0.095);
    _drawWheel(canvas, Offset(x + w * 0.77, y + h * 0.73), w * 0.095);
  }

  @override
  bool shouldRepaint(covariant BlueprintVehiclesPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.gridColor != gridColor;
  }
}
