import 'package:flutter/material.dart';
import 'package:harvest_haven_mobile/core/theme/colors.dart';

/// CustomPaint metallic-green check circle with blue confetti dots and
/// squiggles matching Figma `Transfer Money#3.png`.
class ConfettiCheckBadge extends StatelessWidget {
  const ConfettiCheckBadge({super.key, this.size = 160});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ConfettiCheckPainter()),
    );
  }
}

class _ConfettiCheckPainter extends CustomPainter {
  static const _confettiBlue = Color(0xFF3366FF);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final circleRadius = size.width * 0.25;
    final circleRect = Rect.fromCircle(
      center: Offset(cx, cy),
      radius: circleRadius,
    );

    // 1. Metallic green gradient circle
    final circlePaint = Paint()
      ..shader = AppColors.primaryGradient.createShader(circleRect);
    canvas.drawCircle(Offset(cx, cy), circleRadius, circlePaint);

    // 2. Crisp white checkmark
    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.width * 0.032).clamp(3.0, 5.5)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final checkPath = Path()
      ..moveTo(cx - circleRadius * 0.36, cy + circleRadius * 0.02)
      ..lineTo(cx - circleRadius * 0.08, cy + circleRadius * 0.30)
      ..lineTo(cx + circleRadius * 0.38, cy - circleRadius * 0.24);
    canvas.drawPath(checkPath, checkPaint);

    // 3. Blue confetti dots around the badge
    final dotPaint = Paint()..color = _confettiBlue;
    final dots = [
      (Offset(cx - size.width * 0.10, cy - size.height * 0.36), 3.6),
      (Offset(cx - size.width * 0.04, cy - size.height * 0.31), 2.3),
      (Offset(cx - size.width * 0.24, cy - size.height * 0.14), 4.0),
      (Offset(cx + size.width * 0.30, cy - size.height * 0.06), 3.4),
      (Offset(cx - size.width * 0.16, cy + size.height * 0.28), 3.6),
      (Offset(cx + size.width * 0.02, cy + size.height * 0.33), 2.4),
      (Offset(cx + size.width * 0.09, cy + size.height * 0.35), 3.6),
    ];
    for (final (pos, r) in dots) {
      canvas.drawCircle(pos, r, dotPaint);
    }

    // 4. Blue confetti squiggles / arcs
    final squigglePaint = Paint()
      ..color = _confettiBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    // Top-right squiggle
    final topRight = Path()
      ..moveTo(cx + size.width * 0.14, cy - size.height * 0.22)
      ..quadraticBezierTo(
        cx + size.width * 0.22,
        cy - size.height * 0.24,
        cx + size.width * 0.21,
        cy - size.height * 0.31,
      )
      ..quadraticBezierTo(
        cx + size.width * 0.20,
        cy - size.height * 0.36,
        cx + size.width * 0.28,
        cy - size.height * 0.36,
      );
    canvas.drawPath(topRight, squigglePaint);

    // Bottom-left loop squiggle
    final bottomLeft = Path()
      ..moveTo(cx - size.width * 0.36, cy + size.height * 0.14)
      ..quadraticBezierTo(
        cx - size.width * 0.28,
        cy + size.height * 0.22,
        cx - size.width * 0.22,
        cy + size.height * 0.12,
      )
      ..quadraticBezierTo(
        cx - size.width * 0.18,
        cy + size.height * 0.06,
        cx - size.width * 0.25,
        cy + size.height * 0.09,
      )
      ..quadraticBezierTo(
        cx - size.width * 0.29,
        cy + size.height * 0.13,
        cx - size.width * 0.17,
        cy + size.height * 0.12,
      );
    canvas.drawPath(bottomLeft, squigglePaint);

    // Bottom-right arc
    final bottomRight = Path()
      ..moveTo(cx + size.width * 0.20, cy + size.height * 0.22)
      ..quadraticBezierTo(
        cx + size.width * 0.27,
        cy + size.height * 0.25,
        cx + size.width * 0.26,
        cy + size.height * 0.32,
      );
    canvas.drawPath(bottomRight, squigglePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
