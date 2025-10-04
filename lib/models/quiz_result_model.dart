import 'question_model.dart';

/// Quiz result model for storing completed quiz data
class QuizResultModel {
  final String id;
  final String userId;
  final String category;
  final String difficulty;
  final String? customTopic;
  final int score;
  final int totalQuestions;
  final double percentageScore;
  final DateTime timestamp;
  final List<QuestionModel> questions;
  final int timeTaken; // in seconds

  QuizResultModel({
    required this.id,
    required this.userId,
    required this.category,
    required this.difficulty,
    this.customTopic,
    required this.score,
    required this.totalQuestions,
    required this.percentageScore,
    required this.timestamp,
    required this.questions,
    required this.timeTaken,
  });

  /// Create QuizResultModel from Firestore document
  factory QuizResultModel.fromFirestore(Map<String, dynamic> data, String id) {
    return QuizResultModel(
      id: id,
      userId: data['userId'] ?? '',
      category: data['category'] ?? '',
      difficulty: data['difficulty'] ?? 'Medium',
      customTopic: data['customTopic'],
      score: data['score'] ?? 0,
      totalQuestions: data['totalQuestions'] ?? 0,
      percentageScore: (data['percentageScore'] ?? 0.0).toDouble(),
      timestamp: data['timestamp'] != null
          ? DateTime.fromMillisecondsSinceEpoch(data['timestamp'])
          : DateTime.now(),
      questions: (data['questions'] as List<dynamic>?)
              ?.map((q) => QuestionModel.fromJson(q))
              .toList() ??
          [],
      timeTaken: data['timeTaken'] ?? 0,
    );
  }

  /// Convert QuizResultModel to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'category': category,
      'difficulty': difficulty,
      'customTopic': customTopic,
      'score': score,
      'totalQuestions': totalQuestions,
      'percentageScore': percentageScore,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'questions': questions.map((q) => q.toJson()).toList(),
      'timeTaken': timeTaken,
    };
  }

  /// Get performance grade based on percentage
  String get grade {
    if (percentageScore >= 90) return 'A+';
    if (percentageScore >= 80) return 'A';
    if (percentageScore >= 70) return 'B';
    if (percentageScore >= 60) return 'C';
    if (percentageScore >= 50) return 'D';
    return 'F';
  }

  /// Get performance message
  String get performanceMessage {
    if (percentageScore >= 90) return 'Outstanding! 🌟';
    if (percentageScore >= 80) return 'Excellent! 🎉';
    if (percentageScore >= 70) return 'Good Job! 👍';
    if (percentageScore >= 60) return 'Keep Practicing! 💪';
    if (percentageScore >= 50) return 'You Can Do Better! 📚';
    return 'Need More Practice! 📖';
  }
}
