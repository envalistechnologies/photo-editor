import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../history/models/history_enums.dart';
import '../../../../history/models/history_item.dart';
import '../../../../history/services/history_service.dart';
import '../../../models/privacy_region.dart';
import '../../../models/workspace_image.dart';
import '../../../models/pipeline_step.dart';
import '../../../providers/workspace_controller.dart';
import '../../../services/blur_service.dart';
import '../../../../compress/models/selected_image.dart';

enum BlurMode {
  wholeImage('Whole Image'),
  privacy('Privacy Blur');

  final String title;
  const BlurMode(this.title);
}

class WorkspaceBlurPanel extends StatefulWidget {
  final WorkspaceController controller;
  final List<PrivacyRegion> privacyRegions;
  final String? activeRegionId;
  final bool isDrawingMode;
  final ValueChanged<List<PrivacyRegion>> onRegionsChanged;
  final ValueChanged<String?> onActiveRegionSelected;
  final ValueChanged<bool> onDrawingModeChanged;

  const WorkspaceBlurPanel({
    super.key,
    required this.controller,
    required this.privacyRegions,
    required this.activeRegionId,
    required this.isDrawingMode,
    required this.onRegionsChanged,
    required this.onActiveRegionSelected,
    required this.onDrawingModeChanged,
  });

  @override
  State<WorkspaceBlurPanel> createState() => _WorkspaceBlurPanelState();
}

class _WorkspaceBlurPanelState extends State<WorkspaceBlurPanel> {
  BlurMode _mode = BlurMode.wholeImage;
  int _wholeStrength = 50;
  int _privacyStrength = 75;
  bool _applyToAll = false;

  void _startProcessing() async {
    Navigator.pop(context); // Close panel

    final currentImage = widget.controller.currentImage;
    if (currentImage == null) return;

    if (_mode == BlurMode.wholeImage) {
      final imagesToProcess = _applyToAll
          ? widget.controller.images
          : [currentImage];

      final List<HistoryItem> historyItems = [];
      final uuid = const Uuid();

      for (var img in imagesToProcess) {
        widget.controller.updateImageState(
          img.id,
          processingState: ProcessingState.processing,
        );

        final imageToProcess = SelectedImage(
          path: img.displayPath,
          name: img.sourceImage.name,
          sizeBytes: img.displaySizeBytes,
          width: img.sourceImage.width,
          height: img.sourceImage.height,
        );

        try {
          final result = await BlurService().applyWholeImageBlur(
            image: imageToProcess,
            strength: _wholeStrength,
          );

          widget.controller.pushPipelineStep(
            img.id,
            PipelineStep(
              id: uuid.v4(),
              label: 'Blur ($_wholeStrength%)',
              outputPath: result.outputPath,
              width: result.width,
              height: result.height,
              sizeBytes: result.sizeBytes,
              timestamp: DateTime.now(),
            ),
          );

          historyItems.add(
            HistoryItem(
              id: uuid.v4(),
              sessionId: '',
              sourceName: img.sourceImage.name,
              sourcePath: img.sourceImage.path,
              outputPath: result.outputPath,
              originalBytes: img.sourceImage.sizeBytes,
              outputBytes: result.sizeBytes,
              originalWidth: result.width,
              originalHeight: result.height,
              outputWidth: result.width,
              outputHeight: result.height,
              status: HistoryItemStatus.success,
            ),
          );
        } catch (e) {
          widget.controller.updateImageState(
            img.id,
            processingState: ProcessingState.error,
            errorMessage: e.toString(),
          );
        }
      }

      if (historyItems.isNotEmpty) {
        await HistoryService.saveSingleOrMultipleOperation(
          operationType: HistoryOperationType.blur,
          items: historyItems,
        );
      }
    } else {
      // Privacy Blur
      if (widget.privacyRegions.isEmpty) return;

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
        final result = await BlurService().applyPrivacyBlur(
          image: imageToProcess,
          regions: widget.privacyRegions,
          defaultStrength: _privacyStrength,
        );

        widget.controller.pushPipelineStep(
          currentImage.id,
          PipelineStep(
            id: const Uuid().v4(),
            label: 'Privacy Blur (${widget.privacyRegions.length} regions)',
            outputPath: result.outputPath,
            width: result.width,
            height: result.height,
            sizeBytes: result.sizeBytes,
            timestamp: DateTime.now(),
          ),
        );

        await HistoryService.saveSingleOrMultipleOperation(
          operationType: HistoryOperationType.blur,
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
                const Icon(Icons.blur_on, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Blur Tool',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 1),
                      Text(
                        'Apply whole image blur or privacy region blur',
                        style: TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                if (widget.controller.images.length > 1)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${widget.controller.currentIndex + 1} / ${widget.controller.images.length}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s16),

            // Mode Segmented Selector
            Row(
              children: BlurMode.values.map((m) {
                final isSelected = _mode == m;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: InkWell(
                      onTap: () {
                        setState(() => _mode = m);
                        if (m == BlurMode.privacy) {
                          widget.onDrawingModeChanged(true);
                        } else {
                          widget.onDrawingModeChanged(false);
                        }
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(vertical: 8),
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
                          m.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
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

            if (_mode == BlurMode.wholeImage) ...[
              // Whole Image Settings
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Blur Strength',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  Text(
                    '$_wholeStrength%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _wholeStrength.toDouble(),
                min: 1,
                max: 100,
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _wholeStrength = v.round()),
              ),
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
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Apply to all ${widget.controller.images.length} images',
                        style: TextStyle(
                          fontSize: 12,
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
            ] else ...[
              // Privacy Blur Settings
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.privacyRegions.isEmpty
                            ? 'Touch & drag on photo to draw blur area'
                            : '${widget.privacyRegions.length} privacy area(s) selected',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          widget.onDrawingModeChanged(!widget.isDrawingMode),
                      icon: Icon(
                        widget.isDrawingMode
                            ? Icons.crop_square
                            : Icons.pan_tool,
                        size: 14,
                      ),
                      label: Text(
                        widget.isDrawingMode ? 'Draw Mode' : 'Pan Mode',
                        style: const TextStyle(fontSize: 11),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (widget.privacyRegions.isNotEmpty)
                    TextButton.icon(
                      onPressed: () {
                        widget.onRegionsChanged([]);
                        widget.onActiveRegionSelected(null);
                      },
                      icon: const Icon(
                        Icons.delete_outline,
                        size: 14,
                        color: AppColors.error,
                      ),
                      label: const Text(
                        'Clear All',
                        style: TextStyle(fontSize: 11, color: AppColors.error),
                      ),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Privacy Blur Intensity',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.textSecondaryDark
                          : AppColors.textSecondaryLight,
                    ),
                  ),
                  Text(
                    '$_privacyStrength%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _privacyStrength.toDouble(),
                min: 10,
                max: 100,
                activeColor: AppColors.primary,
                onChanged: (v) => setState(() => _privacyStrength = v.round()),
              ),
            ],

            const SizedBox(height: AppSpacing.s16),

            AppButton(
              text: _mode == BlurMode.wholeImage
                  ? (_applyToAll ? 'Blur All Images' : 'Apply Whole Blur')
                  : 'Apply Privacy Blur (${widget.privacyRegions.length})',
              onPressed:
                  (_mode == BlurMode.privacy && widget.privacyRegions.isEmpty)
                  ? null
                  : _startProcessing,
            ),
            const SizedBox(height: AppSpacing.s8),
          ],
        ),
      ),
    );
  }
}
