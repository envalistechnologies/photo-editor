import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../models/pdf_settings.dart';

class PdfSettingsBottomSheet extends StatefulWidget {
  final PdfSettings initialSettings;
  final ValueChanged<PdfSettings> onSettingsChanged;

  const PdfSettingsBottomSheet({
    super.key,
    required this.initialSettings,
    required this.onSettingsChanged,
  });

  @override
  State<PdfSettingsBottomSheet> createState() => _PdfSettingsBottomSheetState();
}

class _PdfSettingsBottomSheetState extends State<PdfSettingsBottomSheet> {
  late PdfSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = widget.initialSettings;
  }

  void _updateSettings(PdfSettings newSettings) {
    setState(() {
      _settings = newSettings;
    });
    widget.onSettingsChanged(_settings);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark
        ? AppColors.surfaceElevatedDark
        : AppColors.surfaceElevatedLight;
    final textColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;
    final dividerColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Container(
      padding: const EdgeInsets.only(top: AppSpacing.s8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              child: Text(
                'PDF Settings',
                style: AppTypography.heading.copyWith(color: textColor),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            Divider(height: 1, color: dividerColor),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
                children: [
                  _buildDropdownRow(
                    title: 'Page Size',
                    value: _settings.pageSize,
                    items: PageSize.values
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(_getNameForPageSize(e)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        _updateSettings(_settings.copyWith(pageSize: val)),
                  ),
                  _buildDropdownRow(
                    title: 'Orientation',
                    value: _settings.orientation,
                    items: PageOrientation.values
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(_getNameForOrientation(e)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        _updateSettings(_settings.copyWith(orientation: val)),
                  ),
                  _buildDropdownRow(
                    title: 'Margins',
                    value: _settings.margin,
                    items: PageMargin.values
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(_getNameForMargin(e)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        _updateSettings(_settings.copyWith(margin: val)),
                  ),
                  _buildDropdownRow(
                    title: 'Image Fit',
                    value: _settings.imageFit,
                    items: ImageFit.values
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(_getNameForFit(e)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        _updateSettings(_settings.copyWith(imageFit: val)),
                  ),
                  _buildDropdownRow(
                    title: 'Background',
                    value: _settings.background,
                    items: PageBackground.values
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(_getNameForBackground(e)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        _updateSettings(_settings.copyWith(background: val)),
                  ),
                  _buildDropdownRow(
                    title: 'Quality',
                    value: _settings.quality,
                    items: PdfQuality.values
                        .map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(_getNameForQuality(e)),
                          ),
                        )
                        .toList(),
                    onChanged: (val) =>
                        _updateSettings(_settings.copyWith(quality: val)),
                  ),
                  SwitchListTile(
                    title: const Text('Show Page Numbers'),
                    value: _settings.showPageNumbers,
                    onChanged: (val) => _updateSettings(
                      _settings.copyWith(showPageNumbers: val),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownRow<T>({
    required String title,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s8,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTypography.bodyMedium),
          DropdownButton<T>(
            value: value,
            items: items,
            onChanged: onChanged,
            underline: const SizedBox(),
            alignment: Alignment.centerRight,
          ),
        ],
      ),
    );
  }

  String _getNameForPageSize(PageSize size) {
    switch (size) {
      case PageSize.a4:
        return 'A4';
      case PageSize.letter:
        return 'Letter';
      case PageSize.a5:
        return 'A5';
      case PageSize.original:
        return 'Original Image Size';
    }
  }

  String _getNameForOrientation(PageOrientation orientation) {
    switch (orientation) {
      case PageOrientation.portrait:
        return 'Portrait';
      case PageOrientation.landscape:
        return 'Landscape';
      case PageOrientation.auto:
        return 'Auto';
    }
  }

  String _getNameForMargin(PageMargin margin) {
    switch (margin) {
      case PageMargin.none:
        return 'None';
      case PageMargin.small:
        return 'Small';
      case PageMargin.medium:
        return 'Medium';
      case PageMargin.large:
        return 'Large';
    }
    return '';
  }

  String _getNameForFit(ImageFit fit) {
    switch (fit) {
      case ImageFit.fit:
        return 'Fit';
      case ImageFit.fill:
        return 'Fill';
    }
    return '';
  }

  String _getNameForBackground(PageBackground bg) {
    switch (bg) {
      case PageBackground.white:
        return 'White';
      case PageBackground.black:
        return 'Black';
    }
    return '';
  }

  String _getNameForQuality(PdfQuality quality) {
    switch (quality) {
      case PdfQuality.high:
        return 'High';
      case PdfQuality.balanced:
        return 'Balanced';
      case PdfQuality.smallFile:
        return 'Small File';
    }
    return '';
  }
}
