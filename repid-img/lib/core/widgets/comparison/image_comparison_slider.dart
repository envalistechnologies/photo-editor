import 'dart:io';
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

class ImageComparisonSlider extends StatefulWidget {
  final File originalFile;
  final File processedFile;

  const ImageComparisonSlider({
    super.key,
    required this.originalFile,
    required this.processedFile,
  });

  @override
  State<ImageComparisonSlider> createState() => _ImageComparisonSliderState();
}

class _ImageComparisonSliderState extends State<ImageComparisonSlider> {
  double _position = 0.5;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Cache width based on constraints to prevent memory spikes
        int? cacheWidth;
        if (constraints.maxWidth > 0 &&
            constraints.maxWidth != double.infinity) {
          cacheWidth =
              (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context))
                  .round();
        }

        final originalImage = Image.file(
          widget.originalFile,
          fit: BoxFit.contain,
          cacheWidth: cacheWidth,
        );

        final processedImage = Image.file(
          widget.processedFile,
          fit: BoxFit.contain,
          cacheWidth: cacheWidth,
        );

        return GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              _position += details.delta.dx / constraints.maxWidth;
              _position = _position.clamp(0.0, 1.0);
            });
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Original Image (Bottom layer)
              originalImage,

              // Processed Image (Top layer, clipped)
              ClipRect(
                clipper: _SliderClipper(_position),
                child: processedImage,
              ),

              // Slider Divider
              Positioned(
                left:
                    constraints.maxWidth * _position -
                    16, // Center the 32px wide touch target
                top: 0,
                bottom: 0,
                width: 32,
                child: _buildSliderHandle(),
              ),

              // Labels
              if (_position > 0.15)
                Positioned(left: 16, top: 16, child: _buildLabel('ORIGINAL')),
              if (_position < 0.85)
                Positioned(right: 16, top: 16, child: _buildLabel('PROCESSED')),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSliderHandle() {
    return Container(
      color: Colors.transparent, // Touch area
      child: Center(
        child: Container(
          width: 4,
          height: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Center(
            child: Container(
              width: 24,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.unfold_more,
                size: 16,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ),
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

class _SliderClipper extends CustomClipper<Rect> {
  final double position;
  _SliderClipper(this.position);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(size.width * position, 0, size.width, size.height);
  }

  @override
  bool shouldReclip(_SliderClipper oldClipper) =>
      oldClipper.position != position;
}
