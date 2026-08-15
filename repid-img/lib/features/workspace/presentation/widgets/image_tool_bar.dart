import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_radius.dart';
import '../../models/image_operation.dart';

class ToolItemData {
  final String label;
  final IconData icon;
  final ImageOperation operation;
  final bool isAvailable;

  const ToolItemData({
    required this.label,
    required this.icon,
    required this.operation,
    this.isAvailable = true,
  });
}

class ImageToolBar extends StatelessWidget {
  final ImageOperation? activeOperation;
  final ValueChanged<ToolItemData> onToolSelected;

  const ImageToolBar({
    super.key,
    required this.activeOperation,
    required this.onToolSelected,
  });

  static const List<ToolItemData> _tools = [
    ToolItemData(
      label: 'Compress',
      icon: Icons.compress,
      operation: ImageOperation.compress,
    ),
    ToolItemData(
      label: 'Resize',
      icon: Icons.aspect_ratio,
      operation: ImageOperation.resize,
    ),
    ToolItemData(
      label: 'Crop',
      icon: Icons.crop,
      operation: ImageOperation.crop,
      isAvailable: true,
    ),
    ToolItemData(
      label: 'Rotate',
      icon: Icons.rotate_right,
      operation: ImageOperation.rotate,
      isAvailable: true,
    ),
    ToolItemData(
      label: 'Flip',
      icon: Icons.flip,
      operation: ImageOperation.flip,
      isAvailable: true,
    ),
    ToolItemData(
      label: 'Background',
      icon: Icons.person_remove,
      operation: ImageOperation.backgroundRemoval,
      isAvailable: true,
    ),
    ToolItemData(
      label: 'Blur',
      icon: Icons.blur_on,
      operation: ImageOperation.blur,
      isAvailable: true,
    ),
    ToolItemData(
      label: 'PDF',
      icon: Icons.picture_as_pdf,
      operation: ImageOperation.pdf,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
          ),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
        itemCount: _tools.length,
        itemBuilder: (context, index) {
          final tool = _tools[index];
          final isActive = tool.operation == activeOperation;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: AppRadius.small,
                onTap: () {
                  if (tool.isAvailable) {
                    onToolSelected(tool);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${tool.label} is coming soon!')),
                    );
                  }
                },
                child: Container(
                  width: 72,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : Colors.transparent,
                    borderRadius: AppRadius.small,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        tool.icon,
                        color: isActive
                            ? AppColors.primary
                            : (tool.isAvailable
                                  ? (isDark ? Colors.white70 : Colors.black87)
                                  : (isDark ? Colors.white30 : Colors.black26)),
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tool.label,
                        style: AppTypography.caption.copyWith(
                          color: isActive
                              ? AppColors.primary
                              : (tool.isAvailable
                                    ? (isDark ? Colors.white70 : Colors.black87)
                                    : (isDark
                                          ? Colors.white30
                                          : Colors.black26)),
                          fontWeight: isActive
                              ? FontWeight.w600
                              : FontWeight.normal,
                          fontSize: 11,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
