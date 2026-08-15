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
import '../../../compress/services/compression_service.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';

class ResultScreen extends StatelessWidget {
  final BatchProcessor<CompressionResult> processor;

  const ResultScreen({super.key, required this.processor});

  List<CompressionResult> get results => processor.items
      .where((i) => i.status == BatchItemStatus.completed)
      .map((i) => i.result!)
      .toList();

  int get _totalOriginalBytes =>
      results.fold(0, (sum, res) => sum + res.original.sizeBytes);
  int get _totalCompressedBytes =>
      results.fold(0, (sum, res) => sum + res.compressedSizeBytes);
  int get _totalSavedBytes => _totalOriginalBytes - _totalCompressedBytes;

  double get _totalSavedPercentage {
    if (_totalOriginalBytes == 0) return 0.0;
    return (_totalSavedBytes / _totalOriginalBytes) * 100;
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _savePhotos(
    BuildContext context,
    List<CompressionResult> successfulResults,
  ) async {
    bool hasError = false;
    try {
      final hasAccess = await Gal.requestAccess();
      if (hasAccess) {
        for (var result in successfulResults) {
          await Gal.putImage(result.compressedPath);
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

  void _sharePhotos(List<CompressionResult> successfulResults) {
    if (successfulResults.isEmpty) return;

    final xFiles = successfulResults
        .map((r) => XFile(r.compressedPath))
        .toList();
    SharePlus.instance.share(
      ShareParams(files: xFiles, text: 'Check out these compressed photos!'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BatchResultScreen<CompressionResult>(
      processor: processor,
      title: 'Compression Complete',
      summaryCardBuilder: (context) => _buildSavingsCard(isDark),
      resultItemBuilder: (context, item) =>
          _buildResultItem(context, item.result!, isDark),
      onSaveAll: (successfulResults) => _savePhotos(context, successfulResults),
      onShareMultiple: _sharePhotos,
    );
  }

  Widget _buildSavingsCard(bool isDark) {
    if (results.isEmpty) return const SizedBox.shrink();

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s24),
      backgroundColor: AppColors.success.withValues(alpha: 0.1),
      border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      child: Column(
        children: [
          Text(
            'Storage Saved',
            style: AppTypography.title.copyWith(color: AppColors.success),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            _formatBytes(_totalSavedBytes),
            style: AppTypography.display.copyWith(color: AppColors.success),
          ),
          const SizedBox(height: AppSpacing.s4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _totalSavedBytes > 0
                  ? AppColors.success
                  : AppColors.warning,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _totalSavedBytes > 0
                  ? '${_totalSavedPercentage.toStringAsFixed(1)}% smaller'
                  : 'No reduction',
              style: AppTypography.label.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(height: AppSpacing.s24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatColumn(
                'Original',
                _formatBytes(_totalOriginalBytes),
                isDark,
              ),
              Container(
                width: 1,
                height: 40,
                color: AppColors.success.withValues(alpha: 0.2),
              ),
              _buildStatColumn(
                _totalSavedBytes < 0 ? 'Larger size' : 'New size',
                _formatBytes(_totalCompressedBytes),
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
    CompressionResult result,
    bool isDark,
  ) {
    final bool isTargetMode = result.status != CompressionResultStatus.success;

    return AppCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ComparisonScreen(
              originalFile: File(result.original.path),
              processedFile: File(result.compressedPath),
              title: result.original.name,
              originalBytes: result.original.sizeBytes,
              processedBytes: result.compressedSizeBytes,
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
              File(result.compressedPath),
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
                  result.original.name,
                  style: AppTypography.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      _formatBytes(result.original.sizeBytes),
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
                      _formatBytes(result.compressedSizeBytes),
                      style: AppTypography.caption.copyWith(
                        fontWeight: FontWeight.bold,
                        color:
                            result.compressedSizeBytes <=
                                result.original.sizeBytes
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                  ],
                ),
                if (isTargetMode) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        result.status ==
                                    CompressionResultStatus.targetReached ||
                                result.status ==
                                    CompressionResultStatus.alreadyUnderTarget
                            ? Icons.check_circle
                            : (result.status ==
                                      CompressionResultStatus.targetNotReached
                                  ? Icons.info
                                  : Icons.error),
                        size: 14,
                        color: _getStatusColor(result.status),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _getStatusText(result.status),
                        style: AppTypography.caption.copyWith(
                          color: _getStatusColor(result.status),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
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
    CompressionResult result,
  ) async {
    try {
      final hasAccess = await Gal.requestAccess();
      if (hasAccess) {
        await Gal.putImage(result.compressedPath);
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

  void _shareSinglePhoto(CompressionResult result) {
    SharePlus.instance.share(
      ShareParams(
        files: [XFile(result.compressedPath)],
        text: 'Check out this photo!',
      ),
    );
  }

  String _getStatusText(CompressionResultStatus status) {
    switch (status) {
      case CompressionResultStatus.targetReached:
        return 'Target Reached';
      case CompressionResultStatus.targetNotReached:
        return 'Not Reached';
      case CompressionResultStatus.alreadyUnderTarget:
        return 'Under Target';
      case CompressionResultStatus.failed:
        return 'Failed';
      case CompressionResultStatus.success:
        return 'Success';
    }
  }

  Color _getStatusColor(CompressionResultStatus status) {
    switch (status) {
      case CompressionResultStatus.targetReached:
      case CompressionResultStatus.alreadyUnderTarget:
        return AppColors.success;
      case CompressionResultStatus.targetNotReached:
      case CompressionResultStatus.failed:
        return AppColors.error;
      case CompressionResultStatus.success:
        return AppColors.primary;
    }
  }
}
