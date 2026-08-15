import '../models/selected_image.dart';
import '../models/compression_settings.dart';

enum CompressionResultStatus {
  success,
  targetReached,
  targetNotReached,
  alreadyUnderTarget,
  failed,
}

class CompressionResult {
  final SelectedImage original;
  final String compressedPath;
  final int compressedSizeBytes;
  final CompressionResultStatus status;
  final int attempts;
  final int finalQuality;

  const CompressionResult({
    required this.original,
    required this.compressedPath,
    required this.compressedSizeBytes,
    this.status = CompressionResultStatus.success,
    this.attempts = 1,
    this.finalQuality = 80,
  });

  double get savedPercentage {
    if (original.sizeBytes == 0) return 0.0;
    return ((original.sizeBytes - compressedSizeBytes) / original.sizeBytes) *
        100.0;
  }
}

abstract class CompressionService {
  Future<CompressionResult> compressImage({
    required SelectedImage image,
    required CompressionSettings settings,
    void Function(double progress)? onProgress,
  });

  Future<List<CompressionResult>> compressMultipleImages({
    required List<SelectedImage> images,
    required CompressionSettings settings,
    void Function(int index, double progress)? onProgress,
  });
}
