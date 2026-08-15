import 'package:flutter/material.dart';

enum CropAspectRatio {
  free('Free', null),
  sq1_1('1:1', 1.0),
  r4_3('4:3', 4.0 / 3.0),
  r3_4('3:4', 3.0 / 4.0),
  r16_9('16:9', 16.0 / 9.0),
  r9_16('9:16', 9.0 / 16.0);

  final String title;
  final double? ratio; // width / height

  const CropAspectRatio(this.title, this.ratio);
}

class CropState {
  final Rect normalizedRect;
  final CropAspectRatio aspectRatio;
  final bool isActive;
  final bool isProcessing;

  const CropState({
    this.normalizedRect = const Rect.fromLTWH(0.0, 0.0, 1.0, 1.0),
    this.aspectRatio = CropAspectRatio.free,
    this.isActive = false,
    this.isProcessing = false,
  });

  CropState copyWith({
    Rect? normalizedRect,
    CropAspectRatio? aspectRatio,
    bool? isActive,
    bool? isProcessing,
  }) {
    return CropState(
      normalizedRect: normalizedRect ?? this.normalizedRect,
      aspectRatio: aspectRatio ?? this.aspectRatio,
      isActive: isActive ?? this.isActive,
      isProcessing: isProcessing ?? this.isProcessing,
    );
  }
}
