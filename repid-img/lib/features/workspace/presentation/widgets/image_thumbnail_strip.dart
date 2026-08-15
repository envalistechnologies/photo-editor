import 'dart:io';
import 'package:flutter/material.dart';
import '../../models/workspace_image.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';

class ImageThumbnailStrip extends StatefulWidget {
  final List<WorkspaceImage> images;
  final int currentIndex;
  final ValueChanged<int> onImageSelected;
  final VoidCallback onAddMore;
  final VoidCallback onRemoveCurrent;

  const ImageThumbnailStrip({
    super.key,
    required this.images,
    required this.currentIndex,
    required this.onImageSelected,
    required this.onAddMore,
    required this.onRemoveCurrent,
  });

  @override
  State<ImageThumbnailStrip> createState() => _ImageThumbnailStripState();
}

class _ImageThumbnailStripState extends State<ImageThumbnailStrip> {
  final ScrollController _scrollController = ScrollController();

  @override
  void didUpdateWidget(ImageThumbnailStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentIndex != oldWidget.currentIndex) {
      _scrollToCurrent();
    }
  }

  void _scrollToCurrent() {
    if (!_scrollController.hasClients) return;

    final itemWidth = 64.0 + AppSpacing.s8;
    final targetOffset = widget.currentIndex * itemWidth;

    // Smoothly scroll to the target offset if it's out of bounds
    // A more advanced approach would use Scrollable.ensureVisible, but calculating offset is simple here.
    if (_scrollController.position.minScrollExtent > targetOffset ||
        _scrollController.position.maxScrollExtent <
            targetOffset - _scrollController.position.viewportDimension) {
      _scrollController.animateTo(
        targetOffset.clamp(
          _scrollController.position.minScrollExtent,
          _scrollController.position.maxScrollExtent,
        ),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header row (Counter + Remove)
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${widget.currentIndex + 1} / ${widget.images.length}',
                style: AppTypography.label.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, size: 20),
                color: AppColors.error,
                onPressed: widget.onRemoveCurrent,
                tooltip: 'Remove current image from workspace',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),

        // Thumbnail List
        SizedBox(
          height: 64,
          child: ListView.builder(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            itemCount: widget.images.length + 1, // +1 for Add button
            itemBuilder: (context, index) {
              if (index == widget.images.length) {
                // Add button
                return GestureDetector(
                  onTap: widget.onAddMore,
                  child: Container(
                    width: 64,
                    height: 64,
                    margin: const EdgeInsets.only(left: AppSpacing.s8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceElevatedDark
                          : AppColors.surfaceElevatedLight,
                      borderRadius: AppRadius.small,
                      border: Border.all(
                        color: isDark
                            ? AppColors.borderDark
                            : AppColors.borderLight,
                      ),
                    ),
                    child: const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                );
              }

              final image = widget.images[index];
              final isSelected = index == widget.currentIndex;

              return GestureDetector(
                onTap: () => widget.onImageSelected(index),
                child: Container(
                  width: 64,
                  height: 64,
                  margin: EdgeInsets.only(
                    right: index < widget.images.length - 1 ? AppSpacing.s8 : 0,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.small,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6.0),
                        child: Image.file(
                          File(
                            image.displayPath,
                          ), // In a real app we'd use a small thumbnail cache
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, _, __) => Container(
                            color: isDark
                                ? AppColors.surfaceElevatedDark
                                : AppColors.surfaceElevatedLight,
                            child: const Icon(Icons.broken_image, size: 24),
                          ),
                        ),
                      ),

                      // Selection badge
                      Positioned(
                        left: 4,
                        top: 4,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: image.isSelected
                                ? AppColors.primary
                                : Colors.black45,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            image.isSelected
                                ? Icons.check
                                : Icons.circle_outlined,
                            size: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),

                      // Status icons
                      if (image.processingState != ProcessingState.idle)
                        Positioned(
                          right: 4,
                          bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: _buildStatusIcon(image.processingState),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIcon(ProcessingState state) {
    switch (state) {
      case ProcessingState.processing:
        return const SizedBox(
          width: 12,
          height: 12,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        );
      case ProcessingState.success:
        return const Icon(Icons.check, size: 12, color: AppColors.success);
      case ProcessingState.error:
        return const Icon(Icons.error, size: 12, color: AppColors.error);
      case ProcessingState.idle:
        return const SizedBox.shrink();
    }
  }
}
