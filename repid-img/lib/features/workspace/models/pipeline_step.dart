class PipelineStep {
  final String id;
  final String label; // e.g. 'Crop', 'Rotate 90°', 'Blur', 'Remove BG'
  final String outputPath;
  final int width;
  final int height;
  final int sizeBytes;
  final DateTime timestamp;

  const PipelineStep({
    required this.id,
    required this.label,
    required this.outputPath,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.timestamp,
  });
}
