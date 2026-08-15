import 'dart:math';

import 'compression_service.dart';
import '../models/selected_image.dart';
import '../models/compression_settings.dart';

class MockCompressionService implements CompressionService {
  @override
  Future<CompressionResult> compressImage({
    required SelectedImage image,
    required CompressionSettings settings,
    void Function(double progress)? onProgress,
  }) async {
    // Mock processing time
    for (int i = 0; i <= 100; i += 10) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (onProgress != null) {
        onProgress(i / 100.0);
      }
    }

    // Mock savings calculation based on preset
    double savingsFactor;
    switch (settings.preset) {
      case CompressionPreset.highQuality:
        savingsFactor = 0.3;
        break;
      case CompressionPreset.balanced:
        savingsFactor = 0.6;
        break;
      case CompressionPreset.smallSize:
        savingsFactor = 0.85;
        break;
      case CompressionPreset.custom:
        savingsFactor = 1.0 - (settings.customQuality / 100.0 * 0.8);
        break;
    }

    // Mock target size if provided (and we pretend we hit it)
    int compressedSize = (image.sizeBytes * (1.0 - savingsFactor)).toInt();
    if (settings.targetSizeKb != null) {
      compressedSize = min(compressedSize, settings.targetSizeKb! * 1024);
    }

    // Fallback to prevent 0 byte size
    if (compressedSize < 1024) compressedSize = 1024;

    return CompressionResult(
      original: image,
      compressedPath: image.path.replaceFirst('.', '_compressed.'),
      compressedSizeBytes: compressedSize,
    );
  }

  @override
  Future<List<CompressionResult>> compressMultipleImages({
    required List<SelectedImage> images,
    required CompressionSettings settings,
    void Function(int index, double progress)? onProgress,
  }) async {
    List<CompressionResult> results = [];
    for (int i = 0; i < images.length; i++) {
      final result = await compressImage(
        image: images[i],
        settings: settings,
        onProgress: onProgress != null ? (p) => onProgress(i, p) : null,
      );
      results.add(result);
    }
    return results;
  }
}
