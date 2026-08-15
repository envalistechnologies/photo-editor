import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../compress/models/compression_settings.dart';
import '../../../../history/models/history_enums.dart';
import '../../../../history/models/history_item.dart';
import '../../../../history/services/history_service.dart';
import '../../../models/background_removal_result.dart';
import '../../../models/workspace_image.dart';
import '../../../models/pipeline_step.dart';
import '../../../providers/workspace_controller.dart';
import '../../../services/background_removal_service.dart';
import '../../../../compress/models/selected_image.dart';

class WorkspaceBgRemovalPanel extends StatefulWidget {
  final WorkspaceController controller;

  const WorkspaceBgRemovalPanel({super.key, required this.controller});

  @override
  State<WorkspaceBgRemovalPanel> createState() =>
      _WorkspaceBgRemovalPanelState();
}

class _WorkspaceBgRemovalPanelState extends State<WorkspaceBgRemovalPanel> {
  BackgroundColorOption _bgOption = BackgroundColorOption.transparent;
  Color _customColor = const Color(0xFF3B82F6);
  CompressionFormat _format = CompressionFormat.png;

  void _startProcessing() async {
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
      final result = await BackgroundRemovalService().removeBackground(
        image: imageToProcess,
        bgOption: _bgOption,
        customColor: _bgOption == BackgroundColorOption.custom
            ? _customColor
            : null,
        format: _format,
      );

      widget.controller.pushPipelineStep(
        currentImage.id,
        PipelineStep(
          id: const Uuid().v4(),
          label: 'Remove BG (${_bgOption.title})',
          outputPath: result.outputPath,
          width: result.width,
          height: result.height,
          sizeBytes: result.sizeBytes,
          timestamp: DateTime.now(),
        ),
      );

      // Record to local SQLite history
      await HistoryService.saveSingleOrMultipleOperation(
        operationType: HistoryOperationType.backgroundRemoval,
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

  void _pickCustomColor(bool isDark) async {
    final colors = [
      const Color(0xFF3B82F6), // Blue
      const Color(0xFF10B981), // Emerald
      const Color(0xFFF59E0B), // Amber
      const Color(0xFFEF4444), // Red
      const Color(0xFF8B5CF6), // Purple
      const Color(0xFFEC4899), // Pink
      const Color(0xFF64748B), // Slate
      const Color(0xFF0F172A), // Dark Slate
    ];

    if (!mounted) return;

    final chosen = await showDialog<Color>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Select Background Color',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
        content: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: colors.map((c) {
            return GestureDetector(
              onTap: () => Navigator.pop(ctx, c),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: c,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _customColor == c
                        ? AppColors.primary
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );

    if (chosen != null) {
      setState(() {
        _customColor = chosen;
        _bgOption = BackgroundColorOption.custom;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTransparent = _bgOption == BackgroundColorOption.transparent;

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
                  Icons.person_remove_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Background Removal',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 1),
                      Text(
                        'Isolate subject & customize background',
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

            // Background Option Swatches
            _buildSectionLabel('Background Choice', isDark),
            const SizedBox(height: 8),
            Row(
              children: BackgroundColorOption.values.map((opt) {
                final isSelected = _bgOption == opt;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: InkWell(
                      onTap: () {
                        if (opt == BackgroundColorOption.custom) {
                          _pickCustomColor(isDark);
                        } else {
                          setState(() {
                            _bgOption = opt;
                            if (opt == BackgroundColorOption.transparent) {
                              _format = CompressionFormat.png;
                            }
                          });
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
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildOptionIcon(opt, isDark),
                            const SizedBox(height: 4),
                            Text(
                              opt.title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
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
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: AppSpacing.s16),

            // Format Selection Group
            _buildSectionLabel('Output Format', isDark),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildFormatChip(
                    label: 'PNG (Transparent / Quality)',
                    format: CompressionFormat.png,
                    enabled: true,
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildFormatChip(
                    label: 'JPG (Solid BG Only)',
                    format: CompressionFormat.jpg,
                    enabled: !isTransparent,
                    isDark: isDark,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.s20),

            AppButton(text: 'Remove Background', onPressed: _startProcessing),
            const SizedBox(height: AppSpacing.s8),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionIcon(BackgroundColorOption opt, bool isDark) {
    switch (opt) {
      case BackgroundColorOption.transparent:
        return const Icon(Icons.grid_on, size: 16, color: AppColors.primary);
      case BackgroundColorOption.white:
        return Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 2)],
          ),
        );
      case BackgroundColorOption.black:
        return Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(
            color: Colors.black,
            shape: BoxShape.circle,
          ),
        );
      case BackgroundColorOption.custom:
        return Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: _customColor,
            shape: BoxShape.circle,
          ),
        );
    }
  }

  Widget _buildFormatChip({
    required String label,
    required CompressionFormat format,
    required bool enabled,
    required bool isDark,
  }) {
    final isSelected = _format == format && enabled;

    return InkWell(
      onTap: enabled ? () => setState(() => _format = format) : null,
      borderRadius: BorderRadius.circular(10),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.4,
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
                  : (isDark ? AppColors.borderDark : AppColors.borderLight),
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected
                  ? AppColors.primary
                  : (isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: isDark
            ? AppColors.textSecondaryDark
            : AppColors.textSecondaryLight,
        letterSpacing: 0.5,
      ),
    );
  }
}
