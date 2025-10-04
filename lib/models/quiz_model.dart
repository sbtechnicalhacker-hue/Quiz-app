import 'question_model.dart';

/// Quiz model representing a complete quiz with multiple questions
class QuizModel {
  final String id;
  final String category;
  final String difficulty;
  final String? customTopic;
  final List<QuestionModel> questions;
  final DateTime createdAt;
  int currentQuestionIndex;
  int score;

  QuizModel({
    required this.id,
    required this.category,
    required this.difficulty,
    this.customTopic,
    required this.questions,
    required this.createdAt,
    this.currentQuestionIndex = 0,
    this.score = 0,
  });

  /// Create QuizModel from Firestore document
  factory QuizModel.fromFirestore(Map<String, dynamic> data, String id) {
    return QuizModel(
      id: id,
      category: data['category'] ?? '',
      difficulty: data['difficulty'] ?? 'Medium',
      customTopic: data['customTopic'],
      questions: (data['questions'] as List<dynamic>?)
              ?.map((q) => QuestionModel.fromJson(q))
              .toList() ??
          [],
      createdAt: data['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(data['createdAt'])
          : DateTime.now(),
      currentQuestionIndex: data['currentQuestionIndex'] ?? 0,
      score: data['score'] ?? 0,
    );
  }

  /// Convert QuizModel to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'category': category,
      'difficulty': difficulty,
      'customTopic': customTopic,
      'questions': questions.map((q) => q.toJson()).toList(),
      'createdAt': createdAt.millisecondsSinceEpoch,
      'currentQuestionIndex': currentQuestionIndex,
      'score': score,
    };
  }

  /// Get the current question
  QuestionModel? get currentQuestion {
    if (currentQuestionIndex < questions.length) {
      return questions[currentQuestionIndex];
    }
    return null;
  }

  /// Move to the next question
  bool nextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      currentQuestionIndex++;
      return true;
    }
    return false;
  }

  /// Check if quiz is completed
  bool get isCompleted => currentQuestionIndex >= questions.length;

  /// Get quiz completion percentage
  double get progress =>
      questions.isEmpty ? 0 : (currentQuestionIndex / questions.length) * 100;

  /// Calculate final score
  int calculateScore() {
    score = questions.where((q) => q.isCorrect == true).length;
    return score;
  }

  /// Get percentage score
  double get percentageScore =>
      questions.isEmpty ? 0 : (score / questions.length) * 100;

  /// Create a copy with updated fields
  QuizModel copyWith({
    String? id,
    String? category,
    String? difficulty,
    String? customTopic,
    List<QuestionModel>? questions,
    DateTime? createdAt,
    int? currentQuestionIndex,
    int? score,
  }) {
    return QuizModel(
      id: id ?? this.id,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      customTopic: customTopic ?? this.customTopic,
      questions: questions ?? this.questions,
      createdAt: createdAt ?? this.createdAt,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      score: score ?? this.score,
    );
  }
}
