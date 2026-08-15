class ResizePreset {
  final String name;
  final int width;
  final int height;

  const ResizePreset(this.name, this.width, this.height);
}

const List<ResizePreset> defaultResizePresets = [
  ResizePreset('HD', 1920, 1080),
  ResizePreset('Square', 1080, 1080),
  ResizePreset('Instagram Portrait', 1080, 1350),
  ResizePreset('Story', 1080, 1920),
];
