import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/question_model.dart';
import '../../providers/quiz_provider.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';

/// Quiz play screen with timer and answer selection
class QuizPlayScreen extends ConsumerStatefulWidget {
  const QuizPlayScreen({super.key});

  @override
  ConsumerState<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends ConsumerState<QuizPlayScreen> {
  Timer? _timer;
  int _timeRemaining = AppConstants.questionTimeLimit;
  String? _selectedAnswer;
  bool _isAnswered = false;
  bool _showExplanation = false;
  int _totalTimeTaken = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timeRemaining = AppConstants.questionTimeLimit;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining > 0) {
        setState(() {
          _timeRemaining--;
          _totalTimeTaken++;
        });
      } else {
        _handleTimeout();
      }
    });
  }

  void _handleTimeout() {
    _timer?.cancel();
    if (!_isAnswered) {
      setState(() {
        _isAnswered = true;
        _showExplanation = true;
      });
      _autoNextQuestion();
    }
  }

  void _handleAnswerSelection(String answer) {
    if (_isAnswered) return;

    _timer?.cancel();

    final quizController = ref.read(quizControllerProvider);
    quizController.answerQuestion(answer);

    setState(() {
      _selectedAnswer = answer;
      _isAnswered = true;
      _showExplanation = true;
    });

    _autoNextQuestion();
  }

  void _autoNextQuestion() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _nextQuestion();
      }
    });
  }

  void _nextQuestion() {
    final quizController = ref.read(quizControllerProvider);
    final hasNext = quizController.nextQuestion();

    if (hasNext) {
      setState(() {
        _selectedAnswer = null;
        _isAnswered = false;
        _showExplanation = false;
      });
      _startTimer();
    } else {
      _completeQuiz();
    }
  }

  Future<void> _completeQuiz() async {
    _timer?.cancel();

    try {
      final quizController = ref.read(quizControllerProvider);
      await quizController.completeQuiz(_totalTimeTaken);

      if (mounted) {
        context.go('/quiz-results');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quiz = ref.watch(currentQuizProvider);
    final theme = Theme.of(context);

    if (quiz == null || quiz.currentQuestion == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64),
              const SizedBox(height: AppConstants.spacingMd),
              const Text('Quiz not found'),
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

    final currentQuestion = quiz.currentQuestion!;
    final questionNumber = quiz.currentQuestionIndex + 1;
    final totalQuestions = quiz.questions.length;
    final progress = questionNumber / totalQuestions;

    return WillPopScope(
      onWillPop: () async {
        final shouldPop = await _showExitDialog(context);
        return shouldPop ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Question $questionNumber of $totalQuestions'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () async {
              final shouldExit = await _showExitDialog(context);
              if (shouldExit == true && mounted) {
                context.go('/dashboard');
              }
            },
          ),
        ),
        body: Column(
          children: [
            // Progress bar
            LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.spacingLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Timer
                    _buildTimer(theme),
                    const SizedBox(height: AppConstants.spacingLg),

                    // Question card
                    _buildQuestionCard(currentQuestion, theme),
                    const SizedBox(height: AppConstants.spacingLg),

                    // Options
                    ...currentQuestion.options.map((option) {
                      return _buildOptionCard(
                        option,
                        currentQuestion,
                        theme,
                      );
                    }).toList(),

                    // Explanation
                    if (_showExplanation) ...[
                      const SizedBox(height: AppConstants.spacingLg),
                      _buildExplanation(currentQuestion, theme),
                    ],
                  ],
                ),
              ),
            ),

            // Next button (appears after answering)
            if (_isAnswered)
              Padding(
                padding: const EdgeInsets.all(AppConstants.spacingLg),
                child: ElevatedButton(
                  onPressed: _nextQuestion,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppConstants.spacingMd,
                    ),
                  ),
                  child: Text(
                    quiz.currentQuestionIndex < quiz.questions.length - 1
                        ? 'Next Question'
                        : 'See Results',
                    style: AppTextStyles.button,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimer(ThemeData theme) {
    final isLowTime = _timeRemaining <= 10;

    return Card(
      color: isLowTime
          ? AppColors.error.withOpacity(0.1)
          : theme.colorScheme.primary.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.timer,
              color: isLowTime ? AppColors.error : theme.colorScheme.primary,
              size: AppConstants.iconLg,
            ),
            const SizedBox(width: AppConstants.spacingSm),
            Text(
              Helpers.getTimeRemaining(_timeRemaining),
              style: AppTextStyles.h2.copyWith(
                color: isLowTime ? AppColors.error : theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionCard(QuestionModel question, ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingLg),
        child: Text(
          question.question,
          style: AppTextStyles.h3.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard(
    String option,
    QuestionModel question,
    ThemeData theme,
  ) {
    final isSelected = _selectedAnswer == option;
    final isCorrect = question.correctAnswer == option;
    final showResult = _isAnswered;

    Color? backgroundColor;
    Color? borderColor;
    IconData? icon;

    if (showResult) {
      if (isCorrect) {
        backgroundColor = AppColors.success.withOpacity(0.1);
        borderColor = AppColors.success;
        icon = Icons.check_circle;
      } else if (isSelected && !isCorrect) {
        backgroundColor = AppColors.error.withOpacity(0.1);
        borderColor = AppColors.error;
        icon = Icons.cancel;
      }
    } else if (isSelected) {
      backgroundColor = theme.colorScheme.primary.withOpacity(0.1);
      borderColor = theme.colorScheme.primary;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingMd),
      child: Material(
        color: backgroundColor ?? theme.cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        child: InkWell(
          onTap: () => _handleAnswerSelection(option),
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          child: Container(
            padding: const EdgeInsets.all(AppConstants.spacingMd),
            decoration: BoxDecoration(
              border: Border.all(
                color: borderColor ?? theme.dividerColor,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    option,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                  ),
                ),
                if (icon != null)
                  Icon(
                    icon,
                    color: isCorrect ? AppColors.success : AppColors.error,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExplanation(QuestionModel question, ThemeData theme) {
    return Card(
      color: AppColors.info.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: AppColors.info,
                  size: AppConstants.iconMd,
                ),
                const SizedBox(width: AppConstants.spacingSm),
                Text(
                  'Explanation',
                  style: AppTextStyles.h4.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSm),
            Text(
              question.explanation,
              style: AppTextStyles.bodyMedium.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showExitDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Quiz?'),
        content: const Text(
          'Are you sure you want to exit? Your progress will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }
}
