import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../models/crop_state.dart';
import '../../utils/crop_coordinate_helper.dart';

enum _HandleType {
  none,
  move,
  topLeft,
  topRight,
  bottomLeft,
  bottomRight,
  top,
  bottom,
  left,
  right,
}

class CropOverlayWidget extends StatefulWidget {
  final double imageWidth;
  final double imageHeight;
  final Rect normalizedRect;
  final CropAspectRatio aspectRatio;
  final ValueChanged<Rect> onRectChanged;

  const CropOverlayWidget({
    super.key,
    required this.imageWidth,
    required this.imageHeight,
    required this.normalizedRect,
    required this.aspectRatio,
    required this.onRectChanged,
  });

  @override
  State<CropOverlayWidget> createState() => _CropOverlayWidgetState();
}

class _CropOverlayWidgetState extends State<CropOverlayWidget> {
  _HandleType _activeHandle = _HandleType.none;
  Offset? _panStartOffset;
  Rect? _initialScreenRect;

  static const double _handleHitSize = 36.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final containerSize = Size(constraints.maxWidth, constraints.maxHeight);
        final imageSize = Size(widget.imageWidth, widget.imageHeight);

        final fittedRect = CropCoordinateHelper.getFittedImageRect(
          containerSize: containerSize,
          imageSize: imageSize,
        );

        if (fittedRect.width <= 0 || fittedRect.height <= 0) {
          return const SizedBox.shrink();
        }

        final screenCropRect = CropCoordinateHelper.normalizedToScreen(
          normalizedRect: widget.normalizedRect,
          containerSize: containerSize,
          imageSize: imageSize,
        );

        return GestureDetector(
          onPanStart: (details) =>
              _onPanStart(details, screenCropRect, fittedRect),
          onPanUpdate: (details) =>
              _onPanUpdate(details, fittedRect, containerSize, imageSize),
          onPanEnd: (_) => _onPanEnd(),
          child: CustomPaint(
            size: containerSize,
            painter: _CropPainter(
              fittedRect: fittedRect,
              cropRect: screenCropRect,
            ),
          ),
        );
      },
    );
  }

  void _onPanStart(
    DragStartDetails details,
    Rect currentScreenRect,
    Rect fittedImageRect,
  ) {
    final pos = details.localPosition;
    _panStartOffset = pos;
    _initialScreenRect = currentScreenRect;

    const hit = _handleHitSize / 2;

    // Check Corner Handles first
    if (Rect.fromCircle(
      center: currentScreenRect.topLeft,
      radius: hit,
    ).contains(pos)) {
      _activeHandle = _HandleType.topLeft;
    } else if (Rect.fromCircle(
      center: currentScreenRect.topRight,
      radius: hit,
    ).contains(pos)) {
      _activeHandle = _HandleType.topRight;
    } else if (Rect.fromCircle(
      center: currentScreenRect.bottomLeft,
      radius: hit,
    ).contains(pos)) {
      _activeHandle = _HandleType.bottomLeft;
    } else if (Rect.fromCircle(
      center: currentScreenRect.bottomRight,
      radius: hit,
    ).contains(pos)) {
      _activeHandle = _HandleType.bottomRight;
    }
    // Check Edge Handles
    else if (Rect.fromCircle(
      center: currentScreenRect.topCenter,
      radius: hit,
    ).contains(pos)) {
      _activeHandle = _HandleType.top;
    } else if (Rect.fromCircle(
      center: currentScreenRect.bottomCenter,
      radius: hit,
    ).contains(pos)) {
      _activeHandle = _HandleType.bottom;
    } else if (Rect.fromCircle(
      center: currentScreenRect.centerLeft,
      radius: hit,
    ).contains(pos)) {
      _activeHandle = _HandleType.left;
    } else if (Rect.fromCircle(center: currentScreenRect.centerRight, radius: hit).contains(pos)) {
      _activeHandle = _HandleType.right;
    }
    // Check Inside Crop Box Move
    else if (currentScreenRect.contains(pos)) {
      _activeHandle = _HandleType.move;
    } else {
      _activeHandle = _HandleType.none;
    }
  }

  void _onPanUpdate(
    DragUpdateDetails details,
    Rect fittedImageRect,
    Size containerSize,
    Size imageSize,
  ) {
    if (_activeHandle == _HandleType.none ||
        _panStartOffset == null ||
        _initialScreenRect == null) {
      return;
    }

    final delta = details.localPosition - _panStartOffset!;
    final init = _initialScreenRect!;

    double left = init.left;
    double top = init.top;
    double right = init.right;
    double bottom = init.bottom;

    const minSize = 40.0; // Minimum screen dimensions for crop box

    switch (_activeHandle) {
      case _HandleType.move:
        double dx = delta.dx;
        double dy = delta.dy;

        // Clamp movement inside fitted image rect
        if (left + dx < fittedImageRect.left) dx = fittedImageRect.left - left;
        if (right + dx > fittedImageRect.right)
          dx = fittedImageRect.right - right;
        if (top + dy < fittedImageRect.top) dy = fittedImageRect.top - top;
        if (bottom + dy > fittedImageRect.bottom)
          dy = fittedImageRect.bottom - bottom;

        left += dx;
        right += dx;
        top += dy;
        bottom += dy;
        break;

      case _HandleType.topLeft:
        left = (init.left + delta.dx).clamp(
          fittedImageRect.left,
          init.right - minSize,
        );
        top = (init.top + delta.dy).clamp(
          fittedImageRect.top,
          init.bottom - minSize,
        );
        break;

      case _HandleType.topRight:
        right = (init.right + delta.dx).clamp(
          init.left + minSize,
          fittedImageRect.right,
        );
        top = (init.top + delta.dy).clamp(
          fittedImageRect.top,
          init.bottom - minSize,
        );
        break;

      case _HandleType.bottomLeft:
        left = (init.left + delta.dx).clamp(
          fittedImageRect.left,
          init.right - minSize,
        );
        bottom = (init.bottom + delta.dy).clamp(
          init.top + minSize,
          fittedImageRect.bottom,
        );
        break;

      case _HandleType.bottomRight:
        right = (init.right + delta.dx).clamp(
          init.left + minSize,
          fittedImageRect.right,
        );
        bottom = (init.bottom + delta.dy).clamp(
          init.top + minSize,
          fittedImageRect.bottom,
        );
        break;

      case _HandleType.top:
        top = (init.top + delta.dy).clamp(
          fittedImageRect.top,
          init.bottom - minSize,
        );
        break;

      case _HandleType.bottom:
        bottom = (init.bottom + delta.dy).clamp(
          init.top + minSize,
          fittedImageRect.bottom,
        );
        break;

      case _HandleType.left:
        left = (init.left + delta.dx).clamp(
          fittedImageRect.left,
          init.right - minSize,
        );
        break;

      case _HandleType.right:
        right = (init.right + delta.dx).clamp(
          init.left + minSize,
          fittedImageRect.right,
        );
        break;

      case _HandleType.none:
        break;
    }

    Rect updatedScreenRect = Rect.fromLTRB(left, top, right, bottom);

    // Enforce fixed aspect ratio if configured
    if (widget.aspectRatio.ratio != null && _activeHandle != _HandleType.move) {
      final double targetRatio = widget.aspectRatio.ratio!;
      final double currentW = updatedScreenRect.width;
      final double currentH = updatedScreenRect.height;

      if (currentW / currentH > targetRatio) {
        // Adjust width
        final newW = currentH * targetRatio;
        if (_activeHandle == _HandleType.topLeft ||
            _activeHandle == _HandleType.bottomLeft ||
            _activeHandle == _HandleType.left) {
          left = right - newW;
        } else {
          right = left + newW;
        }
      } else {
        // Adjust height
        final newH = currentW / targetRatio;
        if (_activeHandle == _HandleType.topLeft ||
            _activeHandle == _HandleType.topRight ||
            _activeHandle == _HandleType.top) {
          top = bottom - newH;
        } else {
          bottom = top + newH;
        }
      }
      updatedScreenRect = Rect.fromLTRB(left, top, right, bottom);
    }

    // Convert updated screen rect back to normalized rect
    final normalized = CropCoordinateHelper.screenToNormalized(
      screenRect: updatedScreenRect,
      containerSize: containerSize,
      imageSize: imageSize,
    );

    widget.onRectChanged(normalized);
  }

  void _onPanEnd() {
    _activeHandle = _HandleType.none;
    _panStartOffset = null;
    _initialScreenRect = null;
  }
}

class _CropPainter extends CustomPainter {
  final Rect fittedRect;
  final Rect cropRect;

  _CropPainter({required this.fittedRect, required this.cropRect});

  @override
  void paint(Canvas canvas, Size size) {
    if (fittedRect.isEmpty || cropRect.isEmpty) return;

    // 1. Draw subtle dim overlay outside crop area (inside fitted image)
    final dimPaint = Paint()..color = Colors.black.withValues(alpha: 0.5);

    // Top dim
    canvas.drawRect(
      Rect.fromLTRB(
        fittedRect.left,
        fittedRect.top,
        fittedRect.right,
        cropRect.top,
      ),
      dimPaint,
    );
    // Bottom dim
    canvas.drawRect(
      Rect.fromLTRB(
        fittedRect.left,
        cropRect.bottom,
        fittedRect.right,
        fittedRect.bottom,
      ),
      dimPaint,
    );
    // Left dim
    canvas.drawRect(
      Rect.fromLTRB(
        fittedRect.left,
        cropRect.top,
        cropRect.left,
        cropRect.bottom,
      ),
      dimPaint,
    );
    // Right dim
    canvas.drawRect(
      Rect.fromLTRB(
        cropRect.right,
        cropRect.top,
        fittedRect.right,
        cropRect.bottom,
      ),
      dimPaint,
    );

    // 2. Draw crop border
    final borderPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRect(cropRect, borderPaint);

    // 3. Draw Rule-of-Thirds Grid Lines
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final double w3 = cropRect.width / 3;
    final double h3 = cropRect.height / 3;

    // Vertical third lines
    canvas.drawLine(
      Offset(cropRect.left + w3, cropRect.top),
      Offset(cropRect.left + w3, cropRect.bottom),
      gridPaint,
    );
    canvas.drawLine(
      Offset(cropRect.left + w3 * 2, cropRect.top),
      Offset(cropRect.left + w3 * 2, cropRect.bottom),
      gridPaint,
    );

    // Horizontal third lines
    canvas.drawLine(
      Offset(cropRect.left, cropRect.top + h3),
      Offset(cropRect.right, cropRect.top + h3),
      gridPaint,
    );
    canvas.drawLine(
      Offset(cropRect.left, cropRect.top + h3 * 2),
      Offset(cropRect.right, cropRect.top + h3 * 2),
      gridPaint,
    );

    // 4. Draw Corner & Edge Handles (sleek, compact visual handles)
    final handlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final handleBorderPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    const handleRadius = 5.0;

    final handles = [
      cropRect.topLeft,
      cropRect.topRight,
      cropRect.bottomLeft,
      cropRect.bottomRight,
      cropRect.topCenter,
      cropRect.bottomCenter,
      cropRect.centerLeft,
      cropRect.centerRight,
    ];

    for (final point in handles) {
      canvas.drawCircle(point, handleRadius, handlePaint);
      canvas.drawCircle(point, handleRadius, handleBorderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CropPainter oldDelegate) {
    return oldDelegate.fittedRect != fittedRect ||
        oldDelegate.cropRect != cropRect;
  }
}
