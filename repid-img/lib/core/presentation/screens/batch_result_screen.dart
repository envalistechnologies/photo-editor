import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../batch/batch_processor.dart';
import '../../batch/batch_item.dart';

class BatchResultScreen<TResult> extends StatefulWidget {
  final BatchProcessor<TResult> processor;
  final String title;

  // Custom builders and callbacks for specific feature implementations
  final Widget Function(BuildContext context, BatchItem<TResult> item)
  resultItemBuilder;
  final Widget Function(BuildContext context)? summaryCardBuilder;

  final Future<void> Function(List<TResult> successfulResults) onSaveAll;
  final void Function(List<TResult> successfulResults) onShareMultiple;

  const BatchResultScreen({
    super.key,
    required this.processor,
    required this.title,
    required this.resultItemBuilder,
    required this.onSaveAll,
    required this.onShareMultiple,
    this.summaryCardBuilder,
  });

  @override
  State<BatchResultScreen<TResult>> createState() =>
      _BatchResultScreenState<TResult>();
}

class _BatchResultScreenState<TResult>
    extends State<BatchResultScreen<TResult>> {
  void _processMore() {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final successful = widget.processor.items
        .where((i) => i.status == BatchItemStatus.completed)
        .toList();
    final failed = widget.processor.items
        .where((i) => i.status == BatchItemStatus.failed)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _processMore,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Header
              Text('Batch Complete', style: AppTypography.heading),
              const SizedBox(height: 4),
              Text(
                '${widget.processor.items.length} photos processed • ${successful.length} successful, ${failed.length} failed',
                style: AppTypography.body.copyWith(
                  color: isDark
                      ? AppColors.textSecondaryDark
                      : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: AppSpacing.s24),

              if (widget.summaryCardBuilder != null) ...[
                widget.summaryCardBuilder!(context),
                const SizedBox(height: AppSpacing.s32),
              ],

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'Share',
                      icon: Icons.share_outlined,
                      onPressed: successful.isEmpty
                          ? null
                          : () {
                              widget.onShareMultiple(
                                successful
                                    .map((e) => e.result as TResult)
                                    .toList(),
                              );
                            },
                      variant: AppButtonVariant.secondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s16),
                  Expanded(
                    child: AppButton(
                      text: 'Save All',
                      icon: Icons.save_alt,
                      onPressed: successful.isEmpty
                          ? null
                          : () {
                              widget.onSaveAll(
                                successful
                                    .map((e) => e.result as TResult)
                                    .toList(),
                              );
                            },
                      variant: AppButtonVariant.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s32),

              // Gallery List
              Text('Results', style: AppTypography.title),
              const SizedBox(height: AppSpacing.s16),
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.processor.items.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.s12),
                itemBuilder: (context, index) {
                  final item = widget.processor.items[index];
                  if (item.status == BatchItemStatus.completed) {
                    return widget.resultItemBuilder(context, item);
                  } else {
                    return _buildFailedItemCard(item, isDark);
                  }
                },
              ),

              const SizedBox(height: AppSpacing.s32),
              AppButton(
                text: 'Process More',
                onPressed: _processMore,
                variant: AppButtonVariant.text,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFailedItemCard(BatchItem<TResult> item, bool isDark) {
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.broken_image, color: AppColors.error),
          ),
          const SizedBox(width: AppSpacing.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.source.name,
                  style: AppTypography.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  item.status == BatchItemStatus.cancelled
                      ? 'Cancelled'
                      : 'Failed to process',
                  style: AppTypography.caption.copyWith(color: AppColors.error),
                ),
                if (item.error != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.error!,
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      color: AppColors.error,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
