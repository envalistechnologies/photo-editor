import 'dart:math';
import 'package:flutter/material.dart';

class CropCoordinateHelper {
  /// Calculates the fitted image display rectangle within a container using BoxFit.contain.
  static Rect getFittedImageRect({
    required Size containerSize,
    required Size imageSize,
  }) {
    if (containerSize.width <= 0 ||
        containerSize.height <= 0 ||
        imageSize.width <= 0 ||
        imageSize.height <= 0) {
      return Rect.zero;
    }

    final double scaleX = containerSize.width / imageSize.width;
    final double scaleY = containerSize.height / imageSize.height;
    final double scale = min(scaleX, scaleY);

    final double fittedWidth = imageSize.width * scale;
    final double fittedHeight = imageSize.height * scale;

    final double dx = (containerSize.width - fittedWidth) / 2;
    final double dy = (containerSize.height - fittedHeight) / 2;

    return Rect.fromLTWH(dx, dy, fittedWidth, fittedHeight);
  }

  /// Converts a normalized rect (0.0 to 1.0) relative to the image into container screen coordinates.
  static Rect normalizedToScreen({
    required Rect normalizedRect,
    required Size containerSize,
    required Size imageSize,
  }) {
    final fitted = getFittedImageRect(
      containerSize: containerSize,
      imageSize: imageSize,
    );

    if (fitted.width <= 0 || fitted.height <= 0) {
      return Rect.zero;
    }

    final double left = fitted.left + (normalizedRect.left * fitted.width);
    final double top = fitted.top + (normalizedRect.top * fitted.height);
    final double width = normalizedRect.width * fitted.width;
    final double height = normalizedRect.height * fitted.height;

    return Rect.fromLTWH(left, top, width, height);
  }

  /// Converts a container screen rect into a normalized rect (0.0 to 1.0) relative to the image.
  static Rect screenToNormalized({
    required Rect screenRect,
    required Size containerSize,
    required Size imageSize,
  }) {
    final fitted = getFittedImageRect(
      containerSize: containerSize,
      imageSize: imageSize,
    );

    if (fitted.width <= 0 || fitted.height <= 0) {
      return const Rect.fromLTWH(0.0, 0.0, 1.0, 1.0);
    }

    final double normLeft = ((screenRect.left - fitted.left) / fitted.width)
        .clamp(0.0, 1.0);
    final double normTop = ((screenRect.top - fitted.top) / fitted.height)
        .clamp(0.0, 1.0);
    final double maxNormW = 1.0 - normLeft;
    final double maxNormH = 1.0 - normTop;

    final double normWidth = (screenRect.width / fitted.width).clamp(
      0.01,
      maxNormW,
    );
    final double normHeight = (screenRect.height / fitted.height).clamp(
      0.01,
      maxNormH,
    );

    return Rect.fromLTWH(normLeft, normTop, normWidth, normHeight);
  }

  /// Converts a normalized rect (0.0 to 1.0) to actual pixel bounds on the original image.
  static Rect normalizedToPixel({
    required Rect normalizedRect,
    required int imageWidth,
    required int imageHeight,
  }) {
    final int pxLeft = (normalizedRect.left * imageWidth).round().clamp(
      0,
      imageWidth - 1,
    );
    final int pxTop = (normalizedRect.top * imageHeight).round().clamp(
      0,
      imageHeight - 1,
    );
    final int pxWidth = (normalizedRect.width * imageWidth).round().clamp(
      1,
      imageWidth - pxLeft,
    );
    final int pxHeight = (normalizedRect.height * imageHeight).round().clamp(
      1,
      imageHeight - pxTop,
    );

    return Rect.fromLTWH(
      pxLeft.toDouble(),
      pxTop.toDouble(),
      pxWidth.toDouble(),
      pxHeight.toDouble(),
    );
  }

  /// Adjusts a normalized crop rect to enforce a specific target aspect ratio (width / height).
  static Rect applyAspectRatio({
    required Rect normalizedRect,
    required double targetRatio, // aspect ratio = width / height
    required int imageWidth,
    required int imageHeight,
  }) {
    if (targetRatio <= 0 || imageWidth <= 0 || imageHeight <= 0) {
      return normalizedRect;
    }

    // Convert to pixel dimensions first for precise ratio calculation
    double pixelW = normalizedRect.width * imageWidth;
    double pixelH = normalizedRect.height * imageHeight;

    // Adjust pixelW or pixelH to match ratio
    final double currentRatio = pixelW / pixelH;

    if (currentRatio > targetRatio) {
      // Too wide, reduce width
      pixelW = pixelH * targetRatio;
    } else {
      // Too tall, reduce height
      pixelH = pixelW / targetRatio;
    }

    // Ensure it fits within image bounds
    if (pixelW > imageWidth) {
      pixelW = imageWidth.toDouble();
      pixelH = pixelW / targetRatio;
    }
    if (pixelH > imageHeight) {
      pixelH = imageHeight.toDouble();
      pixelW = pixelH * targetRatio;
    }

    // Re-center or keep top-left inside bounds
    double normW = (pixelW / imageWidth).clamp(0.01, 1.0);
    double normH = (pixelH / imageHeight).clamp(0.01, 1.0);

    double normL = normalizedRect.left.clamp(0.0, 1.0 - normW);
    double normT = normalizedRect.top.clamp(0.0, 1.0 - normH);

    return Rect.fromLTWH(normL, normT, normW, normH);
  }
}
