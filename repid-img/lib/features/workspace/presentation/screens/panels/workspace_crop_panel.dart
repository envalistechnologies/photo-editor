import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../history/models/history_enums.dart';
import '../../../../history/models/history_item.dart';
import '../../../../history/services/history_service.dart';
import '../../../models/crop_state.dart';
import '../../../models/workspace_image.dart';
import '../../../models/pipeline_step.dart';
import '../../../providers/workspace_controller.dart';
import '../../../services/image_transform_service.dart';
import '../../../utils/crop_coordinate_helper.dart';
import '../../../../compress/models/selected_image.dart';

class WorkspaceCropPanel extends StatefulWidget {
  final WorkspaceController controller;
  final Rect cropNormalizedRect;
  final CropAspectRatio activeAspectRatio;
  final ValueChanged<CropAspectRatio> onAspectRatioChanged;
  final ValueChanged<Rect> onCropRectChanged;
  final VoidCallback onCancel;

  const WorkspaceCropPanel({
    super.key,
    required this.controller,
    required this.cropNormalizedRect,
    required this.activeAspectRatio,
    required this.onAspectRatioChanged,
    required this.onCropRectChanged,
    required this.onCancel,
  });

  @override
  State<WorkspaceCropPanel> createState() => _WorkspaceCropPanelState();
}

class _WorkspaceCropPanelState extends State<WorkspaceCropPanel> {
  void _applyCrop() async {
    final currentImage = widget.controller.currentImage;
    if (currentImage == null) return;

    widget.onCancel(); // Close crop overlay / panel

    widget.controller.updateImageState(
      currentImage.id,
      processingState: ProcessingState.processing,
    );

    final imageToProcess = SelectedImage(
      path: currentImage.displayPath,
      name: currentImage.sourceImage.name,
      sizeBytes: currentImage.displaySizeBytes,
      width: currentImage.sourceImage.width,
      height: currentImage.sourceImage.height,
    );

    try {
      final result = await ImageTransformService().cropImage(
        image: imageToProcess,
        normalizedRect: widget.cropNormalizedRect,
      );

      final label = widget.activeAspectRatio == CropAspectRatio.free
          ? 'Crop'
          : 'Crop (${widget.activeAspectRatio.title})';

      widget.controller.pushPipelineStep(
        currentImage.id,
        PipelineStep(
          id: const Uuid().v4(),
          label: label,
          outputPath: result.outputPath,
          width: result.width,
          height: result.height,
          sizeBytes: result.sizeBytes,
          timestamp: DateTime.now(),
        ),
      );

      // Record to SQLite History
      await HistoryService.saveSingleOrMultipleOperation(
        operationType: HistoryOperationType.crop,
        items: [
          HistoryItem(
            id: const Uuid().v4(),
            sessionId: '',
            sourceName: currentImage.sourceImage.name,
            sourcePath: currentImage.sourceImage.path,
            outputPath: result.outputPath,
            originalBytes: currentImage.sourceImage.sizeBytes,
            outputBytes: result.sizeBytes,
            originalWidth: currentImage.sourceImage.width,
            originalHeight: currentImage.sourceImage.height,
            outputWidth: result.width,
            outputHeight: result.height,
            status: HistoryItemStatus.success,
          ),
        ],
      );
    } catch (e) {
      widget.controller.updateImageState(
        currentImage.id,
        processingState: ProcessingState.error,
        errorMessage: e.toString(),
      );
    }
  }

  void _resetCrop() {
    widget.onAspectRatioChanged(CropAspectRatio.free);
    widget.onCropRectChanged(const Rect.fromLTWH(0.0, 0.0, 1.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentImage = widget.controller.currentImage;

    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        top: AppSpacing.s12,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Header with Reset button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Crop Image',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              TextButton.icon(
                onPressed: _resetCrop,
                icon: const Icon(Icons.refresh, size: 14),
                label: const Text('Reset', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Aspect Ratio Horizontal Chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: CropAspectRatio.values.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final ratio = CropAspectRatio.values[index];
                final isSelected = widget.activeAspectRatio == ratio;

                return ChoiceChip(
                  label: Text(
                    ratio.title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white70 : Colors.black87),
                    ),
                  ),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      widget.onAspectRatioChanged(ratio);
                      if (ratio.ratio != null && currentImage != null) {
                        final adjusted = CropCoordinateHelper.applyAspectRatio(
                          normalizedRect: widget.cropNormalizedRect,
                          targetRatio: ratio.ratio!,
                          imageWidth: currentImage.sourceImage.width,
                          imageHeight: currentImage.sourceImage.height,
                        );
                        widget.onCropRectChanged(adjusted);
                      }
                    }
                  },
                  selectedColor: AppColors.primary,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey.shade100,
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'Cancel',
                  onPressed: widget.onCancel,
                  variant: AppButtonVariant.secondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  text: 'Apply',
                  onPressed: _applyCrop,
                  variant: AppButtonVariant.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
