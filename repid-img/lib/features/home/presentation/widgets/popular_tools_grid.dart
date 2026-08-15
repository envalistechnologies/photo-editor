import 'package:flutter/material.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../tools/data/tool_registry.dart';
import '../../../tools/models/tool_definition.dart';
import 'tool_card.dart';

class PopularToolsGrid extends StatelessWidget {
  final VoidCallback onSeeAll;

  const PopularToolsGrid({super.key, required this.onSeeAll});

  static final List<ToolDefinition> _popularTools = [
    ToolRegistry.tools.firstWhere((t) => t.id == 'resize'),
    ToolRegistry.tools.firstWhere((t) => t.id == 'image_to_pdf'),
    ToolRegistry.tools.firstWhere((t) => t.id == 'background_removal'),
    ToolRegistry.tools.firstWhere((t) => t.id == 'crop'),
    ToolRegistry.tools.firstWhere((t) => t.id == 'rotate'),
    ToolRegistry.tools.firstWhere((t) => t.id == 'image_flipper'),
  ];

  void _onToolTapped(BuildContext context, ToolDefinition tool) {
    if (tool.route == '/select_photos') {
      Navigator.pushNamed(context, '/select_photos', arguments: tool);
    } else {
      Navigator.pushNamed(context, tool.route, arguments: tool);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Popular Tools',
          actionText: 'See All',
          onActionPressed: onSeeAll,
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _popularTools.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisExtent: 70,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, index) {
            final tool = _popularTools[index];
            return ToolCard(
              tool: tool,
              onTap: () => _onToolTapped(context, tool),
            );
          },
        ),
      ],
    );
  }
}
