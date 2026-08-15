import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repidimg/features/compress/models/compression_settings.dart';
import 'package:repidimg/features/workspace/models/crop_state.dart';
import 'package:repidimg/features/workspace/models/transform_result.dart';

void main() {
  group('CropState Model Tests', () {
    test('Constructs CropState with default values', () {
      const state = CropState();
      expect(
        state.normalizedRect,
        equals(const Rect.fromLTWH(0.0, 0.0, 1.0, 1.0)),
      );
      expect(state.aspectRatio, equals(CropAspectRatio.free));
      expect(state.isActive, isFalse);
      expect(state.isProcessing, isFalse);
    });

    test('copyWith updates CropState correctly', () {
      const state = CropState();
      final updated = state.copyWith(
        aspectRatio: CropAspectRatio.sq1_1,
        isActive: true,
        normalizedRect: const Rect.fromLTWH(0.1, 0.1, 0.8, 0.8),
      );

      expect(updated.aspectRatio, equals(CropAspectRatio.sq1_1));
      expect(updated.isActive, isTrue);
      expect(updated.normalizedRect.left, closeTo(0.1, 0.001));
    });
  });

  group('TransformResult Model Tests', () {
    test('Constructs TransformResult with correct properties', () {
      const result = TransformResult(
        outputPath: '/tmp/photo_cropped_123.jpg',
        width: 1080,
        height: 1080,
        sizeBytes: 250000,
        format: CompressionFormat.jpg,
        processingTimeMs: 85,
        operationName: 'Crop',
      );

      expect(result.outputPath, equals('/tmp/photo_cropped_123.jpg'));
      expect(result.width, equals(1080));
      expect(result.height, equals(1080));
      expect(result.sizeBytes, equals(250000));
      expect(result.format, equals(CompressionFormat.jpg));
      expect(result.operationName, equals('Crop'));
    });
  });
}
