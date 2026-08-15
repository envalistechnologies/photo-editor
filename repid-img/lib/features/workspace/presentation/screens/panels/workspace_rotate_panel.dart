import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../history/models/history_enums.dart';
import '../../../../history/models/history_item.dart';
import '../../../../history/services/history_service.dart';
import '../../../models/workspace_image.dart';
import '../../../models/pipeline_step.dart';
import '../../../providers/workspace_controller.dart';
import '../../../services/image_transform_service.dart';
import '../../../../compress/models/selected_image.dart';

class WorkspaceRotatePanel extends StatefulWidget {
  final WorkspaceController controller;

  const WorkspaceRotatePanel({super.key, required this.controller});

  @override
  State<WorkspaceRotatePanel> createState() => _WorkspaceRotatePanelState();
}

class _WorkspaceRotatePanelState extends State<WorkspaceRotatePanel> {
  int _selectedAngle = 90; // 90, 180, 270

  void _applyRotate() async {
    Navigator.pop(context); // Close panel

    final currentImage = widget.controller.currentImage;
    if (currentImage == null) return;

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
      final result = await ImageTransformService().rotateImage(
        image: imageToProcess,
        angleDegrees: _selectedAngle,
      );

      widget.controller.pushPipelineStep(
        currentImage.id,
        PipelineStep(
          id: const Uuid().v4(),
          label: 'Rotate $_selectedAngle°',
          outputPath: result.outputPath,
          width: result.width,
          height: result.height,
          sizeBytes: result.sizeBytes,
          timestamp: DateTime.now(),
        ),
      );

      // Record to SQLite History
      await HistoryService.saveSingleOrMultipleOperation(
        operationType: HistoryOperationType.rotate,
        items: [
          HistoryItem(
            id: const Uuid().v4(),
            sessionId: '',
            sourceName: currentImage.sourceImage.name,
            sourcePath: currentImage.sourceImage.path,
            outputPath: result.outputPath,
            originalBytes: currentImage.sourceImage.sizeBytes,
            outputBytes: result.sizeBytes,
            originalWidth: result.width,
            originalHeight: result.height,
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

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rotate Image',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.textPrimaryDark
                      : AppColors.textPrimaryLight,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Angle Chips (90°, 180°, 270°)
          Row(
            children: [
              Expanded(
                child: _buildRotateTile(
                  label: '↻ 90°',
                  angle: 90,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildRotateTile(
                  label: '180°',
                  angle: 180,
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildRotateTile(
                  label: '↺ 90°',
                  angle: 270,
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: 'Cancel',
                  onPressed: () => Navigator.pop(context),
                  variant: AppButtonVariant.secondary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppButton(
                  text: 'Apply',
                  onPressed: _applyRotate,
                  variant: AppButtonVariant.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRotateTile({
    required String label,
    required int angle,
    required bool isDark,
  }) {
    final isSelected = _selectedAngle == angle;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedAngle = angle;
        });
      },
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.15)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.grey.shade100),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? Colors.white70 : Colors.black87),
            ),
          ),
        ),
      ),
    );
  }
}
