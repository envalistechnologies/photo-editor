import '../../compress/models/compression_settings.dart';

class BlurResult {
  final String outputPath;
  final int width;
  final int height;
  final int sizeBytes;
  final CompressionFormat format;
  final int processingTimeMs;
  final bool isPrivacyBlur;
  final int regionCount;

  const BlurResult({
    required this.outputPath,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.format,
    required this.processingTimeMs,
    required this.isPrivacyBlur,
    this.regionCount = 0,
  });
}
