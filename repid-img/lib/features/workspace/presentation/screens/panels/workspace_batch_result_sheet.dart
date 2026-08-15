import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/app_spacing.dart';
import '../../../models/batch_job.dart';
import '../../../providers/workspace_controller.dart';
import '../../../services/batch_processing_service.dart';

class WorkspaceBatchResultSheet extends StatefulWidget {
  final BatchJob job;
  final WorkspaceController controller;

  const WorkspaceBatchResultSheet({
    super.key,
    required this.job,
    required this.controller,
  });

  static Future<void> show(
    BuildContext context, {
    required BatchJob job,
    required WorkspaceController controller,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) =>
          WorkspaceBatchResultSheet(job: job, controller: controller),
    );
  }

  @override
  State<WorkspaceBatchResultSheet> createState() =>
      _WorkspaceBatchResultSheetState();
}

class _WorkspaceBatchResultSheetState extends State<WorkspaceBatchResultSheet> {
  String _filter = 'all'; // 'all', 'success', 'failed'
  bool _isSaving = false;

  Future<void> _saveAll() async {
    setState(() => _isSaving = true);
    try {
      final Directory? appDir = await getExternalStorageDirectory();
      final targetDir = appDir ?? await getApplicationDocumentsDirectory();

      final savedCount = await BatchProcessingService.instance
          .saveAllSuccessfulResults(targetDir);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Successfully saved $savedCount image(s) to ${targetDir.path}',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save outputs: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final job = widget.job;

    final filteredItems = job.items.where((item) {
      if (_filter == 'success') return item.status == 'success';
      if (_filter == 'failed') return item.status == 'failed';
      return true;
    }).toList();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      padding: EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        top: AppSpacing.s12,
        bottom: MediaQuery.of(context).padding.bottom + AppSpacing.s16,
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

          // Title & Close
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Batch Results',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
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

          // Summary Chips
          Row(
            children: [
              _buildFilterChip('all', 'All (${job.totalCount})', isDark),
              const SizedBox(width: 8),
              _buildFilterChip(
                'success',
                'Success (${job.completedCount})',
                isDark,
              ),
              const SizedBox(width: 8),
              _buildFilterChip('failed', 'Failed (${job.failedCount})', isDark),
            ],
          ),
          const SizedBox(height: 12),

          // Results List
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: filteredItems.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = filteredItems[index];
                final isSuccess = item.status == 'success';

                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          isSuccess ? Icons.check_circle : Icons.error,
                          size: 20,
                          color: isSuccess
                              ? AppColors.primary
                              : AppColors.error,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.source.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isDark
                                    ? AppColors.textPrimaryDark
                                    : AppColors.textPrimaryLight,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isSuccess
                                  ? 'Processed successfully'
                                  : (item.errorMessage ?? 'Failed to process'),
                              style: TextStyle(
                                fontSize: 10,
                                color: isSuccess
                                    ? AppColors.primary
                                    : AppColors.error,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Actions: Save All
          if (_isSaving)
            const Center(child: CircularProgressIndicator(strokeWidth: 2))
          else
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: job.completedCount > 0 ? _saveAll : null,
                icon: const Icon(Icons.save_alt, size: 18),
                label: Text('Save All (${job.completedCount})'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String key, String label, bool isDark) {
    final isSelected = _filter == key;

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          color: isSelected
              ? Colors.white
              : (isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight),
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _filter = key);
      },
      selectedColor: AppColors.primary,
      backgroundColor: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.grey.shade200,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}
