import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../models/history_enums.dart';
import '../../models/history_session.dart';
import '../../repositories/local_history_repository.dart';
import '../../../home/presentation/widgets/recent_activity_item.dart';
import 'history_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistorySession> _sessions = [];
  bool _isLoading = true;
  HistoryOperationType? _filterType;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final sessions = await LocalHistoryRepository.instance.getAllSessions(
        filterType: _filterType,
      );
      setState(() {
        _sessions = sessions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History?'),
        content: const Text(
          'This removes processing history from this app. Your saved photos will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Clear',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalHistoryRepository.instance.clearHistory();
      _loadHistory();
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _formatTimeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppAppBar(
        title: 'History',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _clearHistory,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(isDark),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _sessions.isEmpty
                ? _buildEmptyState(isDark)
                : RefreshIndicator(
                    onRefresh: _loadHistory,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.s20),
                      itemCount: _sessions.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.s12),
                      itemBuilder: (context, index) {
                        final session = _sessions[index];
                        return GestureDetector(
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (ctx) =>
                                    HistoryDetailScreen(sessionId: session.id),
                              ),
                            );
                            _loadHistory();
                          },
                          child: RecentActivityItem(
                            filename:
                                '${session.operationType.title} • ${session.successCount} item(s)',
                            originalSize: _formatBytes(
                              session.totalOriginalBytes,
                            ),
                            compressedSize: _formatBytes(
                              session.totalOutputBytes,
                            ),
                            percentageSaved:
                                '${session.savingsPercentage.toStringAsFixed(1)}%',
                            timeAgo: _formatTimeAgo(session.createdAt),
                            icon:
                                session.operationType ==
                                    HistoryOperationType.imageToPdf
                                ? Icons.picture_as_pdf_outlined
                                : Icons.image_outlined,
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s16,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            width: 0.5,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip('All', null, isDark),
            const SizedBox(width: 6),
            _buildFilterChip('Compress', HistoryOperationType.compress, isDark),
            const SizedBox(width: 6),
            _buildFilterChip('Resize', HistoryOperationType.resize, isDark),
            const SizedBox(width: 6),
            _buildFilterChip(
              'Target Size',
              HistoryOperationType.targetSize,
              isDark,
            ),
            const SizedBox(width: 6),
            _buildFilterChip(
              'Image → PDF',
              HistoryOperationType.imageToPdf,
              isDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    HistoryOperationType? type,
    bool isDark,
  ) {
    final isSelected = _filterType == type;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected
              ? AppColors.primary
              : (isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight),
        ),
      ),
      selected: isSelected,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      onSelected: (selected) {
        if (selected) {
          setState(() => _filterType = type);
          _loadHistory();
        }
      },
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      backgroundColor: isDark
          ? AppColors.surfaceElevatedDark
          : AppColors.surfaceLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected
              ? AppColors.primary
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
          width: isSelected ? 1.5 : 1.0,
        ),
      ),
      showCheckmark: false,
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_toggle_off,
            size: 64,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
          const SizedBox(height: AppSpacing.s16),
          Text('No History Yet', style: AppTypography.title),
          const SizedBox(height: AppSpacing.s8),
          Text(
            'Compress or resize photos and your\nactivity will appear here.',
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}
