import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/quiz_model.dart';
import '../models/quiz_result_model.dart';
import '../models/question_model.dart';
import '../services/gemini_service.dart';
import '../services/firestore_service.dart';
import 'auth_provider.dart';

/// Provider for GeminiService
final geminiServiceProvider = Provider<GeminiService>((ref) {
  // In production, load API key from environment or secure storage
  const apiKey = String.fromEnvironment('GEMINI_API_KEY', 
      defaultValue: 'your_gemini_api_key_here');
  return GeminiService(apiKey: apiKey);
});

/// Provider for FirestoreService
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

/// Provider for current quiz state
final currentQuizProvider = StateProvider<QuizModel?>((ref) => null);

/// Provider for quiz loading state
final quizLoadingProvider = StateProvider<bool>((ref) => false);

/// Provider for quiz error
final quizErrorProvider = StateProvider<String?>((ref) => null);

/// Provider for quiz generation parameters
final quizParamsProvider = StateProvider<Map<String, dynamic>>((ref) => {
      'category': 'general_knowledge',
      'difficulty': 'Medium',
      'numberOfQuestions': 10,
      'customTopic': '',
    });

/// Provider for user quiz results
final userQuizResultsProvider = StreamProvider<List<QuizResultModel>>((ref) {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return Stream.value([]);
  }

  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getUserQuizResultsStream(user.uid);
});

/// Provider for user statistics
final userStatisticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return {
      'totalQuizzes': 0,
      'averageScore': 0.0,
      'bestCategory': 'None',
      'totalCorrectAnswers': 0,
      'totalQuestions': 0,
    };
  }

  final firestoreService = ref.watch(firestoreServiceProvider);
  return await firestoreService.getUserStatistics(user.uid);
});

/// Provider for cached quizzes
final cachedQuizzesProvider = FutureProvider<List<QuizModel>>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    return [];
  }

  final firestoreService = ref.watch(firestoreServiceProvider);
  return await firestoreService.getCachedQuizzes(user.uid);
});

/// Quiz controller provider
final quizControllerProvider = Provider<QuizController>((ref) {
  return QuizController(ref);
});

/// Quiz controller for managing quiz operations
class QuizController {
  final Ref _ref;

  QuizController(this._ref);

  GeminiService get _geminiService => _ref.read(geminiServiceProvider);
  FirestoreService get _firestoreService => _ref.read(firestoreServiceProvider);

  /// Generate a new quiz
  Future<QuizModel> generateQuiz({
    required String category,
    required String difficulty,
    required int numberOfQuestions,
    String? customTopic,
  }) async {
    try {
      _ref.read(quizLoadingProvider.notifier).state = true;
      _ref.read(quizErrorProvider.notifier).state = null;

      // Determine the topic
      String topic = customTopic?.isNotEmpty == true ? customTopic! : category;

      // Generate questions using Gemini
      final questions = await _geminiService.generateQuestions(
        topic: topic,
        difficulty: difficulty,
        numberOfQuestions: numberOfQuestions,
      );

      // Create quiz model
      final quiz = QuizModel(
        id: const Uuid().v4(),
        category: category,
        difficulty: difficulty,
        customTopic: customTopic,
        questions: questions,
        createdAt: DateTime.now(),
      );

      // Cache quiz for offline access
      final user = _ref.read(authStateProvider).value;
      if (user != null) {
        await _firestoreService.cacheQuiz(user.uid, quiz);
      }

      // Set as current quiz
      _ref.read(currentQuizProvider.notifier).state = quiz;

      return quiz;
    } catch (e) {
      _ref.read(quizErrorProvider.notifier).state = e.toString();
      rethrow;
    } finally {
      _ref.read(quizLoadingProvider.notifier).state = false;
    }
  }

  /// Answer a question in the current quiz
  void answerQuestion(String answer) {
    final quiz = _ref.read(currentQuizProvider);
    if (quiz == null || quiz.currentQuestion == null) return;

    final question = quiz.currentQuestion!;
    question.checkAnswer(answer);

    if (question.isCorrect == true) {
      quiz.score++;
    }

    _ref.read(currentQuizProvider.notifier).state = quiz.copyWith();
  }

  /// Move to next question
  bool nextQuestion() {
    final quiz = _ref.read(currentQuizProvider);
    if (quiz == null) return false;

    final hasNext = quiz.nextQuestion();
    _ref.read(currentQuizProvider.notifier).state = quiz.copyWith();

    return hasNext;
  }

  /// Complete the quiz and save results
  Future<QuizResultModel> completeQuiz(int timeTaken) async {
    final quiz = _ref.read(currentQuizProvider);
    final user = _ref.read(authStateProvider).value;

    if (quiz == null || user == null) {
      throw Exception('Quiz or user not found');
    }

    try {
      quiz.calculateScore();

      final result = QuizResultModel(
        id: const Uuid().v4(),
        userId: user.uid,
        category: quiz.category,
        difficulty: quiz.difficulty,
        customTopic: quiz.customTopic,
        score: quiz.score,
        totalQuestions: quiz.questions.length,
        percentageScore: quiz.percentageScore,
        timestamp: DateTime.now(),
        questions: quiz.questions,
        timeTaken: timeTaken,
      );

      // Save result to Firestore
      await _firestoreService.saveQuizResult(result);

      // Update user progress
      final progressPercentage = result.percentageScore.round();
      await _firestoreService.updateUserProgress(
        user.uid,
        quiz.category,
        progressPercentage,
      );

      return result;
    } catch (e) {
      throw Exception('Failed to complete quiz: ${e.toString()}');
    }
  }

  /// Start a new quiz
  void startNewQuiz() {
    _ref.read(currentQuizProvider.notifier).state = null;
    _ref.read(quizErrorProvider.notifier).state = null;
  }

  /// Load a cached quiz
  void loadCachedQuiz(QuizModel quiz) {
    _ref.read(currentQuizProvider.notifier).state = quiz;
  }

  /// Delete a cached quiz
  Future<void> deleteCachedQuiz(String quizId) async {
    try {
      await _firestoreService.deleteCachedQuiz(quizId);
    } catch (e) {
      throw Exception('Failed to delete quiz: ${e.toString()}');
    }
  }
}
