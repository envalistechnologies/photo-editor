import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../compress/models/compression_settings.dart';
import '../../compress/models/selected_image.dart';
import '../models/transform_result.dart';
import '../utils/crop_coordinate_helper.dart';

class ImageTransformService {
  static const int _maxSafeDimension =
      4096; // Controlled safety downscale limit

  /// Flips the image horizontally or vertically.
  Future<TransformResult> flipImage({
    required SelectedImage image,
    required bool flipHorizontal,
    required bool flipVertical,
    CompressionFormat format = CompressionFormat.jpg,
  }) async {
    final stopwatch = Stopwatch()..start();

    final file = File(image.path);
    if (!await file.exists()) {
      throw Exception('Source image file not found.');
    }

    final Uint8List bytes = await file.readAsBytes();
    img.Image? decoded = img.decodeImage(bytes);

    if (decoded == null) {
      throw Exception('Failed to decode input image.');
    }

    // Bake EXIF orientation to ensure transformations reflect physical pixels
    decoded = img.bakeOrientation(decoded);
    decoded = _downscaleIfNecessary(decoded);

    // Apply flip operations
    if (flipHorizontal) {
      decoded = img.copyFlip(decoded, direction: img.FlipDirection.horizontal);
    }
    if (flipVertical) {
      decoded = img.copyFlip(decoded, direction: img.FlipDirection.vertical);
    }

    return await _saveAndEncodeResult(
      decodedImage: decoded,
      sourceImage: image,
      format: format,
      operationName: 'Flip',
      stopwatch: stopwatch,
    );
  }

  /// Rotates the image by 90, 180, or 270 degrees clockwise.
  Future<TransformResult> rotateImage({
    required SelectedImage image,
    required int angleDegrees, // 90, 180, 270
    CompressionFormat format = CompressionFormat.jpg,
  }) async {
    final stopwatch = Stopwatch()..start();

    final file = File(image.path);
    if (!await file.exists()) {
      throw Exception('Source image file not found.');
    }

    final Uint8List bytes = await file.readAsBytes();
    img.Image? decoded = img.decodeImage(bytes);

    if (decoded == null) {
      throw Exception('Failed to decode input image.');
    }

    // Bake EXIF orientation first
    decoded = img.bakeOrientation(decoded);
    decoded = _downscaleIfNecessary(decoded);

    // Rotate clockwise
    decoded = img.copyRotate(decoded, angle: angleDegrees);

    return await _saveAndEncodeResult(
      decodedImage: decoded,
      sourceImage: image,
      format: format,
      operationName: 'Rotate',
      stopwatch: stopwatch,
    );
  }

  /// Crops the image using normalized (0.0 to 1.0) coordinates.
  Future<TransformResult> cropImage({
    required SelectedImage image,
    required Rect normalizedRect,
    CompressionFormat format = CompressionFormat.jpg,
  }) async {
    final stopwatch = Stopwatch()..start();

    final file = File(image.path);
    if (!await file.exists()) {
      throw Exception('Source image file not found.');
    }

    final Uint8List bytes = await file.readAsBytes();
    img.Image? decoded = img.decodeImage(bytes);

    if (decoded == null) {
      throw Exception('Failed to decode input image.');
    }

    // Bake EXIF orientation first so pixel crop aligns perfectly
    decoded = img.bakeOrientation(decoded);
    decoded = _downscaleIfNecessary(decoded);

    final pixelRect = CropCoordinateHelper.normalizedToPixel(
      normalizedRect: normalizedRect,
      imageWidth: decoded.width,
      imageHeight: decoded.height,
    );

    final int pxX = pixelRect.left.toInt();
    final int pxY = pixelRect.top.toInt();
    final int pxW = pixelRect.width.toInt();
    final int pxH = pixelRect.height.toInt();

    // Perform actual crop
    decoded = img.copyCrop(decoded, x: pxX, y: pxY, width: pxW, height: pxH);

    return await _saveAndEncodeResult(
      decodedImage: decoded,
      sourceImage: image,
      format: format,
      operationName: 'Crop',
      stopwatch: stopwatch,
    );
  }

  /// Helper to encode and save transformed image to a unique temporary output path.
  Future<TransformResult> _saveAndEncodeResult({
    required img.Image decodedImage,
    required SelectedImage sourceImage,
    required CompressionFormat format,
    required String operationName,
    required Stopwatch stopwatch,
  }) async {
    final isPng =
        format == CompressionFormat.png ||
        sourceImage.path.toLowerCase().endsWith('.png');

    final Uint8List encodedBytes = isPng
        ? Uint8List.fromList(img.encodePng(decodedImage))
        : Uint8List.fromList(img.encodeJpg(decodedImage, quality: 92));

    final tempDir = await getTemporaryDirectory();
    final ext = isPng ? '.png' : '.jpg';
    final baseName = p.basenameWithoutExtension(sourceImage.name);
    final ts = DateTime.now().millisecondsSinceEpoch;
    final outputPath = p.join(
      tempDir.path,
      '${baseName}_${operationName.toLowerCase()}_$ts$ext',
    );

    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(encodedBytes);

    stopwatch.stop();

    return TransformResult(
      outputPath: outputPath,
      width: decodedImage.width,
      height: decodedImage.height,
      sizeBytes: encodedBytes.length,
      format: isPng ? CompressionFormat.png : CompressionFormat.jpg,
      processingTimeMs: stopwatch.elapsedMilliseconds,
      operationName: operationName,
    );
  }

  img.Image _downscaleIfNecessary(img.Image image) {
    if (image.width > _maxSafeDimension || image.height > _maxSafeDimension) {
      if (image.width >= image.height) {
        return img.copyResize(image, width: _maxSafeDimension);
      } else {
        return img.copyResize(image, height: _maxSafeDimension);
      }
    }
    return image;
  }
}
