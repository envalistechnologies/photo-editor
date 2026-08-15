import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_section_header.dart';
import '../../../tools/data/tool_registry.dart';
import '../../../tools/models/tool_definition.dart';
import '../../../history/models/history_session.dart';
import '../../../history/models/history_enums.dart';
import '../../../history/repositories/local_history_repository.dart';
import '../../../history/presentation/screens/history_screen.dart';
import '../../../history/presentation/screens/history_detail_screen.dart';

import '../../../monetization/presentation/widgets/app_banner_ad.dart';
import '../../../monetization/presentation/widgets/compact_native_ad.dart';

import '../widgets/home_header.dart';
import '../widgets/tool_search_bar.dart';
import '../widgets/featured_tool_card.dart';
import '../widgets/popular_tools_grid.dart';
import '../widgets/tool_card.dart';
import '../widgets/recent_activity_item.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onNavigateToTools;

  const HomeScreen({super.key, this.onNavigateToTools});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<ToolDefinition> _filteredTools = [];
  List<HistorySession> _recentSessions = [];
  bool _isLoadingHistory = true;

  @override
  void initState() {
    super.initState();
    _filteredTools = ToolRegistry.tools;
    _loadRecentHistory();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRecentHistory() async {
    try {
      final sessions = await LocalHistoryRepository.instance.getRecentSessions(
        5,
      );
      setState(() {
        _recentSessions = sessions;
        _isLoadingHistory = false;
      });
    } catch (_) {
      setState(() => _isLoadingHistory = false);
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredTools = ToolRegistry.tools;
      } else {
        _filteredTools = ToolRegistry.tools
            .where(
              (t) =>
                  t.title.toLowerCase().contains(query.toLowerCase()) ||
                  t.subtitle.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
      }
    });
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
    final isSearching = _searchController.text.isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadRecentHistory,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s16,
              vertical: AppSpacing.s12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header
                const HomeHeader(),
                const SizedBox(height: 16),

                // 2. Search Bar
                ToolSearchBar(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                ),
                const SizedBox(height: 20),

                if (isSearching) ...[
                  // Search Results
                  AppSectionHeader(
                    title: 'Search Results (${_filteredTools.length})',
                  ),
                  const SizedBox(height: 12),
                  if (_filteredTools.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Center(
                        child: Text(
                          'No tools found',
                          style: TextStyle(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                          ),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _filteredTools.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisExtent: 70,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                      itemBuilder: (context, index) {
                        final tool = _filteredTools[index];
                        return ToolCard(
                          tool: tool,
                          onTap: () {
                            if (tool.route == '/select_photos') {
                              Navigator.pushNamed(
                                context,
                                '/select_photos',
                                arguments: tool,
                              );
                            } else {
                              Navigator.pushNamed(
                                context,
                                tool.route,
                                arguments: tool,
                              );
                            }
                          },
                        );
                      },
                    ),
                ] else ...[
                  // Normal Home View
                  // 3. Featured Card (Compress Image)
                  const FeaturedToolCard(),
                  const SizedBox(height: 20),

                  // 4. Popular Tools Grid
                  PopularToolsGrid(
                    onSeeAll: () => widget.onNavigateToTools?.call(),
                  ),
                  const SizedBox(height: 20),

                  // Native Ad Feed Component
                  const CompactNativeAd(),
                  const SizedBox(height: 12),

                  // 5. Recent Activity Section
                  _buildRecentActivitySection(context, isDark),
                  const SizedBox(height: 20),

                  // Bottom Adaptive Banner
                  const Center(child: AppBannerAd()),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivitySection(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Recent Activity',
          actionText: 'See All',
          onActionPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (ctx) => const HistoryScreen()),
            );
            _loadRecentHistory();
          },
        ),
        const SizedBox(height: 12),
        if (_isLoadingHistory)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else if (_recentSessions.isEmpty)
          _buildEmptyHistory(isDark)
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _recentSessions.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final session = _recentSessions[index];
              return RecentActivityItem(
                filename:
                    '${session.operationType.title} • ${session.successCount} item(s)',
                originalSize: _formatBytes(session.totalOriginalBytes),
                compressedSize: _formatBytes(session.totalOutputBytes),
                percentageSaved:
                    '${session.savingsPercentage.toStringAsFixed(1)}%',
                timeAgo: _formatTimeAgo(session.createdAt),
                icon: session.operationType == HistoryOperationType.imageToPdf
                    ? Icons.picture_as_pdf_outlined
                    : Icons.image_outlined,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (ctx) =>
                          HistoryDetailScreen(sessionId: session.id),
                    ),
                  );
                  _loadRecentHistory();
                },
              );
            },
          ),
      ],
    );
  }

  Widget _buildEmptyHistory(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceElevatedDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.history_toggle_off,
            size: 36,
            color: isDark
                ? AppColors.textSecondaryDark
                : AppColors.textSecondaryLight,
          ),
          const SizedBox(height: 8),
          Text(
            'No recent activity',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Images you process will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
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
