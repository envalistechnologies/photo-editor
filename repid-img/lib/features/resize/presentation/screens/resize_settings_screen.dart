import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../compress/models/selected_image.dart';
import '../../models/resize_mode.dart';
import '../../models/resize_preset.dart';
import '../../models/resize_settings.dart';
import '../../../../core/batch/batch_item.dart';
import '../../../../core/batch/batch_processor.dart';
import '../../../../core/presentation/screens/batch_processing_screen.dart';
import '../../services/image_resize_service.dart';
import '../../models/resize_result_item.dart';
import '../../../history/models/history_enums.dart';
import '../../../history/services/history_service.dart';
import 'resize_result_screen.dart';

import '../../../settings/providers/settings_controller.dart';

class ResizeSettingsScreen extends StatefulWidget {
  final List<SelectedImage> images;
  final SettingsController settingsController;

  const ResizeSettingsScreen({
    super.key,
    required this.images,
    required this.settingsController,
  });

  @override
  State<ResizeSettingsScreen> createState() => _ResizeSettingsScreenState();
}

class _ResizeSettingsScreenState extends State<ResizeSettingsScreen> {
  ResizeMode _mode = ResizeMode.custom;
  bool _lockAspectRatio = true;
  int? _customWidth;
  int? _customHeight;
  int _percentage = 50;
  ResizePreset _selectedPreset = defaultResizePresets.first;

  late TextEditingController _widthController;
  late TextEditingController _heightController;
  late FocusNode _widthFocus;
  late FocusNode _heightFocus;

  @override
  void initState() {
    super.initState();
    final appSettings = widget.settingsController.settings;
    _lockAspectRatio = appSettings.maintainAspectRatio;
    // Set default preset if found
    try {
      _selectedPreset = defaultResizePresets.firstWhere(
        (p) => '${p.width}x${p.height}' == appSettings.defaultResizePreset,
      );
    } catch (e) {
      _selectedPreset = defaultResizePresets.first;
    }

    // Default to the dimensions of the first image
    final firstImage = widget.images.first;
    _customWidth = firstImage.width;
    _customHeight = firstImage.height;

    _widthController = TextEditingController(text: _customWidth?.toString());
    _heightController = TextEditingController(text: _customHeight?.toString());
    _widthFocus = FocusNode();
    _heightFocus = FocusNode();

    _widthController.addListener(_onWidthChanged);
    _heightController.addListener(_onHeightChanged);
  }

  @override
  void dispose() {
    _widthController.removeListener(_onWidthChanged);
    _heightController.removeListener(_onHeightChanged);
    _widthController.dispose();
    _heightController.dispose();
    _widthFocus.dispose();
    _heightFocus.dispose();
    super.dispose();
  }

  double get _aspectRatio {
    final firstImage = widget.images.first;
    if (firstImage.height == 0) return 1.0;
    return firstImage.width / firstImage.height;
  }

  void _onWidthChanged() {
    if (!_widthFocus.hasFocus) return; // Only update if user is typing
    final val = int.tryParse(_widthController.text);
    if (val != null && val > 0) {
      _customWidth = val;
      if (_lockAspectRatio) {
        final newHeight = (val / _aspectRatio).round();
        _customHeight = newHeight;
        if (!_heightFocus.hasFocus) {
          _heightController.text = newHeight.toString();
        }
      }
      setState(() {});
    } else {
      _customWidth = null;
      setState(() {});
    }
  }

  void _onHeightChanged() {
    if (!_heightFocus.hasFocus) return; // Only update if user is typing
    final val = int.tryParse(_heightController.text);
    if (val != null && val > 0) {
      _customHeight = val;
      if (_lockAspectRatio) {
        final newWidth = (val * _aspectRatio).round();
        _customWidth = newWidth;
        if (!_widthFocus.hasFocus) {
          _widthController.text = newWidth.toString();
        }
      }
      setState(() {});
    } else {
      _customHeight = null;
      setState(() {});
    }
  }

  void _startResizing() {
    // Validate
    if (_mode == ResizeMode.custom &&
        (_customWidth == null || _customHeight == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid dimensions')),
      );
      return;
    }

    final settings = ResizeSettings(
      mode: _mode,
      width: _mode == ResizeMode.custom
          ? _customWidth
          : (_mode == ResizeMode.preset ? _selectedPreset.width : null),
      height: _mode == ResizeMode.custom
          ? _customHeight
          : (_mode == ResizeMode.preset ? _selectedPreset.height : null),
      percentage: _mode == ResizeMode.percentage ? _percentage : null,
      lockAspectRatio: _lockAspectRatio,
    );

    final processor = BatchProcessor<ResizeResultItem>(
      items: widget.images
          .map((img) => BatchItem<ResizeResultItem>(source: img))
          .toList(),
      processor: (item, onProgress) async {
        return LocalImageResizeService().resizeImage(
          image: item.source,
          settings: settings,
          onProgress: onProgress,
        );
      },
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BatchProcessingScreen<ResizeResultItem>(
          processor: processor,
          title: 'Resizing Photos',
          onBatchComplete: (proc) async {
            if (widget.settingsController.settings.keepHistory) {
              await HistoryService.saveResizeBatch(
                proc,
                HistoryOperationType.resize,
              );
            }
          },
          onCompleteTarget: (context, proc) =>
              ResizeResultScreen(processor: proc),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppAppBar(
        title: 'Resize Settings',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.s20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildModeSelector(isDark),
                    const SizedBox(height: AppSpacing.s32),

                    if (_mode == ResizeMode.custom) ...[
                      const AppSectionHeader(title: 'Custom Dimensions'),
                      const SizedBox(height: AppSpacing.s16),
                      _buildCustomInputs(isDark),
                    ] else if (_mode == ResizeMode.percentage) ...[
                      const AppSectionHeader(title: 'Percentage'),
                      const SizedBox(height: AppSpacing.s16),
                      _buildPercentageSlider(isDark),
                    ] else if (_mode == ResizeMode.preset) ...[
                      const AppSectionHeader(title: 'Presets'),
                      const SizedBox(height: AppSpacing.s16),
                      _buildPresets(isDark),
                    ],

                    const SizedBox(height: AppSpacing.s32),
                    const AppSectionHeader(title: 'Output Preview'),
                    const SizedBox(height: AppSpacing.s16),
                    _buildOutputPreview(isDark),
                    const SizedBox(height: AppSpacing.s32),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s20),
              child: AppButton(
                text: 'Resize ${widget.images.length} Photos',
                onPressed: _startResizing,
                variant: AppButtonVariant.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelector(bool isDark) {
    return Row(
      children: [
        _buildModeTab('Custom', ResizeMode.custom, Icons.edit_outlined, isDark),
        const SizedBox(width: AppSpacing.s8),
        _buildModeTab(
          'Percentage',
          ResizeMode.percentage,
          Icons.percent,
          isDark,
        ),
        const SizedBox(width: AppSpacing.s8),
        _buildModeTab(
          'Preset',
          ResizeMode.preset,
          Icons.view_list_outlined,
          isDark,
        ),
      ],
    );
  }

  Widget _buildModeTab(
    String title,
    ResizeMode mode,
    IconData icon,
    bool isDark,
  ) {
    final isSelected = _mode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _mode = mode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary
                : (isDark
                      ? AppColors.surfaceElevatedDark
                      : AppColors.surfaceLight),
            borderRadius: AppRadius.medium,
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : (isDark ? AppColors.borderDark : AppColors.borderLight),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 20,
                color: isSelected
                    ? Colors.white
                    : (isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: AppTypography.caption.copyWith(
                  color: isSelected
                      ? Colors.white
                      : (isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomInputs(bool isDark) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Width', style: AppTypography.label),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _widthController,
                      focusNode: _widthFocus,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        suffixText: 'px',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s16),
              Icon(
                Icons.close,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Height', style: AppTypography.label),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _heightController,
                      focusNode: _heightFocus,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        suffixText: 'px',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        isDense: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    _lockAspectRatio ? Icons.link : Icons.link_off,
                    color: _lockAspectRatio
                        ? AppColors.primary
                        : AppColors.error,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Maintain aspect ratio',
                    style: AppTypography.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Switch(
                value: _lockAspectRatio,
                activeColor: AppColors.primary,
                onChanged: (val) {
                  setState(() {
                    _lockAspectRatio = val;
                    if (val && _customWidth != null) {
                      final newHeight = (_customWidth! / _aspectRatio).round();
                      _customHeight = newHeight;
                      _heightController.text = newHeight.toString();
                    }
                  });
                },
              ),
            ],
          ),
          if (!_lockAspectRatio) ...[
            const SizedBox(height: 8),
            Text(
              'Unlocking aspect ratio may distort or stretch your images.',
              style: AppTypography.caption.copyWith(color: AppColors.error),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPercentageSlider(bool isDark) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.s24,
        horizontal: AppSpacing.s16,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Small', style: AppTypography.label),
              Text(
                '$_percentage%',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              Text('Original', style: AppTypography.label),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Slider(
            value: _percentage.toDouble(),
            min: 10,
            max: 100,
            divisions: 90,
            activeColor: AppColors.primary,
            onChanged: (val) {
              setState(() => _percentage = val.toInt());
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            children: [25, 50, 75, 100].map((p) {
              return ChoiceChip(
                label: Text('$p%'),
                selected: _percentage == p,
                onSelected: (val) {
                  if (val) setState(() => _percentage = p);
                },
                selectedColor: AppColors.primary.withValues(alpha: 0.2),
                labelStyle: TextStyle(
                  color: _percentage == p ? AppColors.primary : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPresets(bool isDark) {
    return Column(
      children: defaultResizePresets.map((preset) {
        final isSelected = _selectedPreset == preset;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s12),
          child: AppCard(
            onTap: () => setState(() => _selectedPreset = preset),
            backgroundColor: isSelected
                ? (isDark
                      ? AppColors.surfaceElevatedDark
                      : AppColors.primaryLight.withValues(alpha: 0.3))
                : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
            border: isSelected
                ? Border.all(color: AppColors.primary, width: 2)
                : null,
            child: Row(
              children: [
                Radio<ResizePreset>(
                  value: preset,
                  groupValue: _selectedPreset,
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedPreset = val);
                  },
                  activeColor: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preset.name,
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${preset.width} × ${preset.height}',
                        style: AppTypography.caption.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOutputPreview(bool isDark) {
    final firstImg = widget.images.first;
    int outW = firstImg.width;
    int outH = firstImg.height;

    if (_mode == ResizeMode.custom) {
      outW = _customWidth ?? outW;
      outH = _customHeight ?? outH;
    } else if (_mode == ResizeMode.percentage) {
      outW = (outW * (_percentage / 100)).round();
      outH = (outH * (_percentage / 100)).round();
    } else if (_mode == ResizeMode.preset) {
      // Logic: apply preset. Maintain aspect ratio within the box.
      final presetRatio = _selectedPreset.width / _selectedPreset.height;
      if (_aspectRatio > presetRatio) {
        outW = _selectedPreset.width;
        outH = (outW / _aspectRatio).round();
      } else {
        outH = _selectedPreset.height;
        outW = (outH * _aspectRatio).round();
      }
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Original Dimensions:', style: AppTypography.bodyMedium),
              Text(
                '${firstImg.width} × ${firstImg.height}',
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Estimated Output:', style: AppTypography.bodyMedium),
              Text(
                '$outW × $outH',
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                  fontSize: 18,
                ),
              ),
            ],
          ),
          if (widget.images.length > 1) ...[
            const SizedBox(height: 8),
            Text(
              '(Preview for ${firstImg.name})',
              style: AppTypography.caption.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
