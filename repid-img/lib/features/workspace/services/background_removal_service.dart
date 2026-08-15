import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_mlkit_subject_segmentation/google_mlkit_subject_segmentation.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../../compress/models/compression_settings.dart';
import '../../compress/models/selected_image.dart';
import '../models/background_removal_result.dart';

class BackgroundRemovalService {
  static const int _maxSafeDimension = 2048;

  Future<BackgroundRemovalResult> removeBackground({
    required SelectedImage image,
    required BackgroundColorOption bgOption,
    Color? customColor,
    required CompressionFormat format,
  }) async {
    final stopwatch = Stopwatch()..start();

    final file = File(image.path);
    if (!await file.exists()) {
      throw Exception('Source image file not found.');
    }

    final Uint8List originalBytes = await file.readAsBytes();
    img.Image? decodedImage = img.decodeImage(originalBytes);

    if (decodedImage == null) {
      throw Exception(
        'Failed to decode input image. Unsupported format or corrupted file.',
      );
    }

    // Controlled downscaling for massive camera photos to avoid OOM
    final originalWidth = decodedImage.width;
    final originalHeight = decodedImage.height;
    if (originalWidth > _maxSafeDimension ||
        originalHeight > _maxSafeDimension) {
      if (originalWidth >= originalHeight) {
        decodedImage = img.copyResize(decodedImage, width: _maxSafeDimension);
      } else {
        decodedImage = img.copyResize(decodedImage, height: _maxSafeDimension);
      }
    }

    // Run ML Kit Subject Segmentation — confidence mask approach only
    final inputImage = InputImage.fromFilePath(file.path);
    final segmenter = SubjectSegmenter(
      options: SubjectSegmenterOptions(
        enableForegroundBitmap: false,
        enableForegroundConfidenceMask: true,
        enableMultipleSubjects: SubjectResultOptions(
          enableConfidenceMask: false,
          enableSubjectBitmap: false,
        ),
      ),
    );

    List<double>? confidenceMask;
    int maskWidth = 0;
    int maskHeight = 0;

    try {
      final SubjectSegmentationResult segResult = await segmenter.processImage(
        inputImage,
      );

      confidenceMask = segResult.foregroundConfidenceMask;

      // ML Kit returns the mask at the InputImage resolution, which may differ
      // from the decoded/downscaled image. We need the mask dimensions.
      // The mask is a flat array of size = maskWidth * maskHeight.
      // ML Kit processes the image at its original resolution.
      if (confidenceMask != null && confidenceMask.isNotEmpty) {
        // The mask is returned at the InputImage dimensions (original file dimensions).
        maskWidth = originalWidth;
        maskHeight = originalHeight;
      }
    } catch (e) {
      throw Exception('Background segmentation engine error: $e');
    } finally {
      await segmenter.close();
    }

    if (confidenceMask == null || confidenceMask.isEmpty) {
      throw Exception(
        'Background removal failed: ML Kit did not return a confidence mask. '
        'Try a different image with a clearly visible subject.',
      );
    }

    final width = decodedImage.width;
    final height = decodedImage.height;
    final outputImg = img.Image(width: width, height: height, numChannels: 4);

    // Background color
    int bgR = 0, bgG = 0, bgB = 0, bgA = 0;
    if (bgOption == BackgroundColorOption.white) {
      bgR = 255;
      bgG = 255;
      bgB = 255;
      bgA = 255;
    } else if (bgOption == BackgroundColorOption.black) {
      bgR = 0;
      bgG = 0;
      bgB = 0;
      bgA = 255;
    } else if (bgOption == BackgroundColorOption.custom &&
        customColor != null) {
      bgR = (customColor.r * 255).round();
      bgG = (customColor.g * 255).round();
      bgB = (customColor.b * 255).round();
      bgA = 255;
    } else {
      // Transparent
      bgR = 0;
      bgG = 0;
      bgB = 0;
      bgA = 0;
    }

    // Apply confidence mask to classify each pixel as foreground or background.
    // The mask may be at a different resolution than the (downscaled) decoded image,
    // so we map coordinates proportionally.
    final double scaleX = maskWidth > 0 ? maskWidth / width : 1.0;
    final double scaleY = maskHeight > 0 ? maskHeight / height : 1.0;
    final int maskW = maskWidth > 0 ? maskWidth : width;

    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        // Map decoded-image pixel to mask pixel
        final int mx = (x * scaleX).round().clamp(
          0,
          maskWidth > 0 ? maskWidth - 1 : width - 1,
        );
        final int my = (y * scaleY).round().clamp(
          0,
          maskHeight > 0 ? maskHeight - 1 : height - 1,
        );
        final int maskIndex = my * maskW + mx;

        final double confidence = (maskIndex < confidenceMask.length)
            ? confidenceMask[maskIndex]
            : 0.0;

        if (confidence > 0.5) {
          // Foreground — keep original pixel
          final srcPixel = decodedImage.getPixel(x, y);
          outputImg.setPixel(x, y, srcPixel);
        } else if (confidence > 0.2) {
          // Edge — alpha-blend for smoother cutout edges
          final srcPixel = decodedImage.getPixel(x, y);
          final alpha = ((confidence - 0.2) / 0.3 * 255).round().clamp(0, 255);

          if (bgA == 0) {
            // Transparent background: just set alpha on the original pixel
            outputImg.setPixelRgba(
              x,
              y,
              srcPixel.r.toInt(),
              srcPixel.g.toInt(),
              srcPixel.b.toInt(),
              alpha,
            );
          } else {
            // Solid background: blend foreground and background
            final fgWeight = alpha / 255.0;
            final bgWeight = 1.0 - fgWeight;
            final r = (srcPixel.r * fgWeight + bgR * bgWeight).round().clamp(
              0,
              255,
            );
            final g = (srcPixel.g * fgWeight + bgG * bgWeight).round().clamp(
              0,
              255,
            );
            final b = (srcPixel.b * fgWeight + bgB * bgWeight).round().clamp(
              0,
              255,
            );
            outputImg.setPixelRgba(x, y, r, g, b, 255);
          }
        } else {
          // Background — replace with chosen background color
          outputImg.setPixelRgba(x, y, bgR, bgG, bgB, bgA);
        }
      }
    }

    // Encode output
    Uint8List encodedBytes;
    final isJpg =
        format == CompressionFormat.jpg &&
        bgOption != BackgroundColorOption.transparent;

    if (isJpg) {
      encodedBytes = Uint8List.fromList(img.encodeJpg(outputImg, quality: 92));
    } else {
      encodedBytes = Uint8List.fromList(img.encodePng(outputImg));
    }

    // Save to temp directory — use unique timestamp to avoid Flutter image cache
    final tempDir = await getTemporaryDirectory();
    final ext = isJpg ? '.jpg' : '.png';
    final baseName = p.basenameWithoutExtension(image.name);
    final ts = DateTime.now().millisecondsSinceEpoch;
    final outputPath = p.join(tempDir.path, '${baseName}_no_bg_$ts$ext');

    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(encodedBytes);

    stopwatch.stop();

    return BackgroundRemovalResult(
      outputPath: outputPath,
      width: width,
      height: height,
      sizeBytes: encodedBytes.length,
      format: isJpg ? CompressionFormat.jpg : CompressionFormat.png,
      bgOption: bgOption,
      customColor: customColor,
      processingTimeMs: stopwatch.elapsedMilliseconds,
    );
  }
}
