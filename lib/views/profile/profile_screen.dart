import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/auth_provider.dart';
import '../../providers/quiz_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';

/// Profile screen showing user statistics and settings
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final statisticsAsync = ref.watch(userStatisticsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showLogoutDialog(context, ref),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(userStatisticsProvider);
          ref.invalidate(currentUserProvider);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User info card
              Card(
                color: theme.colorScheme.primary,
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: Colors.white,
                        child: Text(
                          user != null ? Helpers.getInitials(user.name) : 'U',
                          style: AppTextStyles.h1.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      Text(
                        user?.name ?? 'User',
                        style: AppTextStyles.h2.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingXs),
                      Text(
                        user?.email ?? '',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      Text(
                        'Member since ${user != null ? Helpers.formatDate(user.createdAt) : 'N/A'}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),

              // Statistics
              statisticsAsync.when(
                data: (stats) => _buildStatistics(stats, theme),
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppConstants.spacingXl),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (error, stack) => Center(
                  child: Text('Error loading statistics: $error'),
                ),
              ),

              const SizedBox(height: AppConstants.spacingLg),

              // Recent quizzes
              _buildRecentQuizzes(ref, theme),

              const SizedBox(height: AppConstants.spacingLg),

              // Account actions
              Text(
                'Account',
                style: AppTextStyles.h3.copyWith(
                  color: theme.colorScheme.onBackground,
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),

              CustomButton(
                text: 'Sign Out',
                icon: Icons.logout,
                backgroundColor: AppColors.error,
                onPressed: () => _showLogoutDialog(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatistics(Map<String, dynamic> stats, ThemeData theme) {
    final totalQuizzes = stats['totalQuizzes'] ?? 0;
    final averageScore = (stats['averageScore'] ?? 0.0) as double;
    final bestCategory = stats['bestCategory'] ?? 'None';
    final totalCorrect = stats['totalCorrectAnswers'] ?? 0;
    final totalQuestions = stats['totalQuestions'] ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistics',
          style: AppTextStyles.h3.copyWith(
            color: theme.colorScheme.onBackground,
          ),
        ),
        const SizedBox(height: AppConstants.spacingMd),

        // Stats grid
        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.quiz,
                label: 'Total Quizzes',
                value: totalQuizzes.toString(),
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppConstants.spacingMd),
            Expanded(
              child: _StatCard(
                icon: Icons.score,
                label: 'Avg Score',
                value: '${averageScore.toStringAsFixed(1)}%',
                color: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingMd),

        Row(
          children: [
            Expanded(
              child: _StatCard(
                icon: Icons.star,
                label: 'Best Category',
                value: bestCategory,
                color: AppColors.warning,
                isText: true,
              ),
            ),
            const SizedBox(width: AppConstants.spacingMd),
            Expanded(
              child: _StatCard(
                icon: Icons.check_circle,
                label: 'Correct Answers',
                value: '$totalCorrect/$totalQuestions',
                color: AppColors.info,
              ),
            ),
          ],
        ),

        // Performance chart (if has data)
        if (totalQuizzes > 0) ...[
          const SizedBox(height: AppConstants.spacingLg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Performance by Category',
                    style: AppTextStyles.h4.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingMd),
                  SizedBox(
                    height: 200,
                    child: _buildPerformanceChart(
                        stats['categoryScores'] as Map<String, List<double>>?),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPerformanceChart(Map<String, List<double>>? categoryScores) {
    if (categoryScores == null || categoryScores.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    final categories = categoryScores.keys.toList();
    final averages = categories
        .map((cat) {
          final scores = categoryScores[cat]!;
          return scores.reduce((a, b) => a + b) / scores.length;
        })
        .toList();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: 100,
        barGroups: List.generate(
          categories.length,
          (index) => BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: averages[index],
                color: AppColors.primary,
                width: 20,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}%',
                  style: AppTextStyles.caption,
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= categories.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    Helpers.truncateText(categories[value.toInt()], 10),
                    style: AppTextStyles.caption,
                  ),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 25,
        ),
        borderData: FlBorderData(show: false),
      ),
    );
  }

  Widget _buildRecentQuizzes(WidgetRef ref, ThemeData theme) {
    final recentQuizzesAsync = ref.watch(userQuizResultsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Quizzes',
              style: AppTextStyles.h3.copyWith(
                color: theme.colorScheme.onBackground,
              ),
            ),
            TextButton(
              onPressed: () {
                // Navigate to full history
              },
              child: const Text('See All'),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.spacingMd),

        recentQuizzesAsync.when(
          data: (results) {
            if (results.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.quiz_outlined,
                          size: 48,
                          color: theme.colorScheme.onSurface.withOpacity(0.3),
                        ),
                        const SizedBox(height: AppConstants.spacingMd),
                        Text(
                          'No quizzes taken yet',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Column(
              children: results.take(5).map((result) {
                return Card(
                  margin:
                      const EdgeInsets.only(bottom: AppConstants.spacingMd),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          _getScoreColor(result.percentageScore).withOpacity(0.1),
                      child: Text(
                        '${result.percentageScore.round()}%',
                        style: TextStyle(
                          color: _getScoreColor(result.percentageScore),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    title: Text(
                      result.category,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${result.score}/${result.totalQuestions} • ${Helpers.formatDate(result.timestamp)}',
                      style: AppTextStyles.bodySmall,
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingSm,
                        vertical: AppConstants.spacingXs,
                      ),
                      decoration: BoxDecoration(
                        color: _getScoreColor(result.percentageScore)
                            .withOpacity(0.1),
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusSm),
                      ),
                      child: Text(
                        result.grade,
                        style: TextStyle(
                          color: _getScoreColor(result.percentageScore),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Text('Error: $error'),
        ),
      ],
    );
  }

  Color _getScoreColor(double percentage) {
    if (percentage >= 80) return AppColors.success;
    if (percentage >= 60) return AppColors.warning;
    return AppColors.error;
  }

  Future<void> _showLogoutDialog(BuildContext context, WidgetRef ref) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (shouldLogout == true && context.mounted) {
      final authController = ref.read(authControllerProvider);
      await authController.signOut();
      if (context.mounted) {
        context.go('/login');
      }
    }
  }
}

/// Statistics card widget
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool isText;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.isText = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Column(
          children: [
            Icon(icon, color: color, size: AppConstants.iconLg),
            const SizedBox(height: AppConstants.spacingSm),
            Text(
              value,
              style: (isText
                      ? AppTextStyles.bodyMedium
                      : AppTextStyles.h3)
                  .copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppConstants.spacingXs),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
