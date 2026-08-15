import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../compress/models/selected_image.dart';
import '../../../tools/data/tool_registry.dart';
import '../../../tools/models/tool_definition.dart';
import '../../../workspace/presentation/screens/workspace_screen.dart';
import '../../../pdf/presentation/screens/image_to_pdf_screen.dart';

class OperationPickerSheet extends StatelessWidget {
  final List<SelectedImage> images;

  const OperationPickerSheet({super.key, required this.images});

  static Future<void> show(BuildContext context, List<SelectedImage> images) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => OperationPickerSheet(images: images),
    );
  }

  void _onOperationSelected(BuildContext context, ToolDefinition tool) {
    Navigator.pop(context); // Close sheet

    if (tool.id == 'image_to_pdf') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ImageToPdfScreen()),
      );
      return;
    }

    // Launch WorkspaceScreen with preloaded images and active tool
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            WorkspaceScreen(initialImages: images, initialTool: tool),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMultiple = images.length > 1;

    final availableTools = [
      ToolRegistry.tools.firstWhere((t) => t.id == 'compress'),
      ToolRegistry.tools.firstWhere((t) => t.id == 'resize'),
      ToolRegistry.tools.firstWhere((t) => t.id == 'crop'),
      ToolRegistry.tools.firstWhere((t) => t.id == 'rotate'),
      ToolRegistry.tools.firstWhere((t) => t.id == 'image_flipper'),
      ToolRegistry.tools.firstWhere((t) => t.id == 'image_to_pdf'),
      ToolRegistry.tools.firstWhere((t) => t.id == 'background_removal'),
    ];

    return Container(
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

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'What would you like to do?',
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
          Text(
            isMultiple
                ? '${images.length} images selected'
                : '1 image selected',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),

          // Grid of Available Operations
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: availableTools.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 56,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final tool = availableTools[index];

              return Material(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  onTap: () => _onOperationSelected(context, tool),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: [
                        Icon(tool.icon, size: 20, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tool.title,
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
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
