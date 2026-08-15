import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_radius.dart';
import '../../app/theme/app_shadows.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool hasShadow;
  final Color? backgroundColor;
  final Border? border;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16.0),
    this.hasShadow = false,
    this.backgroundColor,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBgColor = isDark
        ? AppColors.surfaceDark
        : AppColors.surfaceLight;
    final defaultBorder = Border.all(
      color: isDark ? AppColors.borderDark : AppColors.borderLight,
      width: 1,
    );

    Widget content = Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? defaultBgColor,
        borderRadius: AppRadius.medium,
        border: border ?? (hasShadow ? null : defaultBorder),
        boxShadow: hasShadow ? AppShadows.small : AppShadows.none,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.medium,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.medium,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    return content;
  }
}
