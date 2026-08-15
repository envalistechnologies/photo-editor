import 'dart:io';
import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/presentation/screens/comparison_screen.dart';
import '../../models/history_enums.dart';
import '../../models/history_item.dart';
import '../../models/history_session.dart';
import '../../repositories/local_history_repository.dart';

class HistoryDetailScreen extends StatefulWidget {
  final String sessionId;

  const HistoryDetailScreen({super.key, required this.sessionId});

  @override
  State<HistoryDetailScreen> createState() => _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends State<HistoryDetailScreen> {
  HistorySession? _session;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSessionDetails();
  }

  Future<void> _loadSessionDetails() async {
    setState(() => _isLoading = true);
    try {
      final session = await LocalHistoryRepository.instance.getSessionDetails(
        widget.sessionId,
      );
      setState(() {
        _session = session;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _deleteSession() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Session?'),
        content: const Text(
          'This removes the processing history. Your actual photo files will NOT be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await LocalHistoryRepository.instance.deleteSession(widget.sessionId);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppAppBar(
        title: 'Details',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _isLoading || _session == null ? null : _deleteSession,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _session == null
          ? const Center(child: Text('Session not found'))
          : Column(
              children: [
                _buildSummaryCard(isDark),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.s20),
                    itemCount: _session!.items.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.s12),
                    itemBuilder: (context, index) {
                      return _buildItemCard(_session!.items[index], isDark);
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSummaryCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s20),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatColumn(
            'Original',
            _formatBytes(_session!.totalOriginalBytes),
          ),
          _buildStatColumn(
            'Saved',
            _formatBytes(_session!.totalSavedBytes),
            color: AppColors.success,
          ),
          _buildStatColumn(
            'New Size',
            _formatBytes(_session!.totalOutputBytes),
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, {Color? color}) {
    return Column(
      children: [
        Text(label, style: AppTypography.caption),
        const SizedBox(height: 4),
        Text(value, style: AppTypography.title.copyWith(color: color)),
      ],
    );
  }

  Widget _buildItemCard(HistoryItem item, bool isDark) {
    // Check missing files inline
    final bool srcExists = File(item.sourcePath).existsSync();
    final bool outExists = File(item.outputPath).existsSync();
    final bool missingFiles = !srcExists || !outExists;

    IconData icon;
    Color iconColor;

    if (item.status == HistoryItemStatus.failed) {
      icon = Icons.error;
      iconColor = AppColors.error;
    } else if (missingFiles) {
      icon = Icons.file_present_outlined;
      iconColor = AppColors.warning;
    } else {
      icon = Icons.check_circle;
      iconColor = AppColors.success;
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s12),
      backgroundColor: isDark ? AppColors.surfaceElevatedDark : Colors.white,
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(width: AppSpacing.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.sourceName,
                  style: AppTypography.bodyMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                if (item.status == HistoryItemStatus.failed) ...[
                  Text(
                    item.errorMessage ?? 'Processing failed',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                ] else if (missingFiles) ...[
                  Text(
                    'Files moved or deleted',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.warning,
                    ),
                  ),
                ] else ...[
                  Row(
                    children: [
                      Text(
                        _formatBytes(item.originalBytes),
                        style: AppTypography.caption.copyWith(
                          decoration: TextDecoration.lineThrough,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 12),
                      const SizedBox(width: 8),
                      Text(
                        _formatBytes(item.outputBytes),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (item.status == HistoryItemStatus.success && !missingFiles) ...[
            IconButton(
              icon: const Icon(Icons.compare),
              tooltip: 'Compare',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ComparisonScreen(
                      originalFile: File(item.sourcePath),
                      processedFile: File(item.outputPath),
                      title: item.sourceName,
                      originalBytes: item.originalBytes,
                      processedBytes: item.outputBytes,
                      onSave: () async {
                        final hasAccess = await Gal.requestAccess();
                        if (hasAccess) {
                          await Gal.putImage(item.outputPath);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Saved to gallery successfully!'),
                              ),
                            );
                          }
                        }
                      },
                      onShare: () {
                        SharePlus.instance.share(
                          ShareParams(
                            files: [XFile(item.outputPath)],
                            text: 'Processed photo',
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
