class ResizeResultItem {
  final String originalPath;
  final String resizedPath;
  final int originalSizeBytes;
  final int resizedSizeBytes;
  final int originalWidth;
  final int originalHeight;
  final int resizedWidth;
  final int resizedHeight;

  const ResizeResultItem({
    required this.originalPath,
    required this.resizedPath,
    required this.originalSizeBytes,
    required this.resizedSizeBytes,
    required this.originalWidth,
    required this.originalHeight,
    required this.resizedWidth,
    required this.resizedHeight,
  });
}
