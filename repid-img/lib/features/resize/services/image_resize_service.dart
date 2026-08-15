import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:image/image.dart' as img;
import 'package:image_size_getter/image_size_getter.dart' as isg;
import 'package:image_size_getter/file_input.dart' as isg_file;
import '../../compress/models/selected_image.dart';
import '../models/resize_mode.dart';
import '../models/resize_settings.dart';
import '../models/resize_result_item.dart';

abstract class ImageResizeService {
  Future<ResizeResultItem> resizeImage({
    required SelectedImage image,
    required ResizeSettings settings,
    void Function(double)? onProgress,
  });

  Future<List<ResizeResultItem>> resizeMultipleImages({
    required List<SelectedImage> images,
    required ResizeSettings settings,
    void Function(int index, double progress)? onProgress,
  });
}

class LocalImageResizeService implements ImageResizeService {
  final _uuid = const Uuid();

  @override
  Future<ResizeResultItem> resizeImage({
    required SelectedImage image,
    required ResizeSettings settings,
    void Function(double)? onProgress,
  }) async {
    onProgress?.call(0.1);

    // Calculate target dimensions
    int targetWidth = image.width;
    int targetHeight = image.height;

    if (settings.mode == ResizeMode.custom) {
      targetWidth = settings.width ?? targetWidth;
      targetHeight = settings.height ?? targetHeight;
    } else if (settings.mode == ResizeMode.percentage) {
      final double pct = (settings.percentage ?? 100) / 100.0;
      targetWidth = (targetWidth * pct).round();
      targetHeight = (targetHeight * pct).round();
    } else if (settings.mode == ResizeMode.preset) {
      final double originalRatio = image.width / image.height;
      final int presetW = settings.width ?? targetWidth;
      final int presetH = settings.height ?? targetHeight;
      final double presetRatio = presetW / presetH;

      if (originalRatio > presetRatio) {
        targetWidth = presetW;
        targetHeight = (presetW / originalRatio).round();
      } else {
        targetHeight = presetH;
        targetWidth = (presetH * originalRatio).round();
      }
    }

    targetWidth = targetWidth.clamp(1, 100000);
    targetHeight = targetHeight.clamp(1, 100000);

    onProgress?.call(0.3);

    final tempDir = await getTemporaryDirectory();
    final ext = image.path.split('.').last.toLowerCase();
    final format = _getFormat(ext);
    final outputPath = '${tempDir.path}/resize_${_uuid.v4()}.$ext';

    if (settings.lockAspectRatio) {
      // Use native flutter_image_compress (fast, memory safe)
      await FlutterImageCompress.compressAndGetFile(
        image.path,
        outputPath,
        minWidth: targetWidth,
        minHeight: targetHeight,
        quality: 100, // preserve quality, just resize
        format: format,
        keepExif: true,
      );
    } else {
      // Aspect ratio is unlocked (distorted), must use pure Dart to stretch
      final resultPath = await compute(_resizeDistortedIsolate, {
        'inputPath': image.path,
        'outputPath': outputPath,
        'width': targetWidth,
        'height': targetHeight,
      });
      if (resultPath == null) throw Exception("Failed to resize image");
    }

    onProgress?.call(0.8);

    final outFile = File(outputPath);
    final newSize = await outFile.length();

    final fileInput = isg_file.FileInput(outFile);
    final finalSize = isg.ImageSizeGetter.getSize(fileInput);

    onProgress?.call(1.0);

    return ResizeResultItem(
      originalPath: image.path,
      resizedPath: outputPath,
      originalSizeBytes: image.sizeBytes,
      resizedSizeBytes: newSize,
      originalWidth: image.width,
      originalHeight: image.height,
      resizedWidth: finalSize.width,
      resizedHeight: finalSize.height,
    );
  }

  @override
  Future<List<ResizeResultItem>> resizeMultipleImages({
    required List<SelectedImage> images,
    required ResizeSettings settings,
    void Function(int index, double progress)? onProgress,
  }) async {
    final List<ResizeResultItem> results = [];
    for (int i = 0; i < images.length; i++) {
      onProgress?.call(i, 0.0);
      final result = await resizeImage(
        image: images[i],
        settings: settings,
        onProgress: (progress) {
          onProgress?.call(i, progress);
        },
      );
      results.add(result);
    }
    return results;
  }

  CompressFormat _getFormat(String ext) {
    if (ext == 'png') return CompressFormat.png;
    if (ext == 'webp') return CompressFormat.webp;
    return CompressFormat.jpeg;
  }
}

// Top-level function for isolate
String? _resizeDistortedIsolate(Map<String, dynamic> args) {
  final String inputPath = args['inputPath'];
  final String outputPath = args['outputPath'];
  final int width = args['width'];
  final int height = args['height'];

  final bytes = File(inputPath).readAsBytesSync();
  final image = img.decodeImage(bytes);
  if (image == null) return null;

  // Resize without maintaining aspect ratio (stretching)
  final resized = img.copyResize(
    image,
    width: width,
    height: height,
    maintainAspect: false,
    interpolation: img.Interpolation.average,
  );

  final ext = outputPath.split('.').last.toLowerCase();
  List<int> outBytes;
  if (ext == 'png') {
    outBytes = img.encodePng(resized);
  } else if (ext == 'webp') {
    outBytes = img.encodeWebP(resized);
  } else {
    outBytes = img.encodeJpg(resized, quality: 100);
  }

  File(outputPath).writeAsBytesSync(outBytes);
  return outputPath;
}
