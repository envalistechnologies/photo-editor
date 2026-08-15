class SelectedImage {
  final String path;
  final String name;
  final int sizeBytes;
  final int width;
  final int height;

  const SelectedImage({
    required this.path,
    required this.name,
    required this.sizeBytes,
    required this.width,
    required this.height,
  });

  String get formattedSize {
    if (sizeBytes < 1024) {
      return '$sizeBytes B';
    }
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  SelectedImage copyWith({
    String? path,
    String? name,
    int? sizeBytes,
    int? width,
    int? height,
  }) {
    return SelectedImage(
      path: path ?? this.path,
      name: name ?? this.name,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }
}
