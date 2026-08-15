import 'resize_mode.dart';

class ResizeSettings {
  final ResizeMode mode;
  final int? width;
  final int? height;
  final int? percentage;
  final bool lockAspectRatio;

  const ResizeSettings({
    required this.mode,
    this.width,
    this.height,
    this.percentage,
    this.lockAspectRatio = true,
  });
}
