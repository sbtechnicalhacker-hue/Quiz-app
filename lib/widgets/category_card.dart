import 'package:flutter/material.dart';
import '../models/quiz_category.dart';
import '../utils/constants.dart';

/// Card widget for displaying quiz categories
class CategoryCard extends StatelessWidget {
  final QuizCategory category;
  final int? progress;
  final int? availableQuizzes;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    this.progress,
    this.availableQuizzes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: category.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                ),
                child: Icon(
                  category.icon,
                  color: category.color,
                  size: AppConstants.iconLg,
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),

              // Category name
              Text(
                category.name,
                style: AppTextStyles.h4.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppConstants.spacingSm),

              // Description
              Text(
                category.description,
                style: AppTextStyles.bodySmall.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),

              // Progress bar
              if (progress != null) ...[
                const SizedBox(height: AppConstants.spacingSm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  child: LinearProgressIndicator(
                    value: progress! / 100,
                    backgroundColor: category.color.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation(category.color),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXs),
                Text(
                  '$progress% Complete',
                  style: AppTextStyles.caption.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
              ],

              // Available quizzes
              if (availableQuizzes != null) ...[
                const SizedBox(height: AppConstants.spacingXs),
                Row(
                  children: [
                    Icon(
                      Icons.quiz_outlined,
                      size: AppConstants.iconSm,
                      color: theme.colorScheme.onSurface.withOpacity(0.6),
                    ),
                    const SizedBox(width: AppConstants.spacingXs),
                    Text(
                      '$availableQuizzes Quizzes',
                      style: AppTextStyles.caption.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
