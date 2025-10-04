import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/quiz_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';

/// Quiz results screen showing performance summary
class QuizResultsScreen extends ConsumerWidget {
  const QuizResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quiz = ref.watch(currentQuizProvider);
    final theme = Theme.of(context);

    if (quiz == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64),
              const SizedBox(height: AppConstants.spacingMd),
              const Text('No quiz results found'),
              const SizedBox(height: AppConstants.spacingMd),
              TextButton(
                onPressed: () => context.go('/dashboard'),
                child: const Text('Go to Dashboard'),
              ),
            ],
          ),
        ),
      );
    }

    final score = quiz.score;
    final totalQuestions = quiz.questions.length;
    final percentage = quiz.percentageScore;
    final grade = _getGrade(percentage);
    final message = _getPerformanceMessage(percentage);

    return WillPopScope(
      onWillPop: () async {
        context.go('/dashboard');
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quiz Results'),
          leading: IconButton(
            icon: const Icon(Icons.home),
            onPressed: () => context.go('/dashboard'),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => _shareResults(quiz.score, quiz.questions.length,
                  quiz.category, percentage),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Score card
              Card(
                color: theme.colorScheme.primary,
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacingXl),
                  child: Column(
                    children: [
                      Text(
                        message,
                        style: AppTextStyles.h2.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      Text(
                        grade,
                        style: const TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingMd),
                      Text(
                        '$score / $totalQuestions',
                        style: AppTextStyles.h1.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppConstants.spacingSm),
                      Text(
                        '${percentage.toStringAsFixed(1)}% Score',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spacingLg),

              // Statistics
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.check_circle,
                      label: 'Correct',
                      value: score.toString(),
                      color: AppColors.success,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingMd),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.cancel,
                      label: 'Incorrect',
                      value: (totalQuestions - score).toString(),
                      color: AppColors.error,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacingLg),

              // Questions review
              Text(
                'Questions Review',
                style: AppTextStyles.h3.copyWith(
                  color: theme.colorScheme.onBackground,
                ),
              ),
              const SizedBox(height: AppConstants.spacingMd),

              ...quiz.questions.asMap().entries.map((entry) {
                final index = entry.key;
                final question = entry.value;
                return _QuestionReviewCard(
                  questionNumber: index + 1,
                  question: question.question,
                  userAnswer: question.userAnswer ?? 'Not answered',
                  correctAnswer: question.correctAnswer,
                  isCorrect: question.isCorrect ?? false,
                  explanation: question.explanation,
                );
              }).toList(),

              const SizedBox(height: AppConstants.spacingLg),

              // Actions
              CustomButton(
                text: 'New Quiz',
                icon: Icons.add_circle_outline,
                onPressed: () {
                  final quizController = ref.read(quizControllerProvider);
                  quizController.startNewQuiz();
                  context.go('/dashboard');
                },
              ),
              const SizedBox(height: AppConstants.spacingMd),
              CustomButton(
                text: 'Retry Quiz',
                icon: Icons.refresh,
                outlined: true,
                onPressed: () {
                  // Generate new quiz with same parameters
                  context.go('/dashboard');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getGrade(double percentage) {
    if (percentage >= 90) return 'A+';
    if (percentage >= 80) return 'A';
    if (percentage >= 70) return 'B';
    if (percentage >= 60) return 'C';
    if (percentage >= 50) return 'D';
    return 'F';
  }

  String _getPerformanceMessage(double percentage) {
    if (percentage >= 90) return 'Outstanding! 🌟';
    if (percentage >= 80) return 'Excellent! 🎉';
    if (percentage >= 70) return 'Good Job! 👍';
    if (percentage >= 60) return 'Keep Practicing! 💪';
    if (percentage >= 50) return 'You Can Do Better! 📚';
    return 'Need More Practice! 📖';
  }

  void _shareResults(
      int score, int total, String category, double percentage) {
    final message = '''
🎓 AI Quiz App Results 🎓

Category: $category
Score: $score/$total (${percentage.toStringAsFixed(1)}%)
Grade: ${_getGrade(percentage)}

${_getPerformanceMessage(percentage)}

Download AI Quiz App to test your knowledge!
''';

    Share.share(message);
  }
}

/// Statistics card widget
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Column(
          children: [
            Icon(icon, color: color, size: AppConstants.iconXl),
            const SizedBox(height: AppConstants.spacingSm),
            Text(
              value,
              style: AppTextStyles.h2.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: AppTextStyles.bodySmall.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Question review card widget
class _QuestionReviewCard extends StatelessWidget {
  final int questionNumber;
  final String question;
  final String userAnswer;
  final String correctAnswer;
  final bool isCorrect;
  final String explanation;

  const _QuestionReviewCard({
    required this.questionNumber,
    required this.question,
    required this.userAnswer,
    required this.correctAnswer,
    required this.isCorrect,
    required this.explanation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingMd),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingSm),
                  decoration: BoxDecoration(
                    color: isCorrect
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  ),
                  child: Icon(
                    isCorrect ? Icons.check_circle : Icons.cancel,
                    color: isCorrect ? AppColors.success : AppColors.error,
                    size: AppConstants.iconMd,
                  ),
                ),
                const SizedBox(width: AppConstants.spacingSm),
                Expanded(
                  child: Text(
                    'Question $questionNumber',
                    style: AppTextStyles.h4.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMd),

            // Question text
            Text(
              question,
              style: AppTextStyles.bodyLarge.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppConstants.spacingMd),

            // Your answer
            _AnswerRow(
              label: 'Your Answer:',
              answer: userAnswer,
              color: isCorrect ? AppColors.success : AppColors.error,
            ),
            const SizedBox(height: AppConstants.spacingSm),

            // Correct answer (if wrong)
            if (!isCorrect)
              _AnswerRow(
                label: 'Correct Answer:',
                answer: correctAnswer,
                color: AppColors.success,
              ),

            // Explanation
            const SizedBox(height: AppConstants.spacingMd),
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingMd),
              decoration: BoxDecoration(
                color: AppColors.info.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: AppColors.info,
                    size: AppConstants.iconMd,
                  ),
                  const SizedBox(width: AppConstants.spacingSm),
                  Expanded(
                    child: Text(
                      explanation,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Answer row widget
class _AnswerRow extends StatelessWidget {
  final String label;
  final String answer;
  final Color color;

  const _AnswerRow({
    required this.label,
    required this.answer,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: theme.colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        const SizedBox(width: AppConstants.spacingSm),
        Expanded(
          child: Text(
            answer,
            style: AppTextStyles.bodyMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
