enum CompressionPreset {
  highQuality('High Quality', 'Best visual quality'),
  balanced('Balanced', 'Recommended'),
  smallSize('Small Size', 'Maximum space savings'),
  custom('Custom', 'Advanced settings');

  final String title;
  final String description;

  const CompressionPreset(this.title, this.description);
}

enum CompressionFormat {
  jpg('JPG'),
  png('PNG'),
  webp('WebP');

  final String title;

  const CompressionFormat(this.title);
}

enum CompressionMode { quality, targetSize }

class CompressionSettings {
  final CompressionMode mode;
  final CompressionPreset preset;
  final int customQuality;
  final CompressionFormat format;
  final int? targetSizeKb;

  const CompressionSettings({
    this.mode = CompressionMode.quality,
    this.preset = CompressionPreset.balanced,
    this.customQuality = 80,
    this.format = CompressionFormat.jpg,
    this.targetSizeKb,
  });

  CompressionSettings copyWith({
    CompressionMode? mode,
    CompressionPreset? preset,
    int? customQuality,
    CompressionFormat? format,
    int? targetSizeKb,
    bool clearTargetSize = false,
  }) {
    return CompressionSettings(
      mode: mode ?? this.mode,
      preset: preset ?? this.preset,
      customQuality: customQuality ?? this.customQuality,
      format: format ?? this.format,
      targetSizeKb: clearTargetSize
          ? null
          : (targetSizeKb ?? this.targetSizeKb),
    );
  }
}
