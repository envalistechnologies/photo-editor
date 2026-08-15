import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repidimg/features/compress/models/compression_settings.dart';
import 'package:repidimg/features/workspace/models/blur_result.dart';
import 'package:repidimg/features/workspace/models/privacy_region.dart';

void main() {
  group('PrivacyRegion Model Tests', () {
    test('Constructs PrivacyRegion with correct values', () {
      const region = PrivacyRegion(
        id: 'region-1',
        normalizedRect: Rect.fromLTWH(0.1, 0.2, 0.3, 0.4),
        strength: 80,
      );

      expect(region.id, equals('region-1'));
      expect(region.normalizedRect.left, closeTo(0.1, 0.001));
      expect(region.normalizedRect.top, closeTo(0.2, 0.001));
      expect(region.normalizedRect.width, closeTo(0.3, 0.001));
      expect(region.normalizedRect.height, closeTo(0.4, 0.001));
      expect(region.strength, equals(80));
    });

    test('copyWith creates new modified PrivacyRegion', () {
      const region = PrivacyRegion(
        id: 'region-1',
        normalizedRect: Rect.fromLTWH(0.1, 0.2, 0.3, 0.4),
        strength: 50,
      );

      final updated = region.copyWith(strength: 90);
      expect(updated.id, equals('region-1'));
      expect(updated.strength, equals(90));
      expect(updated.normalizedRect, equals(region.normalizedRect));
    });
  });

  group('BlurResult Model Tests', () {
    test('Constructs BlurResult for Whole Image Blur', () {
      const result = BlurResult(
        outputPath: '/tmp/test_blurred.jpg',
        width: 1920,
        height: 1080,
        sizeBytes: 350000,
        format: CompressionFormat.jpg,
        processingTimeMs: 140,
        isPrivacyBlur: false,
      );

      expect(result.outputPath, equals('/tmp/test_blurred.jpg'));
      expect(result.width, equals(1920));
      expect(result.height, equals(1080));
      expect(result.sizeBytes, equals(350000));
      expect(result.format, equals(CompressionFormat.jpg));
      expect(result.isPrivacyBlur, isFalse);
      expect(result.regionCount, equals(0));
    });

    test('Constructs BlurResult for Privacy Blur with multiple regions', () {
      const result = BlurResult(
        outputPath: '/tmp/test_privacy.png',
        width: 800,
        height: 600,
        sizeBytes: 150000,
        format: CompressionFormat.png,
        processingTimeMs: 210,
        isPrivacyBlur: true,
        regionCount: 3,
      );

      expect(result.isPrivacyBlur, isTrue);
      expect(result.regionCount, equals(3));
      expect(result.format, equals(CompressionFormat.png));
    });
  });
}
