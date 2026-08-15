import 'package:flutter/material.dart';
import '../../compress/models/compression_settings.dart';

enum BackgroundColorOption {
  transparent('Transparent'),
  white('White'),
  black('Black'),
  custom('Custom');

  final String title;
  const BackgroundColorOption(this.title);
}

class BackgroundRemovalResult {
  final String outputPath;
  final int width;
  final int height;
  final int sizeBytes;
  final CompressionFormat format;
  final BackgroundColorOption bgOption;
  final Color? customColor;
  final int processingTimeMs;

  const BackgroundRemovalResult({
    required this.outputPath,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.format,
    required this.bgOption,
    this.customColor,
    required this.processingTimeMs,
  });
}
