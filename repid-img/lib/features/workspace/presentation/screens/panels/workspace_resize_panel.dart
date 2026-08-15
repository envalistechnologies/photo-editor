import 'package:flutter/material.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import 'package:uuid/uuid.dart';
import '../../../../resize/models/resize_settings.dart';
import '../../../../resize/models/resize_mode.dart';
import '../../../../resize/services/image_resize_service.dart';
import '../../../../history/models/history_enums.dart';
import '../../../../history/models/history_item.dart';
import '../../../../history/services/history_service.dart';
import '../../../providers/workspace_controller.dart';
import '../../../models/workspace_image.dart';
import '../../../models/pipeline_step.dart';
import '../../../../compress/models/selected_image.dart';

class WorkspaceResizePanel extends StatefulWidget {
  final WorkspaceController controller;

  const WorkspaceResizePanel({super.key, required this.controller});

  @override
  State<WorkspaceResizePanel> createState() => _WorkspaceResizePanelState();
}

class _WorkspaceResizePanelState extends State<WorkspaceResizePanel> {
  ResizeSettings _settings = const ResizeSettings(
    mode: ResizeMode.percentage,
    percentage: 50,
  );
  bool _applyToAll = false;

  final List<int> _percentages = [25, 50, 75];

  void _startProcessing() async {
    Navigator.pop(context); // Close panel

    final imagesToProcess = _applyToAll
        ? widget.controller.images
        : [widget.controller.currentImage!];

    final List<HistoryItem> historyItems = [];
    final uuid = const Uuid();

    for (var image in imagesToProcess) {
      widget.controller.updateImageState(
        image.id,
        processingState: ProcessingState.processing,
      );

      try {
        final imageToProcess = SelectedImage(
          path: image.displayPath,
          name: image.sourceImage.name,
          sizeBytes: image.displaySizeBytes,
          width: image.sourceImage.width,
          height: image.sourceImage.height,
        );

        final result = await LocalImageResizeService().resizeImage(
          image: imageToProcess,
          settings: _settings,
        );

        widget.controller.pushPipelineStep(
          image.id,
          PipelineStep(
            id: uuid.v4(),
            label: 'Resize (${result.resizedWidth}x${result.resizedHeight})',
            outputPath: result.resizedPath,
            width: result.resizedWidth,
            height: result.resizedHeight,
            sizeBytes: result.resizedSizeBytes,
            timestamp: DateTime.now(),
          ),
        );

        historyItems.add(
          HistoryItem(
            id: uuid.v4(),
            sessionId: '',
            sourceName: image.sourceImage.name,
            sourcePath: image.sourceImage.path,
            outputPath: result.resizedPath,
            originalBytes: image.sourceImage.sizeBytes,
            outputBytes: result.resizedSizeBytes,
            originalWidth: result.originalWidth,
            originalHeight: result.originalHeight,
            outputWidth: result.resizedWidth,
            outputHeight: result.resizedHeight,
            status: HistoryItemStatus.success,
          ),
        );
      } catch (e) {
        widget.controller.updateImageState(
          image.id,
          processingState: ProcessingState.error,
          errorMessage: e.toString(),
        );

        historyItems.add(
          HistoryItem(
            id: uuid.v4(),
            sessionId: '',
            sourceName: image.sourceImage.name,
            sourcePath: image.sourceImage.path,
            outputPath: image.sourceImage.path,
            originalBytes: image.sourceImage.sizeBytes,
            outputBytes: image.sourceImage.sizeBytes,
            originalWidth: image.sourceImage.width,
            originalHeight: image.sourceImage.height,
            outputWidth: image.sourceImage.width,
            outputHeight: image.sourceImage.height,
            status: HistoryItemStatus.failed,
            errorMessage: e.toString(),
          ),
        );
      }
    }

    if (historyItems.isNotEmpty) {
      await HistoryService.saveSingleOrMultipleOperation(
        operationType: HistoryOperationType.resize,
        items: historyItems,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceElevatedDark : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s12,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.s16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Header
            Row(
              children: [
                const Icon(
                  Icons.aspect_ratio,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Resize Options',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),

            // Percentage Presets
            Text(
              'Target Percentage',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: _percentages.map((pct) {
                final isSelected =
                    _settings.mode == ResizeMode.percentage &&
                    _settings.percentage == pct;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: InkWell(
                      onTap: () => setState(
                        () => _settings = ResizeSettings(
                          mode: ResizeMode.percentage,
                          percentage: pct,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withValues(alpha: 0.15)
                              : (isDark
                                    ? Colors.white.withValues(alpha: 0.05)
                                    : Colors.grey.shade100),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : (isDark
                                      ? AppColors.borderDark
                                      : AppColors.borderLight),
                            width: isSelected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Text(
                          '$pct%',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isSelected
                                ? AppColors.primary
                                : (isDark
                                      ? AppColors.textPrimaryDark
                                      : AppColors.textPrimaryLight),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: AppSpacing.s16),

            // Scope Toggle
            if (widget.controller.images.length > 1)
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Apply to all ${widget.controller.images.length} images',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    Switch(
                      value: _applyToAll,
                      onChanged: (val) => setState(() => _applyToAll = val),
                      activeTrackColor: AppColors.primary,
                    ),
                  ],
                ),
              ),

            const SizedBox(height: AppSpacing.s20),

            AppButton(
              text: _applyToAll ? 'Resize All Images' : 'Resize Current Image',
              onPressed: _startProcessing,
            ),
            const SizedBox(height: AppSpacing.s8),
          ],
        ),
      ),
    );
  }
}
