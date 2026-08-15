import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'compression_service.dart';
import '../models/selected_image.dart';
import '../models/compression_settings.dart';

class LocalCompressionService implements CompressionService {
  final _uuid = const Uuid();

  @override
  Future<CompressionResult> compressImage({
    required SelectedImage image,
    required CompressionSettings settings,
    void Function(double progress)? onProgress,
  }) async {
    final dir = await getTemporaryDirectory();
    final ext = _getExtension(settings.format);
    CompressFormat format = _getFormat(settings.format);

    // 1. Target Size Mode
    if (settings.mode == CompressionMode.targetSize &&
        settings.targetSizeKb != null) {
      final int targetBytes = settings.targetSizeKb! * 1024;

      // Already under target?
      if (image.sizeBytes <= targetBytes) {
        if (onProgress != null) onProgress(1.0);
        return CompressionResult(
          original: image,
          compressedPath: image.path, // Untouched
          compressedSizeBytes: image.sizeBytes,
          status: CompressionResultStatus.alreadyUnderTarget,
          attempts: 0,
          finalQuality: 100,
        );
      }

      // PNG limitation
      if (settings.format == CompressionFormat.png) {
        // Just do one compression pass
        final targetPath = '${dir.path}/${_uuid.v4()}_compressed.$ext';
        XFile? result = await FlutterImageCompress.compressAndGetFile(
          image.path,
          targetPath,
          quality: 100,
          format: format,
        );
        if (result == null) throw Exception('Compression failed');
        final size = await File(result.path).length();
        if (onProgress != null) onProgress(1.0);
        return CompressionResult(
          original: image,
          compressedPath: result.path,
          compressedSizeBytes: size,
          status: size <= targetBytes
              ? CompressionResultStatus.targetReached
              : CompressionResultStatus.targetNotReached,
          attempts: 1,
          finalQuality: 100,
        );
      }

      // Iterative binary search
      int minQuality = 10;
      int maxQuality = 90;
      int attempts = 0;
      const int maxAttempts = 7;

      String? bestUnderTargetPath;
      int bestUnderTargetSize = -1;
      int bestUnderTargetQuality = -1;

      String? fallbackPath; // Lowest quality tested if we fail to reach target
      int fallbackSize = -1;
      int fallbackQuality = -1;

      while (minQuality <= maxQuality && attempts < maxAttempts) {
        attempts++;
        if (onProgress != null) onProgress(attempts / maxAttempts);

        int midQuality = (minQuality + maxQuality) ~/ 2;
        final candidatePath = '${dir.path}/${_uuid.v4()}_compressed.$ext';

        XFile? result = await FlutterImageCompress.compressAndGetFile(
          image.path,
          candidatePath,
          quality: midQuality,
          format: format,
        );

        if (result == null) throw Exception('Compression failed');
        final candidateSize = await File(result.path).length();

        if (candidateSize <= targetBytes) {
          // Valid candidate!
          // Clean up previous best under target if it exists
          if (bestUnderTargetPath != null &&
              bestUnderTargetPath != candidatePath) {
            try {
              await File(bestUnderTargetPath).delete();
            } catch (_) {}
          }
          bestUnderTargetPath = candidatePath;
          bestUnderTargetSize = candidateSize;
          bestUnderTargetQuality = midQuality;

          // Try to get better visual quality
          minQuality = midQuality + 1;
        } else {
          // Missed target, need smaller size
          // Store as fallback if it's the smallest we've seen
          if (fallbackSize == -1 || candidateSize < fallbackSize) {
            if (fallbackPath != null && fallbackPath != candidatePath) {
              try {
                await File(fallbackPath).delete();
              } catch (_) {}
            }
            fallbackPath = candidatePath;
            fallbackSize = candidateSize;
            fallbackQuality = midQuality;
          } else {
            // Clean up if neither best nor fallback
            try {
              await File(candidatePath).delete();
            } catch (_) {}
          }
          maxQuality = midQuality - 1;
        }
      }

      if (onProgress != null) onProgress(1.0);

      if (bestUnderTargetPath != null) {
        // We reached the target!
        if (fallbackPath != null && fallbackPath != bestUnderTargetPath) {
          try {
            await File(fallbackPath).delete();
          } catch (_) {}
        }
        return CompressionResult(
          original: image,
          compressedPath: bestUnderTargetPath,
          compressedSizeBytes: bestUnderTargetSize,
          status: CompressionResultStatus.targetReached,
          attempts: attempts,
          finalQuality: bestUnderTargetQuality,
        );
      } else {
        // Failed to reach target
        return CompressionResult(
          original: image,
          compressedPath: fallbackPath ?? image.path,
          compressedSizeBytes: fallbackSize == -1
              ? image.sizeBytes
              : fallbackSize,
          status: CompressionResultStatus.targetNotReached,
          attempts: attempts,
          finalQuality: fallbackQuality == -1 ? 100 : fallbackQuality,
        );
      }
    }

    // 2. Normal Quality Mode
    int targetQuality = _getQualityFromPreset(settings);
    final targetPath = '${dir.path}/${_uuid.v4()}_compressed.$ext';
    if (onProgress != null) onProgress(0.1);
    XFile? result = await FlutterImageCompress.compressAndGetFile(
      image.path,
      targetPath,
      quality: targetQuality,
      format: format,
    );
    if (onProgress != null) onProgress(0.9);
    if (result == null) throw Exception('Compression failed or returned null');
    final compressedFile = File(result.path);
    final compressedSizeBytes = await compressedFile.length();
    if (onProgress != null) onProgress(1.0);

    return CompressionResult(
      original: image,
      compressedPath: result.path,
      compressedSizeBytes: compressedSizeBytes,
      status: CompressionResultStatus.success,
      attempts: 1,
      finalQuality: targetQuality,
    );
  }

  @override
  Future<List<CompressionResult>> compressMultipleImages({
    required List<SelectedImage> images,
    required CompressionSettings settings,
    void Function(int index, double progress)? onProgress,
  }) async {
    List<CompressionResult> results = [];

    // Process sequentially to avoid memory spikes from decoding multiple large images simultaneously
    for (int i = 0; i < images.length; i++) {
      try {
        final result = await compressImage(
          image: images[i],
          settings: settings,
          onProgress: onProgress != null ? (p) => onProgress(i, p) : null,
        );
        results.add(result);
      } catch (e) {
        // We handle errors gracefully at the batch level.
        // If one fails, we throw to let the UI know, or we could continue.
        // For simplicity, throwing here aborts the batch.
        throw Exception('Failed on image ${images[i].name}: $e');
      }
    }

    return results;
  }

  int _getQualityFromPreset(CompressionSettings settings) {
    switch (settings.preset) {
      case CompressionPreset.highQuality:
        return 90;
      case CompressionPreset.balanced:
        return 75;
      case CompressionPreset.smallSize:
        return 50;
      case CompressionPreset.custom:
        return settings.customQuality;
    }
  }

  CompressFormat _getFormat(CompressionFormat format) {
    switch (format) {
      case CompressionFormat.jpg:
        return CompressFormat.jpeg;
      case CompressionFormat.png:
        return CompressFormat.png;
      case CompressionFormat.webp:
        return CompressFormat.webp;
    }
  }

  String _getExtension(CompressionFormat format) {
    switch (format) {
      case CompressionFormat.jpg:
        return 'jpg';
      case CompressionFormat.png:
        return 'png';
      case CompressionFormat.webp:
        return 'webp';
    }
  }
}
