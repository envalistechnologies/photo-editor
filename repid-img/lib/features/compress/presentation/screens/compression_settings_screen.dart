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
import '../../../compress/models/compression_settings.dart';
import '../../../../core/batch/batch_item.dart';
import '../../../../core/batch/batch_processor.dart';
import '../../../../core/presentation/screens/batch_processing_screen.dart';
import '../../../compress/services/compression_service.dart';
import '../../../compress/services/local_compression_service.dart';
import '../../../history/models/history_enums.dart';
import '../../../history/services/history_service.dart';
import 'result_screen.dart';

import '../../../settings/providers/settings_controller.dart';

class CompressionSettingsScreen extends StatefulWidget {
  final List<SelectedImage> images;
  final SettingsController settingsController;

  const CompressionSettingsScreen({
    super.key,
    required this.images,
    required this.settingsController,
  });

  @override
  State<CompressionSettingsScreen> createState() =>
      _CompressionSettingsScreenState();
}

class _CompressionSettingsScreenState extends State<CompressionSettingsScreen> {
  late CompressionSettings _settings;
  late TextEditingController _targetSizeController;
  String _sizeUnit = 'KB';

  @override
  void initState() {
    super.initState();
    final appSettings = widget.settingsController.settings;
    _settings = CompressionSettings(
      mode: appSettings.defaultCompressionMode,
      preset: appSettings.defaultCompressionPreset,
      targetSizeKb: appSettings.defaultTargetSizeKb,
      format: appSettings.defaultOutputFormat,
    );

    _targetSizeController = TextEditingController(
      text: _settings.targetSizeKb?.toString() ?? '',
    );
    _targetSizeController.addListener(_onCustomTargetSizeChanged);
  }

  @override
  void dispose() {
    _targetSizeController.removeListener(_onCustomTargetSizeChanged);
    _targetSizeController.dispose();
    super.dispose();
  }

  void _onCustomTargetSizeChanged() {
    final text = _targetSizeController.text;
    if (text.isEmpty) {
      setState(() => _settings = _settings.copyWith(clearTargetSize: true));
      return;
    }
    final val = double.tryParse(text);
    if (val != null && val > 0) {
      int kb = _sizeUnit == 'MB' ? (val * 1024).round() : val.round();
      setState(() => _settings = _settings.copyWith(targetSizeKb: kb));
    }
  }

  void _startCompression() {
    // Validation
    if (_settings.mode == CompressionMode.targetSize &&
        (_settings.targetSizeKb == null || _settings.targetSizeKb! <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid target size.')),
      );
      return;
    }

    final processor = BatchProcessor<CompressionResult>(
      items: widget.images
          .map((img) => BatchItem<CompressionResult>(source: img))
          .toList(),
      processor: (item, onProgress) async {
        return LocalCompressionService().compressImage(
          image: item.source,
          settings: _settings,
          onProgress: onProgress,
        );
      },
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => BatchProcessingScreen<CompressionResult>(
          processor: processor,
          title: 'Compressing Photos',
          onBatchComplete: (proc) async {
            if (widget.settingsController.settings.keepHistory) {
              final opType = _settings.mode == CompressionMode.targetSize
                  ? HistoryOperationType.targetSize
                  : HistoryOperationType.compress;
              await HistoryService.saveCompressionBatch(proc, opType);
            }
          },
          onCompleteTarget: (context, proc) => ResultScreen(processor: proc),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppAppBar(
        title: 'Compression Settings',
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
                    const AppSectionHeader(title: 'Compression Mode'),
                    const SizedBox(height: AppSpacing.s16),
                    _buildModeSelector(isDark),
                    const SizedBox(height: AppSpacing.s32),
                    if (_settings.mode == CompressionMode.quality) ...[
                      const AppSectionHeader(title: 'Quality Preset'),
                      const SizedBox(height: AppSpacing.s16),
                      _buildPresetsList(isDark),
                      if (_settings.preset == CompressionPreset.custom) ...[
                        const SizedBox(height: AppSpacing.s32),
                        const AppSectionHeader(title: 'Custom Quality'),
                        const SizedBox(height: AppSpacing.s16),
                        _buildCustomQualitySlider(isDark),
                      ],
                    ] else ...[
                      const AppSectionHeader(title: 'Target Size'),
                      const SizedBox(height: AppSpacing.s16),
                      _buildTargetSizeSection(isDark),
                      const SizedBox(height: AppSpacing.s16),
                      Text(
                        'The app will dynamically search for the best quality to reach this size. It acts as a maximum allowed size.',
                        style: AppTypography.caption.copyWith(
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s32),
                    const AppSectionHeader(title: 'Output Format'),
                    const SizedBox(height: AppSpacing.s16),
                    _buildFormatSelector(isDark),
                    if (_settings.mode == CompressionMode.targetSize &&
                        _settings.format == CompressionFormat.png) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Note: PNG is lossless. Target size may be difficult to reach. Try WebP or JPG for better results.',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.s32),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s20),
              child: AppButton(
                text: _settings.mode == CompressionMode.targetSize
                    ? 'Compress to Target Size'
                    : 'Compress ${_widgetImagesCountText()}',
                onPressed: _startCompression,
                variant: AppButtonVariant.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _widgetImagesCountText() {
    return '${widget.images.length} Photo${widget.images.length > 1 ? 's' : ''}';
  }

  Widget _buildModeSelector(bool isDark) {
    return Row(
      children: [
        _buildModeTab(
          'Quality',
          CompressionMode.quality,
          Icons.high_quality,
          isDark,
        ),
        const SizedBox(width: AppSpacing.s8),
        _buildModeTab(
          'Target Size',
          CompressionMode.targetSize,
          Icons.compress,
          isDark,
        ),
      ],
    );
  }

  Widget _buildModeTab(
    String title,
    CompressionMode mode,
    IconData icon,
    bool isDark,
  ) {
    final isSelected = _settings.mode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _settings = _settings.copyWith(mode: mode)),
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

  Widget _buildTargetSizeSection(bool isDark) {
    final sizes = [100, 250, 500, 1024, 2048];
    final sizeLabels = ['100 KB', '250 KB', '500 KB', '1 MB', '2 MB'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: _targetSizeController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  hintText: 'Target Size',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _sizeUnit,
                    isExpanded: true,
                    items: ['KB', 'MB'].map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _sizeUnit = val;
                          _onCustomTargetSizeChanged();
                        });
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        Text('Quick options:', style: AppTypography.label),
        const SizedBox(height: AppSpacing.s8),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: List.generate(sizes.length, (index) {
            final kb = sizes[index];
            final isSelected = _settings.targetSizeKb == kb;
            return ChoiceChip(
              label: Text(sizeLabels[index]),
              selected: isSelected,
              onSelected: (val) {
                if (val) {
                  setState(() {
                    _settings = _settings.copyWith(targetSizeKb: kb);
                    _sizeUnit = kb >= 1024 ? 'MB' : 'KB';
                    final displayVal = kb >= 1024 ? (kb / 1024) : kb;
                    // Format to remove trailing .0
                    _targetSizeController.text = displayVal
                        .toString()
                        .replaceAll(RegExp(r'\.0$'), '');
                  });
                }
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.primary
                    : (isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildPresetsList(bool isDark) {
    return Column(
      children: CompressionPreset.values.map((preset) {
        final isSelected = _settings.preset == preset;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s12),
          child: AppCard(
            onTap: () {
              setState(() {
                _settings = _settings.copyWith(preset: preset);
              });
            },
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
                Radio<CompressionPreset>(
                  value: preset,
                  groupValue: _settings.preset,
                  onChanged: (val) {
                    if (val != null) {
                      setState(
                        () => _settings = _settings.copyWith(preset: val),
                      );
                    }
                  },
                  activeColor: AppColors.primary,
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(preset.title, style: AppTypography.bodyMedium),
                      const SizedBox(height: 2),
                      Text(
                        preset.description,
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

  Widget _buildCustomQualitySlider(bool isDark) {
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
              Text('Low', style: AppTypography.label),
              Text(
                'Quality: ${_settings.customQuality}%',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
              Text('High', style: AppTypography.label),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Slider(
            value: _settings.customQuality.toDouble(),
            min: 10,
            max: 100,
            divisions: 90,
            activeColor: AppColors.primary,
            onChanged: (val) {
              setState(
                () =>
                    _settings = _settings.copyWith(customQuality: val.toInt()),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFormatSelector(bool isDark) {
    return Row(
      children: CompressionFormat.values.map((format) {
        final isSelected = _settings.format == format;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: format != CompressionFormat.values.last
                  ? AppSpacing.s12
                  : 0,
            ),
            child: GestureDetector(
              onTap: () => setState(
                () => _settings = _settings.copyWith(format: format),
              ),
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
                        : (isDark
                              ? AppColors.borderDark
                              : AppColors.borderLight),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  format.title,
                  style: AppTypography.bodyMedium.copyWith(
                    color: isSelected
                        ? Colors.white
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
    );
  }
}
