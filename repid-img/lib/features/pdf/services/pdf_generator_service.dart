import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:uuid/uuid.dart';

import '../../compress/models/selected_image.dart';
import '../models/pdf_settings.dart';

class PdfGenerationResult {
  final String path;
  final int sizeBytes;
  final int pageCount;
  final PdfSettings settings;

  PdfGenerationResult({
    required this.path,
    required this.sizeBytes,
    required this.pageCount,
    required this.settings,
  });
}

class PdfGeneratorService {
  final _uuid = const Uuid();

  // Defines max dimensions based on quality
  int _getMaxSizeForQuality(PdfQuality quality) {
    switch (quality) {
      case PdfQuality.high:
        return 2048; // Max 2K
      case PdfQuality.balanced:
        return 1440; // Max 1440p
      case PdfQuality.smallFile:
        return 1080; // Max 1080p
    }
  }

  int _getCompressQuality(PdfQuality quality) {
    switch (quality) {
      case PdfQuality.high:
        return 95;
      case PdfQuality.balanced:
        return 80;
      case PdfQuality.smallFile:
        return 65;
    }
  }

  // Pre-process image to avoid OutOfMemoryError when dealing with many large photos
  Future<Uint8List?> _processImageForPdf(
    String imagePath,
    PdfQuality quality,
  ) async {
    final maxSize = _getMaxSizeForQuality(quality);
    final compressQuality = _getCompressQuality(quality);

    try {
      // Compress and resize directly to memory
      final Uint8List? result = await FlutterImageCompress.compressWithFile(
        imagePath,
        minWidth: maxSize,
        minHeight: maxSize,
        quality: compressQuality,
        format: CompressFormat.jpeg,
      );

      return result;
    } catch (e) {
      debugPrint('Failed to compress image for PDF: $e');
      // Fallback: read bytes directly if compression fails, but this is dangerous for memory
      try {
        return await File(imagePath).readAsBytes();
      } catch (e2) {
        return null;
      }
    }
  }

  Future<PdfGenerationResult> generatePdf({
    required List<SelectedImage> images,
    required PdfSettings settings,
    void Function(double progress, String currentFile)? onProgress,
    required bool Function() isCancelled,
  }) async {
    final pdf = pw.Document(
      compress: true, // Internal deflate compression
    );

    int processedCount = 0;

    for (var i = 0; i < images.length; i++) {
      if (isCancelled()) {
        throw Exception('Operation cancelled');
      }

      final image = images[i];
      if (onProgress != null) {
        onProgress(processedCount / images.length, image.name);
      }

      // 1. Process image to manageable size to prevent OOM
      final imageBytes = await _processImageForPdf(
        image.path,
        settings.quality,
      );
      if (imageBytes == null) {
        throw Exception('Failed to process image: ${image.name}');
      }

      // 2. Decode for PDF
      final pdfImage = pw.MemoryImage(imageBytes);

      // 3. Determine Page Format
      PdfPageFormat pageFormat;
      switch (settings.pageSize) {
        case PageSize.a4:
          pageFormat = PdfPageFormat.a4;
          break;
        case PageSize.letter:
          pageFormat = PdfPageFormat.letter;
          break;
        case PageSize.a5:
          pageFormat = PdfPageFormat.a5;
          break;
        case PageSize.original:
          // We must read the actual width and height of the processed image to create a perfect format
          pageFormat = PdfPageFormat(
            pdfImage.width!.toDouble(),
            pdfImage.height!.toDouble(),
          );
          break;
      }

      // 4. Apply Orientation (unless original size)
      if (settings.pageSize != PageSize.original) {
        if (settings.orientation == PageOrientation.landscape) {
          pageFormat = pageFormat.landscape;
        } else if (settings.orientation == PageOrientation.portrait) {
          pageFormat = pageFormat.portrait;
        } else if (settings.orientation == PageOrientation.auto) {
          if (pdfImage.width! > pdfImage.height!) {
            pageFormat = pageFormat.landscape;
          } else {
            pageFormat = pageFormat.portrait;
          }
        }
      }

      // 5. Apply Margins
      double marginValue = 0;
      switch (settings.margin) {
        case PageMargin.none:
          marginValue = 0;
          break;
        case PageMargin.small:
          marginValue = 14.17; // ~5mm
          break;
        case PageMargin.medium:
          marginValue = 28.34; // ~10mm
          break;
        case PageMargin.large:
          marginValue = 56.69; // ~20mm
          break;
      }

      final pageMargin = pw.EdgeInsets.all(marginValue);

      // 6. Build the page
      pdf.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: pageMargin,
          build: (pw.Context context) {
            pw.Widget content = pw.Image(
              pdfImage,
              fit: settings.imageFit == ImageFit.fit
                  ? pw.BoxFit.contain
                  : pw.BoxFit.cover,
            );

            // Apply Background
            if (settings.background == PageBackground.black) {
              content = pw.Container(
                color: PdfColors.black,
                child: pw.Center(child: content),
              );
            } else {
              content = pw.Container(
                color: PdfColors.white, // Default to white
                child: pw.Center(child: content),
              );
            }

            // Apply Page Numbers
            if (settings.showPageNumbers) {
              content = pw.Stack(
                children: [
                  content,
                  pw.Positioned(
                    bottom: marginValue == 0 ? 10 : 0,
                    left: 0,
                    right: 0,
                    child: pw.Center(
                      child: pw.Text(
                        '${context.pageNumber}',
                        style: pw.TextStyle(
                          color: settings.background == PageBackground.black
                              ? PdfColors.white
                              : PdfColors.black,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            return content;
          },
        ),
      );

      processedCount++;
    }

    if (isCancelled()) {
      throw Exception('Operation cancelled');
    }

    if (onProgress != null) {
      onProgress(1.0, 'Finalizing PDF...');
    }

    // Generate output file
    final dir = await getTemporaryDirectory();
    final outputPath = '${dir.path}/Images_to_PDF_${_uuid.v4()}.pdf';
    final file = File(outputPath);

    final pdfBytes = await pdf.save();
    await file.writeAsBytes(pdfBytes);

    final finalSize = await file.length();

    return PdfGenerationResult(
      path: outputPath,
      sizeBytes: finalSize,
      pageCount: images.length,
      settings: settings,
    );
  }
}
