import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../../compress/models/compression_settings.dart';
import '../../compress/models/selected_image.dart';
import '../models/blur_result.dart';
import '../models/privacy_region.dart';

class BlurService {
  static const int _maxSafeDimension = 2048;

  Future<BlurResult> applyWholeImageBlur({
    required SelectedImage image,
    required int strength,
    CompressionFormat format = CompressionFormat.jpg,
  }) async {
    final stopwatch = Stopwatch()..start();

    final file = File(image.path);
    if (!await file.exists()) {
      throw Exception('Source image file not found.');
    }

    final Uint8List bytes = await file.readAsBytes();
    img.Image? decodedImage = img.decodeImage(bytes);

    if (decodedImage == null) {
      throw Exception('Failed to decode input image.');
    }

    // Controlled downscaling for massive images to prevent OOM
    if (decodedImage.width > _maxSafeDimension ||
        decodedImage.height > _maxSafeDimension) {
      if (decodedImage.width >= decodedImage.height) {
        decodedImage = img.copyResize(decodedImage, width: _maxSafeDimension);
      } else {
        decodedImage = img.copyResize(decodedImage, height: _maxSafeDimension);
      }
    }

    final radius = (strength * 0.35).round().clamp(1, 45);
    final blurredImage = img.gaussianBlur(decodedImage, radius: radius);

    final isPng =
        format == CompressionFormat.png ||
        image.path.toLowerCase().endsWith('.png');
    final encodedBytes = isPng
        ? Uint8List.fromList(img.encodePng(blurredImage))
        : Uint8List.fromList(img.encodeJpg(blurredImage, quality: 90));

    final tempDir = await getTemporaryDirectory();
    final ext = isPng ? '.png' : '.jpg';
    final baseName = p.basenameWithoutExtension(image.name);
    final ts = DateTime.now().millisecondsSinceEpoch;
    final outputPath = p.join(tempDir.path, '${baseName}_blurred_$ts$ext');

    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(encodedBytes);

    stopwatch.stop();

    return BlurResult(
      outputPath: outputPath,
      width: blurredImage.width,
      height: blurredImage.height,
      sizeBytes: encodedBytes.length,
      format: isPng ? CompressionFormat.png : CompressionFormat.jpg,
      processingTimeMs: stopwatch.elapsedMilliseconds,
      isPrivacyBlur: false,
    );
  }

  Future<BlurResult> applyPrivacyBlur({
    required SelectedImage image,
    required List<PrivacyRegion> regions,
    required int defaultStrength,
    CompressionFormat format = CompressionFormat.png,
  }) async {
    final stopwatch = Stopwatch()..start();

    final file = File(image.path);
    if (!await file.exists()) {
      throw Exception('Source image file not found.');
    }

    final Uint8List bytes = await file.readAsBytes();
    img.Image? decodedImage = img.decodeImage(bytes);

    if (decodedImage == null) {
      throw Exception('Failed to decode input image.');
    }

    final width = decodedImage.width;
    final height = decodedImage.height;

    // Apply real pixel blur for each privacy region
    for (final region in regions) {
      final rect = region.normalizedRect;

      final left = (rect.left * width).round().clamp(0, width - 1);
      final top = (rect.top * height).round().clamp(0, height - 1);
      final right = (rect.right * width).round().clamp(1, width);
      final bottom = (rect.bottom * height).round().clamp(1, height);

      final cropW = right - left;
      final cropH = bottom - top;

      if (cropW > 2 && cropH > 2) {
        final subImg = img.copyCrop(
          decodedImage,
          x: left,
          y: top,
          width: cropW,
          height: cropH,
        );

        final radius =
            ((region.strength > 0 ? region.strength : defaultStrength) * 0.35)
                .round()
                .clamp(5, 50);

        final blurredSubImg = img.gaussianBlur(subImg, radius: radius);

        img.compositeImage(decodedImage, blurredSubImg, dstX: left, dstY: top);
      }
    }

    final isPng =
        format == CompressionFormat.png ||
        image.path.toLowerCase().endsWith('.png');
    final encodedBytes = isPng
        ? Uint8List.fromList(img.encodePng(decodedImage))
        : Uint8List.fromList(img.encodeJpg(decodedImage, quality: 90));

    final tempDir = await getTemporaryDirectory();
    final ext = isPng ? '.png' : '.jpg';
    final baseName = p.basenameWithoutExtension(image.name);
    final ts = DateTime.now().millisecondsSinceEpoch;
    final outputPath = p.join(tempDir.path, '${baseName}_privacy_blur_$ts$ext');

    final outputFile = File(outputPath);
    await outputFile.writeAsBytes(encodedBytes);

    stopwatch.stop();

    return BlurResult(
      outputPath: outputPath,
      width: width,
      height: height,
      sizeBytes: encodedBytes.length,
      format: isPng ? CompressionFormat.png : CompressionFormat.jpg,
      processingTimeMs: stopwatch.elapsedMilliseconds,
      isPrivacyBlur: true,
      regionCount: regions.length,
    );
  }
}
