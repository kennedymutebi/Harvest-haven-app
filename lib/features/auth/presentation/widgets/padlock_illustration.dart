import 'package:flutter/material.dart';

/// Vector CustomPaint equivalent of the metallic green padlock shown on the
/// Sign In Figma screen (used when `assets/images/sign_in_lock.png` is absent).
class PadlockIllustration extends StatelessWidget {
  const PadlockIllustration({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PadlockPainter()),
    );
  }
}

class _PadlockPainter extends CustomPainter {
  static const _shackleColors = [
    Color(0xFF52B788),
    Color(0xFFD8EFE3),
    Color(0xFF2D6A4F),
  ];

  static const _bodyColors = [
    Color(0xFF52B788),
    Color(0xFFD8EFE3),
    Color(0xFF40916C),
    Color(0xFF1F5D44),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Metallic green shackle arch
    final shackleStroke = w * 0.135;
    final shackleRect = Rect.fromLTWH(
      w * 0.28,
      h * 0.11,
      w * 0.44,
      h * 0.42,
    );
    final shacklePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = shackleStroke
      ..strokeCap = StrokeCap.butt
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _shackleColors,
        stops: [0.0, 0.35, 1.0],
      ).createShader(shackleRect);

    final shacklePath = Path()
      ..moveTo(shackleRect.left, shackleRect.bottom)
      ..lineTo(shackleRect.left, shackleRect.top + shackleRect.width / 2)
      ..arcTo(
        Rect.fromLTWH(
          shackleRect.left,
          shackleRect.top,
          shackleRect.width,
          shackleRect.width,
        ),
        3.141592653589793,
        3.141592653589793,
        false,
      )
      ..lineTo(shackleRect.right, shackleRect.bottom);
    canvas.drawPath(shacklePath, shacklePaint);

    // 2. Rounded rectangular lock body
    final bodyRect = Rect.fromLTWH(
      w * 0.16,
      h * 0.42,
      w * 0.68,
      h * 0.50,
    );
    final bodyRRect = RRect.fromRectAndRadius(
      bodyRect,
      Radius.circular(w * 0.11),
    );
    final bodyPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: _bodyColors,
        stops: [0.0, 0.24, 0.55, 1.0],
      ).createShader(bodyRect);
    canvas.drawRRect(bodyRRect, bodyPaint);

    // 3. White outline keyhole (circle + tapered slot)
    final cx = w * 0.50;
    final ky = bodyRect.top + bodyRect.height * 0.40;
    final kr = w * 0.085;
    final keyholeStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.025).clamp(1.6, 3.0)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final slotTopY = ky + kr * 0.72;
    final slotBottomY = bodyRect.top + bodyRect.height * 0.78;
    final slotHalfW = kr * 0.45;

    final keyholePath = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, ky), radius: kr));
    final slotPath = Path()
      ..moveTo(cx - slotHalfW, slotTopY)
      ..lineTo(cx - slotHalfW, slotBottomY - slotHalfW)
      ..arcToPoint(
        Offset(cx + slotHalfW, slotBottomY - slotHalfW),
        radius: Radius.circular(slotHalfW),
        clockwise: false,
      )
      ..lineTo(cx + slotHalfW, slotTopY);

    canvas.drawPath(keyholePath, keyholeStroke);
    canvas.drawPath(slotPath, keyholeStroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
