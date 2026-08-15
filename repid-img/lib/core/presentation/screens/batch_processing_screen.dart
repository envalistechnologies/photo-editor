import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../batch/batch_processor.dart';
import '../../batch/batch_item.dart';

class BatchProcessingScreen<TResult> extends StatefulWidget {
  final BatchProcessor<TResult> processor;
  final String title;
  final Widget Function(BuildContext context, BatchProcessor<TResult> processor)
  onCompleteTarget;
  final Future<void> Function(BatchProcessor<TResult> processor)?
  onBatchComplete;

  const BatchProcessingScreen({
    super.key,
    required this.processor,
    required this.title,
    required this.onCompleteTarget,
    this.onBatchComplete,
  });

  @override
  State<BatchProcessingScreen<TResult>> createState() =>
      _BatchProcessingScreenState<TResult>();
}

class _BatchProcessingScreenState<TResult>
    extends State<BatchProcessingScreen<TResult>> {
  @override
  void initState() {
    super.initState();
    widget.processor.addListener(_onProcessorUpdate);
    // Auto-start
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.processor.start();
    });
  }

  @override
  void dispose() {
    widget.processor.removeListener(_onProcessorUpdate);
    super.dispose();
  }

  void _onProcessorUpdate() {
    if (mounted) {
      setState(() {});

      // If processing finishes, wait a tiny bit then go to results
      if (!widget.processor.isProcessing &&
          widget.processor.currentIndex == -1) {
        Future.delayed(const Duration(milliseconds: 500), () async {
          if (widget.onBatchComplete != null) {
            await widget.onBatchComplete!(widget.processor);
          }
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (ctx) =>
                    widget.onCompleteTarget(ctx, widget.processor),
              ),
            );
          }
        });
      }
    }
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Processing?'),
        content: const Text(
          'Are you sure you want to stop? Completed items will be kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.processor.cancel();
            },
            child: const Text(
              'Yes, Cancel',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (widget.processor.isProcessing) {
          _showCancelDialog();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          automaticallyImplyLeading: false,
          actions: [
            if (widget.processor.isProcessing)
              TextButton(
                onPressed: _showCancelDialog,
                child: Text(
                  'Cancel',
                  style: AppTypography.buttonText.copyWith(
                    color: AppColors.error,
                  ),
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _buildProgressHeader(isDark),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  itemCount: widget.processor.items.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.s8),
                  itemBuilder: (context, index) {
                    final item = widget.processor.items[index];
                    return _buildBatchItemCard(item, isDark);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressHeader(bool isDark) {
    final total = widget.processor.items.length;
    final current = widget.processor.currentIndex == -1
        ? total
        : widget.processor.currentIndex + 1;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s24),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.surfaceElevatedDark
            : AppColors.primaryLight.withValues(alpha: 0.1),
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.processor.isCancelled
                    ? 'Cancelling...'
                    : (widget.processor.isProcessing
                          ? 'Processing...'
                          : 'Finishing...'),
                style: AppTypography.title,
              ),
              Text('$current / $total', style: AppTypography.bodyMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          LinearProgressIndicator(
            value: widget.processor.overallProgress,
            minHeight: 8,
            backgroundColor: isDark ? Colors.black26 : Colors.white54,
            valueColor: AlwaysStoppedAnimation<Color>(
              widget.processor.isCancelled
                  ? AppColors.warning
                  : AppColors.primary,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            '${(widget.processor.overallProgress * 100).toStringAsFixed(1)}%',
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildBatchItemCard(BatchItem<TResult> item, bool isDark) {
    IconData icon;
    Color iconColor;
    bool isSpinning = false;

    switch (item.status) {
      case BatchItemStatus.queued:
        icon = Icons.pending_outlined;
        iconColor = Colors.grey;
        break;
      case BatchItemStatus.processing:
        icon = Icons.sync;
        iconColor = AppColors.primary;
        isSpinning = true;
        break;
      case BatchItemStatus.completed:
        icon = Icons.check_circle;
        iconColor = AppColors.success;
        break;
      case BatchItemStatus.failed:
        icon = Icons.error;
        iconColor = AppColors.error;
        break;
      case BatchItemStatus.cancelled:
        icon = Icons.cancel;
        iconColor = AppColors.warning;
        break;
      case BatchItemStatus.skipped:
        icon = Icons.next_plan;
        iconColor = Colors.grey;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceElevatedDark : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: item.status == BatchItemStatus.processing
              ? AppColors.primary
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
      ),
      child: Row(
        children: [
          // Spinning icon or static icon
          if (isSpinning)
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: iconColor,
              ),
            )
          else
            Icon(icon, color: iconColor, size: 24),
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
                if (item.status == BatchItemStatus.processing &&
                    item.progress > 0) ...[
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: item.progress,
                    minHeight: 2,
                    backgroundColor: Colors.transparent,
                  ),
                ] else if (item.status == BatchItemStatus.failed &&
                    item.error != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Error: ${item.error}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.error,
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(width: AppSpacing.s12),
          Text(
            _getStatusLabel(item.status),
            style: AppTypography.caption.copyWith(
              color: iconColor,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(BatchItemStatus status) {
    switch (status) {
      case BatchItemStatus.queued:
        return 'Waiting';
      case BatchItemStatus.processing:
        return 'Processing';
      case BatchItemStatus.completed:
        return 'Done';
      case BatchItemStatus.failed:
        return 'Failed';
      case BatchItemStatus.cancelled:
        return 'Cancelled';
      case BatchItemStatus.skipped:
        return 'Skipped';
    }
  }
}
