import '../../compress/models/compression_settings.dart';

class TransformResult {
  final String outputPath;
  final int width;
  final int height;
  final int sizeBytes;
  final CompressionFormat format;
  final int processingTimeMs;
  final String operationName;

  const TransformResult({
    required this.outputPath,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.format,
    required this.processingTimeMs,
    required this.operationName,
  });
}
