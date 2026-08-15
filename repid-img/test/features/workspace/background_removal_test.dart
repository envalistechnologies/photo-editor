import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repidimg/features/compress/models/compression_settings.dart';
import 'package:repidimg/features/workspace/models/background_removal_result.dart';

void main() {
  group('BackgroundRemovalResult Model Test', () {
    test('Constructs BackgroundRemovalResult with correct values', () {
      const result = BackgroundRemovalResult(
        outputPath: '/tmp/test_no_bg.png',
        width: 1080,
        height: 1920,
        sizeBytes: 450000,
        format: CompressionFormat.png,
        bgOption: BackgroundColorOption.transparent,
        processingTimeMs: 320,
      );

      expect(result.outputPath, equals('/tmp/test_no_bg.png'));
      expect(result.width, equals(1080));
      expect(result.height, equals(1920));
      expect(result.sizeBytes, equals(450000));
      expect(result.format, equals(CompressionFormat.png));
      expect(result.bgOption, equals(BackgroundColorOption.transparent));
      expect(result.processingTimeMs, equals(320));
    });

    test('Constructs BackgroundRemovalResult with custom color', () {
      const customCol = Color(0xFF10B981);
      const result = BackgroundRemovalResult(
        outputPath: '/tmp/test_custom_bg.jpg',
        width: 800,
        height: 600,
        sizeBytes: 120000,
        format: CompressionFormat.jpg,
        bgOption: BackgroundColorOption.custom,
        customColor: customCol,
        processingTimeMs: 180,
      );

      expect(result.bgOption, equals(BackgroundColorOption.custom));
      expect(result.customColor, equals(customCol));
      expect(result.format, equals(CompressionFormat.jpg));
    });
  });
}
