import 'dart:io';
import 'package:flutter/material.dart';

class SideBySideComparison extends StatelessWidget {
  final File originalFile;
  final File processedFile;

  const SideBySideComparison({
    super.key,
    required this.originalFile,
    required this.processedFile,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;

        int? cacheWidth;
        if (constraints.maxWidth > 0 &&
            constraints.maxWidth != double.infinity) {
          double viewWidth = isLandscape
              ? constraints.maxWidth / 2
              : constraints.maxWidth;
          cacheWidth = (viewWidth * MediaQuery.devicePixelRatioOf(context))
              .round();
        }

        final originalImage = Image.file(
          originalFile,
          fit: BoxFit.contain,
          cacheWidth: cacheWidth,
        );

        final processedImage = Image.file(
          processedFile,
          fit: BoxFit.contain,
          cacheWidth: cacheWidth,
        );

        if (isLandscape) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    originalImage,
                    Positioned(
                      left: 16,
                      top: 16,
                      child: _buildLabel('ORIGINAL'),
                    ),
                  ],
                ),
              ),
              const VerticalDivider(width: 2, color: Colors.white24),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    processedImage,
                    Positioned(
                      right: 16,
                      top: 16,
                      child: _buildLabel('PROCESSED'),
                    ),
                  ],
                ),
              ),
            ],
          );
        } else {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    originalImage,
                    Positioned(
                      left: 16,
                      top: 16,
                      child: _buildLabel('ORIGINAL'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 2, color: Colors.white24),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    processedImage,
                    Positioned(
                      right: 16,
                      bottom: 16,
                      child: _buildLabel('PROCESSED'),
                    ),
                  ],
                ),
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildLabel(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
