import 'package:flutter/material.dart';
import '../../compress/models/compression_settings.dart';

class AppSettings {
  final ThemeMode themeMode;
  final CompressionMode defaultCompressionMode;
  final CompressionPreset defaultCompressionPreset;
  final int defaultTargetSizeKb;
  final CompressionFormat defaultOutputFormat;
  final bool maintainAspectRatio;
  // Using strings for resize preset as it might be easier
  final String defaultResizePreset;
  final bool keepHistory;
  final bool onboardingCompleted;

  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.defaultCompressionMode = CompressionMode.quality,
    this.defaultCompressionPreset = CompressionPreset.balanced,
    this.defaultTargetSizeKb = 500,
    this.defaultOutputFormat = CompressionFormat.jpg,
    this.maintainAspectRatio = true,
    this.defaultResizePreset = '1080x1080',
    this.keepHistory = true,
    this.onboardingCompleted = false,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    CompressionMode? defaultCompressionMode,
    CompressionPreset? defaultCompressionPreset,
    int? defaultTargetSizeKb,
    CompressionFormat? defaultOutputFormat,
    bool? maintainAspectRatio,
    String? defaultResizePreset,
    bool? keepHistory,
    bool? onboardingCompleted,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      defaultCompressionMode:
          defaultCompressionMode ?? this.defaultCompressionMode,
      defaultCompressionPreset:
          defaultCompressionPreset ?? this.defaultCompressionPreset,
      defaultTargetSizeKb: defaultTargetSizeKb ?? this.defaultTargetSizeKb,
      defaultOutputFormat: defaultOutputFormat ?? this.defaultOutputFormat,
      maintainAspectRatio: maintainAspectRatio ?? this.maintainAspectRatio,
      defaultResizePreset: defaultResizePreset ?? this.defaultResizePreset,
      keepHistory: keepHistory ?? this.keepHistory,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'defaultCompressionMode': defaultCompressionMode.name,
      'defaultCompressionPreset': defaultCompressionPreset.name,
      'defaultTargetSizeKb': defaultTargetSizeKb,
      'defaultOutputFormat': defaultOutputFormat.name,
      'maintainAspectRatio': maintainAspectRatio,
      'defaultResizePreset': defaultResizePreset,
      'keepHistory': keepHistory,
      'onboardingCompleted': onboardingCompleted,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (e) => e.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      defaultCompressionMode: CompressionMode.values.firstWhere(
        (e) => e.name == json['defaultCompressionMode'],
        orElse: () => CompressionMode.quality,
      ),
      defaultCompressionPreset: CompressionPreset.values.firstWhere(
        (e) => e.name == json['defaultCompressionPreset'],
        orElse: () => CompressionPreset.balanced,
      ),
      defaultTargetSizeKb: json['defaultTargetSizeKb'] as int? ?? 500,
      defaultOutputFormat: CompressionFormat.values.firstWhere(
        (e) => e.name == json['defaultOutputFormat'],
        orElse: () => CompressionFormat.jpg,
      ),
      maintainAspectRatio: json['maintainAspectRatio'] as bool? ?? true,
      defaultResizePreset:
          json['defaultResizePreset'] as String? ?? '1080x1080',
      keepHistory: json['keepHistory'] as bool? ?? true,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
    );
  }
}
