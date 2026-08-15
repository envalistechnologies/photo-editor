import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../compress/models/compression_settings.dart';
import '../../../history/repositories/local_history_repository.dart';
import '../../models/app_settings.dart';
import '../../providers/settings_controller.dart';
import 'privacy_policy_screen.dart';
import 'terms_of_use_screen.dart';
import '../../../monetization/presentation/widgets/app_banner_ad.dart';
import '../../../monetization/services/admob_service.dart';

class SettingsScreen extends StatefulWidget {
  final SettingsController controller;

  const SettingsScreen({super.key, required this.controller});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _versionInfo = '';

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _versionInfo = 'Version ${info.version} (Build ${info.buildNumber})';
        });
      }
    } catch (_) {}
  }

  Future<void> _showThemePicker(AppSettings settings) async {
    final selected = await showDialog<ThemeMode>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Theme'),
        children: ThemeMode.values.map((mode) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, mode),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                mode.name[0].toUpperCase() + mode.name.substring(1),
                style: TextStyle(
                  fontWeight: settings.themeMode == mode
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: settings.themeMode == mode ? AppColors.primary : null,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );

    if (selected != null) {
      widget.controller.updateThemeMode(selected);
    }
  }

  Future<void> _showCompressionModePicker(AppSettings settings) async {
    final selected = await showDialog<CompressionMode>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Default Compression Mode'),
        children: CompressionMode.values.map((mode) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, mode),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                mode == CompressionMode.quality ? 'Quality' : 'Target Size',
                style: TextStyle(
                  fontWeight: settings.defaultCompressionMode == mode
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: settings.defaultCompressionMode == mode
                      ? AppColors.primary
                      : null,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );

    if (selected != null) {
      widget.controller.updateDefaultCompressionMode(selected);
    }
  }

  Future<void> _showQualityPresetPicker(AppSettings settings) async {
    final selected = await showDialog<CompressionPreset>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Quality Preset'),
        children: CompressionPreset.values.map((preset) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, preset),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                preset.title,
                style: TextStyle(
                  fontWeight: settings.defaultCompressionPreset == preset
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: settings.defaultCompressionPreset == preset
                      ? AppColors.primary
                      : null,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );

    if (selected != null) {
      widget.controller.updateDefaultCompressionPreset(selected);
    }
  }

  Future<void> _showOutputFormatPicker(AppSettings settings) async {
    final selected = await showDialog<CompressionFormat>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Default Output Format'),
        children: CompressionFormat.values.map((format) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, format),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                format.name.toUpperCase(),
                style: TextStyle(
                  fontWeight: settings.defaultOutputFormat == format
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: settings.defaultOutputFormat == format
                      ? AppColors.primary
                      : null,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );

    if (selected != null) {
      widget.controller.updateDefaultOutputFormat(selected);
    }
  }

  Future<void> _showClearHistoryDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History?'),
        content: const Text(
          'This removes all processing records from history. Your saved photos will not be deleted.',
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('History cleared successfully')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: widget.controller,
          builder: (context, _) {
            final settings = widget.controller.settings;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s16,
                vertical: AppSpacing.s12,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: isDark
                          ? AppColors.textPrimaryDark
                          : AppColors.textPrimaryLight,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 1. Appearance Section
                  _buildSectionHeader('Appearance', isDark),
                  const SizedBox(height: 8),
                  _buildCardGroup(
                    isDark: isDark,
                    children: [
                      _buildSettingTile(
                        title: 'Theme',
                        subtitle: settings.themeMode == ThemeMode.light
                            ? 'Light'
                            : settings.themeMode == ThemeMode.dark
                            ? 'Dark'
                            : 'System',
                        icon: Icons.palette_outlined,
                        onTap: () => _showThemePicker(settings),
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 2. Compression Defaults Section
                  _buildSectionHeader('Compression Defaults', isDark),
                  const SizedBox(height: 8),
                  _buildCardGroup(
                    isDark: isDark,
                    children: [
                      _buildSettingTile(
                        title: 'Default Mode',
                        subtitle:
                            settings.defaultCompressionMode ==
                                CompressionMode.quality
                            ? 'Quality'
                            : 'Target Size',
                        icon: Icons.edit_note_outlined,
                        onTap: () => _showCompressionModePicker(settings),
                        isDark: isDark,
                      ),
                      _buildDivider(isDark),
                      _buildSettingTile(
                        title: 'Quality Preset',
                        subtitle: settings.defaultCompressionPreset.title,
                        icon: Icons.tune,
                        onTap: () => _showQualityPresetPicker(settings),
                        isDark: isDark,
                      ),
                      _buildDivider(isDark),
                      _buildSettingTile(
                        title: 'Target Size',
                        subtitle: '${settings.defaultTargetSizeKb} KB',
                        icon: Icons.format_list_bulleted,
                        onTap: () {},
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 3. Resize Defaults Section
                  _buildSectionHeader('Resize Defaults', isDark),
                  const SizedBox(height: 8),
                  _buildCardGroup(
                    isDark: isDark,
                    children: [
                      _buildSwitchTile(
                        title: 'Maintain Aspect Ratio',
                        subtitle: 'Lock aspect ratio by default',
                        icon: Icons.lock_outline,
                        value: settings.maintainAspectRatio,
                        onChanged: (val) =>
                            widget.controller.updateMaintainAspectRatio(val),
                        isDark: isDark,
                      ),
                      _buildDivider(isDark),
                      _buildSettingTile(
                        title: 'Default Preset',
                        subtitle: settings.defaultResizePreset,
                        icon: Icons.crop_outlined,
                        onTap: () {},
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 4. Output Section
                  _buildSectionHeader('Output', isDark),
                  const SizedBox(height: 8),
                  _buildCardGroup(
                    isDark: isDark,
                    children: [
                      _buildSettingTile(
                        title: 'Default Format',
                        subtitle: settings.defaultOutputFormat.name
                            .toUpperCase(),
                        icon: Icons.image_outlined,
                        onTap: () => _showOutputFormatPicker(settings),
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 5. History Section
                  _buildSectionHeader('History', isDark),
                  const SizedBox(height: 8),
                  _buildCardGroup(
                    isDark: isDark,
                    children: [
                      _buildSwitchTile(
                        title: 'Save History',
                        subtitle: 'Processing activity is saved',
                        icon: Icons.history,
                        value: settings.keepHistory,
                        onChanged: (val) =>
                            widget.controller.updateKeepHistory(val),
                        isDark: isDark,
                      ),
                      _buildDivider(isDark),
                      _buildSettingTile(
                        title: 'Clear History',
                        subtitle: 'Remove all history records',
                        icon: Icons.delete_outline,
                        iconColor: AppColors.error,
                        iconBgColor: AppColors.error.withValues(alpha: 0.1),
                        onTap: _showClearHistoryDialog,
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // 6. About & Legal Section
                  _buildSectionHeader('About & Legal', isDark),
                  const SizedBox(height: 8),
                  _buildCardGroup(
                    isDark: isDark,
                    children: [
                      _buildSettingTile(
                        title: 'Privacy Policy',
                        subtitle: 'Read our privacy policy',
                        icon: Icons.privacy_tip_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PrivacyPolicyScreen(),
                            ),
                          );
                        },
                        isDark: isDark,
                      ),
                      _buildDivider(isDark),
                      _buildSettingTile(
                        title: 'Terms of Use',
                        subtitle: 'Read terms of service',
                        icon: Icons.gavel_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TermsOfUseScreen(),
                            ),
                          );
                        },
                        isDark: isDark,
                      ),
                      _buildDivider(isDark),
                      _buildSettingTile(
                        title: 'Share App',
                        subtitle: 'Share RapidImg with friends',
                        icon: Icons.share_outlined,
                        onTap: () {
                          SharePlus.instance.share(
                            ShareParams(
                              text:
                                  'Check out RapidImg - Photo Compressor & Resizer app!',
                            ),
                          );
                        },
                        isDark: isDark,
                      ),
                      _buildDivider(isDark),
                      _buildSettingTile(
                        title: 'Rate App',
                        subtitle: 'Rate us on Google Play',
                        icon: Icons.star_outline,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Thank you for rating RapidImg!'),
                            ),
                          );
                        },
                        isDark: isDark,
                      ),
                      _buildDivider(isDark),
                      _buildSettingTile(
                        title: 'Support Us',
                        subtitle: 'Watch a short video ad to support us',
                        icon: Icons.ondemand_video,
                        onTap: () async {
                          final shown = await AdMobService.instance
                              .showRewardedAd(
                                onReward: (ad, reward) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Thank you for supporting RapidImg!',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              );
                          if (!shown && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Rewarded ad is not ready yet. Please try again in a moment.',
                                ),
                              ),
                            );
                          }
                        },
                        isDark: isDark,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // App Version Footer
                  if (_versionInfo.isNotEmpty)
                    Center(
                      child: Text(
                        _versionInfo,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Bottom Adaptive Banner
                  const Center(child: AppBannerAd()),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildCardGroup({
    required bool isDark,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Divider(
      height: 1,
      thickness: 1,
      color: isDark ? AppColors.borderDark : AppColors.borderLight,
      indent: 60,
    );
  }

  Widget _buildSettingTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
    Color? iconColor,
    Color? iconBgColor,
  }) {
    final effectiveIconColor = iconColor ?? AppColors.primary;
    final effectiveBgColor =
        iconBgColor ?? AppColors.primary.withValues(alpha: 0.1);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: effectiveBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: effectiveIconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.textPrimaryDark
                            : AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? AppColors.textSecondaryDark
                            : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.textPrimaryDark
                        : AppColors.textPrimaryLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppColors.textSecondaryDark
                        : AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
