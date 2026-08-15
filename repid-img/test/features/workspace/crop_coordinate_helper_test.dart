import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repidimg/features/workspace/utils/crop_coordinate_helper.dart';

void main() {
  group('CropCoordinateHelper Tests', () {
    test('Calculates fitted image rect correctly for landscape container', () {
      const containerSize = Size(400, 800);
      const imageSize = Size(1000, 1000); // Square image in tall container

      final fitted = CropCoordinateHelper.getFittedImageRect(
        containerSize: containerSize,
        imageSize: imageSize,
      );

      // Scale should be 400 / 1000 = 0.4
      // Fitted size: 400 x 400
      // Vertical offset: (800 - 400) / 2 = 200
      expect(fitted.left, closeTo(0.0, 0.001));
      expect(fitted.top, closeTo(200.0, 0.001));
      expect(fitted.width, closeTo(400.0, 0.001));
      expect(fitted.height, closeTo(400.0, 0.001));
    });

    test('Converts normalized rect to screen coordinates', () {
      const containerSize = Size(400, 800);
      const imageSize = Size(1000, 1000);
      const normalized = Rect.fromLTWH(0.25, 0.25, 0.5, 0.5);

      final screen = CropCoordinateHelper.normalizedToScreen(
        normalizedRect: normalized,
        containerSize: containerSize,
        imageSize: imageSize,
      );

      // Fitted: (0, 200, 400, 400)
      // Screen Left: 0 + 0.25 * 400 = 100
      // Screen Top: 200 + 0.25 * 400 = 300
      // Screen Width: 0.5 * 400 = 200
      // Screen Height: 0.5 * 400 = 200
      expect(screen.left, closeTo(100.0, 0.001));
      expect(screen.top, closeTo(300.0, 0.001));
      expect(screen.width, closeTo(200.0, 0.001));
      expect(screen.height, closeTo(200.0, 0.001));
    });

    test('Converts screen coordinates back to normalized rect', () {
      const containerSize = Size(400, 800);
      const imageSize = Size(1000, 1000);
      const screen = Rect.fromLTWH(100.0, 300.0, 200.0, 200.0);

      final normalized = CropCoordinateHelper.screenToNormalized(
        screenRect: screen,
        containerSize: containerSize,
        imageSize: imageSize,
      );

      expect(normalized.left, closeTo(0.25, 0.001));
      expect(normalized.top, closeTo(0.25, 0.001));
      expect(normalized.width, closeTo(0.5, 0.001));
      expect(normalized.height, closeTo(0.5, 0.001));
    });

    test('Converts normalized rect to original pixel coordinates', () {
      const normalized = Rect.fromLTWH(0.1, 0.2, 0.5, 0.4);
      const imageWidth = 2000;
      const imageHeight = 1000;

      final pixel = CropCoordinateHelper.normalizedToPixel(
        normalizedRect: normalized,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
      );

      expect(pixel.left, equals(200));
      expect(pixel.top, equals(200));
      expect(pixel.width, equals(1000));
      expect(pixel.height, equals(400));
    });

    test('Applies 1:1 aspect ratio constraint correctly', () {
      const initialNorm = Rect.fromLTWH(
        0.0,
        0.0,
        0.8,
        0.4,
      ); // 2:1 ratio initially
      const imageWidth = 1000;
      const imageHeight = 1000;

      final adjusted = CropCoordinateHelper.applyAspectRatio(
        normalizedRect: initialNorm,
        targetRatio: 1.0, // Square
        imageWidth: imageWidth,
        imageHeight: imageHeight,
      );

      // Pixel W initial = 800, H initial = 400.
      // Ratio target = 1.0 -> W adjusted = 400, H = 400.
      expect(adjusted.width, closeTo(0.4, 0.01));
      expect(adjusted.height, closeTo(0.4, 0.01));
    });
  });
}
