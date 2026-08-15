import 'package:flutter/material.dart';
import '../models/tool_definition.dart';

class ToolRegistry {
  static const List<ToolDefinition> tools = [
    // ── Convert ──────────────────────────────
    ToolDefinition(
      id: 'image_to_pdf',
      title: 'Image to PDF',
      subtitle: 'Convert photos into a PDF.',
      icon: Icons.picture_as_pdf_outlined,
      category: ToolCategory.convert,
      route: '/tools/image-to-pdf',
      status: ToolStatus.available,
      isFeatured: true,
    ),
    ToolDefinition(
      id: 'compress',
      title: 'Compress',
      subtitle: 'Reduce photo file size.',
      icon: Icons.compress,
      category: ToolCategory.convert,
      route: '/select_photos',
      status: ToolStatus.available,
    ),
    ToolDefinition(
      id: 'resize',
      title: 'Resize',
      subtitle: 'Change image dimensions.',
      icon: Icons.aspect_ratio_outlined,
      category: ToolCategory.convert,
      route: '/select_photos',
      status: ToolStatus.available,
    ),

    // ── Edit ─────────────────────────────────
    ToolDefinition(
      id: 'image_flipper',
      title: 'Flip',
      subtitle: 'Flip images horizontally or vertically.',
      icon: Icons.flip_outlined,
      category: ToolCategory.edit,
      route: '/select_photos',
      status: ToolStatus.available,
    ),
    ToolDefinition(
      id: 'rotate',
      title: 'Rotate',
      subtitle: 'Rotate images by 90°, 180°, 270°.',
      icon: Icons.rotate_right_outlined,
      category: ToolCategory.edit,
      route: '/select_photos',
      status: ToolStatus.available,
    ),
    ToolDefinition(
      id: 'crop',
      title: 'Crop',
      subtitle: 'Crop to custom dimensions.',
      icon: Icons.crop_outlined,
      category: ToolCategory.edit,
      route: '/select_photos',
      status: ToolStatus.available,
    ),
    ToolDefinition(
      id: 'privacy_blur',
      title: 'Blur',
      subtitle: 'Blur faces or sensitive areas.',
      icon: Icons.blur_on_outlined,
      category: ToolCategory.edit,
      route: '/select_photos',
      status: ToolStatus.available,
      isFeatured: true,
    ),

    // ── Utility ──────────────────────────────
    ToolDefinition(
      id: 'background_removal',
      title: 'Remove BG',
      subtitle: 'Remove image backgrounds.',
      icon: Icons.person_remove_outlined,
      category: ToolCategory.utility,
      route: '/select_photos',
      status: ToolStatus.available,
      isFeatured: true,
    ),
  ];

  static List<ToolDefinition> search(String query) {
    if (query.isEmpty) return tools;

    final lowerQuery = query.toLowerCase();
    return tools.where((tool) {
      return tool.title.toLowerCase().contains(lowerQuery) ||
          tool.subtitle.toLowerCase().contains(lowerQuery) ||
          tool.category.label.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  static List<ToolDefinition> getByCategory(ToolCategory category) {
    return tools.where((tool) => tool.category == category).toList();
  }
}
