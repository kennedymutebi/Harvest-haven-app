import 'dart:ui';
import 'package:flutter/material.dart';

/// Inner shadow, same meaning as in Figma (x, y, blur, color).
class InnerShadowSpec {
  const InnerShadowSpec(this.color, this.offset, this.blur);
  final Color color;
  final Offset offset;
  final double blur;
}

typedef BlobPathBuilder = Path Function(Size size);

/// ESTIMATED outline. For the exact shape, send the SVG path from Figma
/// and it replaces this function.
Path defaultBlobPath(Size s) {
  final w = s.width;
  final h = s.height;
  return Path()
    ..moveTo(w * 0.18, h * 0.30)
    ..cubicTo(w * 0.20, h * 0.12, w * 0.32, h * 0.00, w * 0.45, h * 0.02)
    ..cubicTo(w * 0.62, h * 0.04, w * 0.85, h * 0.00, w * 0.95, h * 0.10)
    ..cubicTo(w * 1.05, h * 0.25, w * 1.00, h * 0.45, w * 0.90, h * 0.55)
    ..cubicTo(w * 0.82, h * 0.72, w * 0.70, h * 0.88, w * 0.55, h * 0.88)
    ..cubicTo(w * 0.38, h * 0.88, w * 0.10, h * 0.55, w * 0.18, h * 0.30)
    ..close();
}

/// Frosted organic shape: fill + two inner shadows + background blur.
class OrganicBlob extends StatelessWidget {
  const OrganicBlob({
    super.key,
    required this.width,
    required this.height,
    this.scale = 1,
    this.pathBuilder = defaultBlobPath,
    this.fillColor = const Color(0xFF6EB6F6),
    this.fillOpacity = 0.1,
    this.backgroundBlur = 31.53,
    this.innerShadows = const [
      InnerShadowSpec(Color(0x1AFFFFFF), Offset(-15.77, 15.77), 15.77),
      InnerShadowSpec(Color(0x1A548ABB), Offset(15.77, -15.77), 15.77),
    ],
  });

  final double width;
  final double height;
  final double scale; // screen width / 430, scales blur and shadows
  final BlobPathBuilder pathBuilder;
  final Color fillColor;
  final double fillOpacity;
  final double backgroundBlur;
  final List<InnerShadowSpec> innerShadows;

  @override
  Widget build(BuildContext context) {
    final size = Size(width, height);
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          if (backgroundBlur > 0)
            ClipPath(
              clipper: _PathClipper(pathBuilder),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: backgroundBlur * scale / 2,
                  sigmaY: backgroundBlur * scale / 2,
                  tileMode: TileMode.decal,
                ),
                child: Container(color: Colors.transparent),
              ),
            ),
          CustomPaint(
            size: size,
            painter: _BlobPainter(
              pathBuilder: pathBuilder,
              fill: fillColor.withValues(alpha: fillOpacity),
              shadows: innerShadows,
              scale: scale,
            ),
          ),
        ],
      ),
    );
  }
}

class _PathClipper extends CustomClipper<Path> {
  _PathClipper(this.builder);
  final BlobPathBuilder builder;

  @override
  Path getClip(Size size) => builder(size);

  @override
  bool shouldReclip(covariant _PathClipper old) => false;
}

class _BlobPainter extends CustomPainter {
  _BlobPainter({
    required this.pathBuilder,
    required this.fill,
    required this.shadows,
    required this.scale,
  });

  final BlobPathBuilder pathBuilder;
  final Color fill;
  final List<InnerShadowSpec> shadows;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final path = pathBuilder(size);
    canvas.drawPath(path, Paint()..color = fill);

    canvas.save();
    canvas.clipPath(path);
    for (final s in shadows) {
      final outer = Path()
        ..addRect(Rect.fromLTWH(
            -size.width, -size.height, size.width * 3, size.height * 3));
      final hole = Path.combine(
          PathOperation.difference, outer, path.shift(s.offset * scale));
      canvas.drawPath(
        hole,
        Paint()
          ..color = s.color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.blur * scale / 2),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BlobPainter old) =>
      old.fill != fill || old.scale != scale;
}