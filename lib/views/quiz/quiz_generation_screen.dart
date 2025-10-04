import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/quiz_category.dart';
import '../../providers/quiz_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_overlay.dart';

/// Quiz generation screen with customization options
class QuizGenerationScreen extends ConsumerStatefulWidget {
  final QuizCategory category;

  const QuizGenerationScreen({
    super.key,
    required this.category,
  });

  @override
  ConsumerState<QuizGenerationScreen> createState() =>
      _QuizGenerationScreenState();
}

class _QuizGenerationScreenState extends ConsumerState<QuizGenerationScreen> {
  String _selectedDifficulty = 'Medium';
  int _numberOfQuestions = AppConstants.defaultQuestions;
  final _customTopicController = TextEditingController();

  @override
  void dispose() {
    _customTopicController.dispose();
    super.dispose();
  }

  Future<void> _generateQuiz() async {
    try {
      final quizController = ref.read(quizControllerProvider);

      // Determine custom topic
      String? customTopic;
      if (widget.category.id == 'custom' &&
          _customTopicController.text.trim().isNotEmpty) {
        customTopic = _customTopicController.text.trim();
      }

      // Generate quiz
      await quizController.generateQuiz(
        category: widget.category.id,
        difficulty: _selectedDifficulty,
        numberOfQuestions: _numberOfQuestions,
        customTopic: customTopic,
      );

      if (mounted) {
        context.push('/quiz-play');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLoading = ref.watch(quizLoadingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Quiz'),
      ),
      body: LoadingOverlay(
        isLoading: isLoading,
        message: 'Generating quiz questions...\nThis may take a moment.',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Category header
              Card(
                color: widget.category.color.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  child: Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: widget.category.color.withOpacity(0.2),
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusMd),
                        ),
                        child: Icon(
                          widget.category.icon,
                          color: widget.category.color,
                          size: AppConstants.iconXl,
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacingMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.category.name,
                              style: AppTextStyles.h3.copyWith(
                                color: theme.colorScheme.onBackground,
                              ),
                            ),
                            const SizedBox(height: AppConstants.spacingXs),
                            Text(
                              widget.category.description,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: theme.colorScheme.onBackground
                                    .withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXl),

              // Custom topic input (for custom category)
              if (widget.category.id == 'custom') ...[
                CustomTextField(
                  controller: _customTopicController,
                  label: 'Topic',
                  hint: 'Enter your custom topic',
                  prefixIcon: Icons.topic,
                  maxLines: 2,
                ),
                const SizedBox(height: AppConstants.spacingMd),
              ],

              // Difficulty selection
              Text(
                'Difficulty Level',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onBackground,
                ),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingMd,
                  ),
                  child: DropdownButton<String>(
                    value: _selectedDifficulty,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    items: AppConstants.difficultyLevels
                        .map((difficulty) => DropdownMenuItem(
                              value: difficulty,
                              child: Row(
                                children: [
                                  Icon(
                                    _getDifficultyIcon(difficulty),
                                    color: _getDifficultyColor(difficulty),
                                    size: AppConstants.iconMd,
                                  ),
                                  const SizedBox(width: AppConstants.spacingSm),
                                  Text(difficulty),
                                ],
                              ),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedDifficulty = value;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),

              // Number of questions
              Text(
                'Number of Questions: $_numberOfQuestions',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onBackground,
                ),
              ),
              const SizedBox(height: AppConstants.spacingSm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingMd,
                    vertical: AppConstants.spacingSm,
                  ),
                  child: Column(
                    children: [
                      Slider(
                        value: _numberOfQuestions.toDouble(),
                        min: AppConstants.minQuestions.toDouble(),
                        max: AppConstants.maxQuestions.toDouble(),
                        divisions: AppConstants.maxQuestions -
                            AppConstants.minQuestions,
                        label: _numberOfQuestions.toString(),
                        onChanged: (value) {
                          setState(() {
                            _numberOfQuestions = value.round();
                          });
                        },
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${AppConstants.minQuestions} questions',
                            style: AppTextStyles.caption.copyWith(
                              color: theme.colorScheme.onBackground
                                  .withOpacity(0.6),
                            ),
                          ),
                          Text(
                            '${AppConstants.maxQuestions} questions',
                            style: AppTextStyles.caption.copyWith(
                              color: theme.colorScheme.onBackground
                                  .withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXl),

              // Info card
              Card(
                color: AppColors.info.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingMd),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.info,
                        size: AppConstants.iconMd,
                      ),
                      const SizedBox(width: AppConstants.spacingMd),
                      Expanded(
                        child: Text(
                          'AI will generate unique questions based on your selections. Each question has 30 seconds time limit.',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: theme.colorScheme.onBackground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingXl),

              // Generate button
              CustomButton(
                text: 'Generate Quiz',
                icon: Icons.auto_awesome,
                onPressed: _generateQuiz,
                isLoading: isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getDifficultyIcon(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return Icons.sentiment_satisfied;
      case 'Medium':
        return Icons.sentiment_neutral;
      case 'Hard':
        return Icons.sentiment_very_dissatisfied;
      default:
        return Icons.help_outline;
    }
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Easy':
        return AppColors.success;
      case 'Medium':
        return AppColors.warning;
      case 'Hard':
        return AppColors.error;
      default:
        return AppColors.info;
    }
  }
}
