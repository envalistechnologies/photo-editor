import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../history/models/history_enums.dart';
import '../../../history/models/history_session.dart';
import '../../../history/models/history_item.dart';
import '../../../history/repositories/local_history_repository.dart';
import '../../services/pdf_generator_service.dart';
import 'image_to_pdf_screen.dart';
import 'package:uuid/uuid.dart';

class PdfResultScreen extends StatefulWidget {
  final PdfGenerationResult result;

  const PdfResultScreen({super.key, required this.result});

  @override
  State<PdfResultScreen> createState() => _PdfResultScreenState();
}

class _PdfResultScreenState extends State<PdfResultScreen> {
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    _saveToHistory();
  }

  Future<void> _saveToHistory() async {
    final sessionId = _uuid.v4();
    final session = HistorySession(
      id: sessionId,
      operationType: HistoryOperationType.imageToPdf,
      createdAt: DateTime.now(),
      itemCount: 1,
      successCount: 1,
      failedCount: 0,
      totalOriginalBytes:
          0, // Hard to calculate accurate original sizes without bringing them here
      totalOutputBytes: widget.result.sizeBytes,
      items: [
        HistoryItem(
          id: _uuid.v4(),
          sessionId: sessionId,
          sourceName: '${widget.result.pageCount} Pages',
          sourcePath: 'Multiple Images',
          outputPath: widget.result.path,
          originalBytes: 0,
          outputBytes: widget.result.sizeBytes,
          originalWidth: 0,
          originalHeight: 0,
          outputWidth: 0,
          outputHeight: 0,
          status: HistoryItemStatus.success,
        ),
      ],
    );
    await LocalHistoryRepository.instance.saveSession(session);
  }

  Future<void> _previewPdf() async {
    try {
      await OpenFilex.open(widget.result.path);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to open PDF: $e')));
      }
    }
  }

  Future<void> _savePdf() async {
    try {
      // Save to external storage or documents
      final directory = Platform.isAndroid
          ? await getExternalStorageDirectory()
          : await getApplicationDocumentsDirectory();

      if (directory != null) {
        // Create RepidImg directory if it doesn't exist
        final repidImgDir = Directory('${directory.path}/RepidImg');
        if (!await repidImgDir.exists()) {
          await repidImgDir.create(recursive: true);
        }

        final filename = widget.result.path.split('/').last;
        final newPath = '${repidImgDir.path}/$filename';

        await File(widget.result.path).copy(newPath);

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Saved to $newPath')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save PDF: $e')));
      }
    }
  }

  Future<void> _sharePdf() async {
    try {
      await Share.shareXFiles([
        XFile(widget.result.path),
      ], text: 'Generated with RepidImg');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to share PDF: $e')));
      }
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark
        ? AppColors.backgroundDark
        : AppColors.backgroundLight;
    final surfaceColor = isDark
        ? AppColors.surfaceDark
        : AppColors.surfaceLight;
    final textColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimaryLight;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: const AppAppBar(title: 'PDF Created', leading: SizedBox.shrink()),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s32),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: AppRadius.large,
                  border: Border.all(
                    color: isDark
                        ? AppColors.borderDark
                        : AppColors.borderLight,
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.success,
                      size: 64,
                    ),
                    const SizedBox(height: AppSpacing.s16),
                    Text(
                      'PDF Successfully Generated',
                      style: AppTypography.heading.copyWith(color: textColor),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.s24),
                    _buildSummaryRow(
                      'Pages',
                      '${widget.result.pageCount}',
                      textColor,
                    ),
                    _buildSummaryRow(
                      'File size',
                      _formatBytes(widget.result.sizeBytes),
                      textColor,
                    ),
                    _buildSummaryRow(
                      'Page size',
                      widget.result.settings.pageSizeName,
                      textColor,
                    ),
                    _buildSummaryRow(
                      'Orientation',
                      widget.result.settings.orientationName,
                      textColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s32),
              AppButton(
                text: 'Preview PDF',
                icon: Icons.visibility_outlined,
                onPressed: _previewPdf,
              ),
              const SizedBox(height: AppSpacing.s16),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'Save',
                      icon: Icons.save_outlined,
                      variant: AppButtonVariant.secondary,
                      onPressed: _savePdf,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s16),
                  Expanded(
                    child: AppButton(
                      text: 'Share',
                      icon: Icons.share_outlined,
                      variant: AppButtonVariant.secondary,
                      onPressed: _sharePdf,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const ImageToPdfScreen()),
                  );
                },
                child: const Text('Create Another PDF'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, Color textColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodyMedium),
          Text(
            value,
            style: AppTypography.bodyMedium.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
