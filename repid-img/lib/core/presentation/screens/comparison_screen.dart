import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_size_getter/image_size_getter.dart' as isg;
import 'package:image_size_getter/file_input.dart' as isg_file;

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../widgets/comparison/image_comparison_slider.dart';
import '../../widgets/comparison/side_by_side_comparison.dart';

class ComparisonScreen extends StatefulWidget {
  final File originalFile;
  final File processedFile;
  final String title;
  final int originalBytes;
  final int processedBytes;
  final VoidCallback onSave;
  final VoidCallback onShare;

  const ComparisonScreen({
    super.key,
    required this.originalFile,
    required this.processedFile,
    required this.title,
    required this.originalBytes,
    required this.processedBytes,
    required this.onSave,
    required this.onShare,
  });

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  bool _isSliderMode = true;
  String? _originalDimensions;
  String? _processedDimensions;
  bool _showUI = true;

  @override
  void initState() {
    super.initState();
    _loadDimensions();
  }

  Future<void> _loadDimensions() async {
    try {
      final origSize = isg.ImageSizeGetter.getSizeResult(
        isg_file.FileInput(widget.originalFile),
      );
      final procSize = isg.ImageSizeGetter.getSizeResult(
        isg_file.FileInput(widget.processedFile),
      );

      if (mounted) {
        setState(() {
          _originalDimensions =
              '${origSize.size.width} × ${origSize.size.height}';
          _processedDimensions =
              '${procSize.size.width} × ${procSize.size.height}';
        });
      }
    } catch (_) {
      // Ignore if dimension reading fails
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
      backgroundColor: isDark ? Colors.black : AppColors.backgroundLight,
      extendBodyBehindAppBar: true,
      appBar: _showUI
          ? AppBar(
              backgroundColor: isDark
                  ? Colors.black.withValues(alpha: 0.7)
                  : AppColors.surfaceLight.withValues(alpha: 0.9),
              iconTheme: IconThemeData(
                color: isDark ? Colors.white : AppColors.textPrimaryLight,
              ),
              title: Text(
                widget.title,
                style: TextStyle(
                  color: isDark ? Colors.white : AppColors.textPrimaryLight,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              actions: [
                IconButton(
                  icon: Icon(_isSliderMode ? Icons.splitscreen : Icons.swipe),
                  tooltip: 'Toggle Comparison Mode',
                  onPressed: () {
                    setState(() => _isSliderMode = !_isSliderMode);
                  },
                ),
              ],
            )
          : null,
      body: GestureDetector(
        onTap: () {
          setState(() => _showUI = !_showUI);
        },
        child: SafeArea(
          top: false,
          child: InteractiveViewer(
            maxScale: 4.0,
            child: Center(
              child: _isSliderMode
                  ? ImageComparisonSlider(
                      originalFile: widget.originalFile,
                      processedFile: widget.processedFile,
                    )
                  : SideBySideComparison(
                      originalFile: widget.originalFile,
                      processedFile: widget.processedFile,
                    ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _showUI ? _buildBottomBar(isDark) : null,
    );
  }

  Widget _buildBottomBar(bool isDark) {
    final textPrimary = isDark ? Colors.white : AppColors.textPrimaryLight;
    final textSecondary = isDark
        ? Colors.white54
        : AppColors.textSecondaryLight;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.85)
            : AppColors.surfaceLight,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            width: 0.5,
          ),
        ),
      ),
      padding: const EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        top: AppSpacing.s16,
        bottom: AppSpacing.s32,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Original Stats
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ORIGINAL',
                      style: TextStyle(
                        color: textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatBytes(widget.originalBytes),
                      style: TextStyle(
                        color: textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_originalDimensions != null)
                      Text(
                        _originalDimensions!,
                        style: TextStyle(color: textSecondary, fontSize: 12),
                      ),
                  ],
                ),
              ),

              // Arrow Indicator
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                child: Icon(
                  Icons.arrow_forward,
                  color: textSecondary,
                  size: 20,
                ),
              ),

              // Processed Stats
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'PROCESSED',
                      style: TextStyle(
                        color: textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatBytes(widget.processedBytes),
                      style: TextStyle(
                        color: widget.processedBytes <= widget.originalBytes
                            ? AppColors.success
                            : AppColors.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_processedDimensions != null)
                      Text(
                        _processedDimensions!,
                        style: TextStyle(color: textSecondary, fontSize: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: widget.onShare,
                  icon: Icon(Icons.share, color: textPrimary),
                  label: Text('Share', style: TextStyle(color: textPrimary)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                      color: isDark ? Colors.white30 : AppColors.borderLight,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: widget.onSave,
                  icon: const Icon(Icons.save_alt, color: Colors.white),
                  label: const Text(
                    'Save',
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
