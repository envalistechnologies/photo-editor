import 'package:flutter/material.dart';

class PrivacyRegion {
  final String id;
  final Rect normalizedRect; // Rect with coordinates from 0.0 to 1.0
  final int strength;

  const PrivacyRegion({
    required this.id,
    required this.normalizedRect,
    this.strength = 75,
  });

  PrivacyRegion copyWith({String? id, Rect? normalizedRect, int? strength}) {
    return PrivacyRegion(
      id: id ?? this.id,
      normalizedRect: normalizedRect ?? this.normalizedRect,
      strength: strength ?? this.strength,
    );
  }
}
