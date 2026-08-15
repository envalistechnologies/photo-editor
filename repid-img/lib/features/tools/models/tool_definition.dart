import 'package:flutter/material.dart';

enum ToolCategory {
  convert('Convert'),
  edit('Edit'),
  privacy('Privacy'),
  utility('Utility');

  final String label;
  const ToolCategory(this.label);
}

enum ToolStatus { available, comingSoon }

class ToolDefinition {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final ToolCategory category;
  final String route;
  final ToolStatus status;
  final bool isFeatured;

  const ToolDefinition({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.category,
    required this.route,
    this.status = ToolStatus.available,
    this.isFeatured = false,
  });
}
