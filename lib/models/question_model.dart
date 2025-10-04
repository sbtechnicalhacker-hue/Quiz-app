/// Question model representing individual quiz questions
class QuestionModel {
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  String? userAnswer;
  bool? isCorrect;

  QuestionModel({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    this.userAnswer,
    this.isCorrect,
  });

  /// Create QuestionModel from JSON (Gemini API response)
  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      question: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctAnswer: json['correct_answer'] ?? '',
      explanation: json['explanation'] ?? '',
    );
  }

  /// Convert QuestionModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
      'userAnswer': userAnswer,
      'isCorrect': isCorrect,
    };
  }

  /// Create a copy with updated fields
  QuestionModel copyWith({
    String? question,
    List<String>? options,
    String? correctAnswer,
    String? explanation,
    String? userAnswer,
    bool? isCorrect,
  }) {
    return QuestionModel(
      question: question ?? this.question,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      explanation: explanation ?? this.explanation,
      userAnswer: userAnswer ?? this.userAnswer,
      isCorrect: isCorrect ?? this.isCorrect,
    );
  }

  /// Check if the provided answer is correct
  bool checkAnswer(String answer) {
    isCorrect = answer == correctAnswer;
    userAnswer = answer;
    return isCorrect!;
  }
}
