import 'package:flutter/material.dart';

class CheckerboardPainter extends CustomPainter {
  final double tileSize;
  final Color colorLight;
  final Color colorDark;

  CheckerboardPainter({
    this.tileSize = 12.0,
    this.colorLight = const Color(0xFFEEEEEE),
    this.colorDark = const Color(0xFFDDDDDD),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintLight = Paint()..color = colorLight;
    final paintDark = Paint()..color = colorDark;

    final cols = (size.width / tileSize).ceil();
    final rows = (size.height / tileSize).ceil();

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final isEven = (r + c) % 2 == 0;
        final rect = Rect.fromLTWH(
          c * tileSize,
          r * tileSize,
          tileSize,
          tileSize,
        );
        canvas.drawRect(rect, isEven ? paintLight : paintDark);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
