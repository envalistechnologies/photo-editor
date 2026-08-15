import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/workspace_image.dart';
import 'checkerboard_painter.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/theme/app_spacing.dart';

class UnifiedImageViewer extends StatelessWidget {
  final WorkspaceImage? image;

  const UnifiedImageViewer({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    if (image == null) {
      return const Center(child: Text('No Image Selected'));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPngOrProcessed =
        image!.displayPath.toLowerCase().endsWith('.png') ||
        image!.hasProcessedResult;

    return Stack(
      children: [
        // Checkerboard / Solid background
        Positioned.fill(
          child: Container(
            color: isDark ? Colors.black : AppColors.surfaceLight,
            child: isPngOrProcessed
                ? CustomPaint(
                    painter: CheckerboardPainter(
                      colorLight: isDark
                          ? const Color(0xFF222222)
                          : const Color(0xFFEEEEEE),
                      colorDark: isDark
                          ? const Color(0xFF181818)
                          : const Color(0xFFE0E0E0),
                    ),
                  )
                : null,
          ),
        ),

        // Image
        Positioned.fill(
          child: InteractiveViewer(
            minScale: 1.0,
            maxScale: 5.0,
            child: Image.file(
              File(image!.displayPath),
              key: ValueKey(image!.displayPath),
              fit: BoxFit.contain,
              gaplessPlayback: true,
              errorBuilder: (ctx, err, stack) {
                return const Center(
                  child: Icon(
                    Icons.broken_image,
                    size: 64,
                    color: AppColors.error,
                  ),
                );
              },
            ),
          ),
        ),

        // Processing Overlay
        if (image!.processingState == ProcessingState.processing)
          Positioned.fill(
            child: Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s12),
                    Text(
                      'Removing background...',
                      style: AppTypography.title.copyWith(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
