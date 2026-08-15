import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/presentation/screens/comparison_screen.dart';
import '../../../../core/presentation/screens/batch_result_screen.dart';
import '../../../../core/batch/batch_processor.dart';
import '../../../../core/batch/batch_item.dart';
import '../../models/resize_result_item.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

class ResizeResultScreen extends StatelessWidget {
  final BatchProcessor<ResizeResultItem> processor;

  const ResizeResultScreen({super.key, required this.processor});

  List<ResizeResultItem> get results => processor.items
      .where((i) => i.status == BatchItemStatus.completed)
      .map((i) => i.result!)
      .toList();

  int get _totalOriginalBytes =>
      results.fold(0, (sum, res) => sum + res.originalSizeBytes);
  int get _totalResizedBytes =>
      results.fold(0, (sum, res) => sum + res.resizedSizeBytes);

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _savePhotos(
    BuildContext context,
    List<ResizeResultItem> successfulResults,
  ) async {
    bool hasError = false;
    try {
      final hasAccess = await Gal.requestAccess();
      if (hasAccess) {
        for (var result in successfulResults) {
          await Gal.putImage(result.resizedPath);
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved to gallery successfully!')),
          );
        }
      } else {
        hasError = true;
      }
    } catch (e) {
      hasError = true;
    }

    if (hasError && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Failed to save to gallery. Permission denied or error occurred.',
          ),
        ),
      );
    }
  }

  void _sharePhotos(List<ResizeResultItem> successfulResults) {
    if (successfulResults.isEmpty) return;

    final xFiles = successfulResults.map((r) => XFile(r.resizedPath)).toList();
    SharePlus.instance.share(
      ShareParams(files: xFiles, text: 'Check out these resized photos!'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BatchResultScreen<ResizeResultItem>(
      processor: processor,
      title: 'Resize Complete',
      summaryCardBuilder: (context) => _buildDimensionsCard(isDark),
      resultItemBuilder: (context, item) =>
          _buildResultItem(context, item.result!, isDark),
      onSaveAll: (successfulResults) => _savePhotos(context, successfulResults),
      onShareMultiple: _sharePhotos,
    );
  }

  Widget _buildDimensionsCard(bool isDark) {
    if (results.isEmpty) return const SizedBox.shrink();

    final first = results.first;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s24),
      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      child: Column(
        children: [
          Text(
            'New Dimensions',
            style: AppTypography.title.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            '${first.resizedWidth} × ${first.resizedHeight}',
            style: AppTypography.display.copyWith(color: AppColors.primary),
          ),
          if (results.length > 1) ...[
            const SizedBox(height: AppSpacing.s4),
            Text(
              '(For ${first.originalPath.split('/').last})',
              style: AppTypography.caption.copyWith(color: AppColors.primary),
            ),
          ],
          const SizedBox(height: AppSpacing.s24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatColumn(
                'Original Size',
                _formatBytes(_totalOriginalBytes),
                isDark,
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
              _buildStatColumn(
                'New Size',
                _formatBytes(_totalResizedBytes),
                isDark,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, bool isDark) {
    return Column(
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
        ),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.bodyMedium),
      ],
    );
  }

  Widget _buildResultItem(
    BuildContext context,
    ResizeResultItem result,
    bool isDark,
  ) {
    final filename = result.originalPath.split('/').last;

    return AppCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ComparisonScreen(
              originalFile: File(result.originalPath),
              processedFile: File(result.resizedPath),
              title: filename,
              originalBytes: result.originalSizeBytes,
              processedBytes: result.resizedSizeBytes,
              onSave: () async {
                await _saveSinglePhoto(context, result);
              },
              onShare: () {
                _shareSinglePhoto(result);
              },
            ),
          ),
        );
      },
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Row(
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              File(result.resizedPath),
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              cacheWidth: 180,
            ),
          ),
          const SizedBox(width: AppSpacing.s16),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  filename,
                  style: AppTypography.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${result.originalWidth}×${result.originalHeight} → ${result.resizedWidth}×${result.resizedHeight}',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      _formatBytes(result.originalSizeBytes),
                      style: AppTypography.caption.copyWith(
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        Icons.arrow_forward,
                        size: 12,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      _formatBytes(result.resizedSizeBytes),
                      style: AppTypography.caption.copyWith(
                        color:
                            result.resizedSizeBytes <= result.originalSizeBytes
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Arrow
          Icon(
            Icons.chevron_right,
            color: isDark ? Colors.white30 : Colors.black26,
          ),
        ],
      ),
    );
  }

  Future<void> _saveSinglePhoto(
    BuildContext context,
    ResizeResultItem result,
  ) async {
    try {
      final hasAccess = await Gal.requestAccess();
      if (hasAccess) {
        await Gal.putImage(result.resizedPath);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved to gallery successfully!')),
          );
        }
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Failed to save photo.')));
      }
    }
  }

  void _shareSinglePhoto(ResizeResultItem result) {
    SharePlus.instance.share(
      ShareParams(
        files: [XFile(result.resizedPath)],
        text: 'Check out this resized photo!',
      ),
    );
  }
}
