import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/question_model.dart';

/// Service for generating quiz questions using Google Gemini AI
class GeminiService {
  late final GenerativeModel _model;
  final String apiKey;

  GeminiService({required this.apiKey}) {
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: apiKey,
    );
  }

  /// Generate quiz questions based on topic, difficulty, and number of questions
  Future<List<QuestionModel>> generateQuestions({
    required String topic,
    required String difficulty,
    required int numberOfQuestions,
  }) async {
    try {
      final prompt = _buildPrompt(
        topic: topic,
        difficulty: difficulty,
        numberOfQuestions: numberOfQuestions,
      );

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null || response.text!.isEmpty) {
        throw Exception('No response from Gemini API');
      }

      return _parseQuestions(response.text!);
    } catch (e) {
      throw Exception('Failed to generate questions: ${e.toString()}');
    }
  }

  /// Build the prompt for Gemini API
  String _buildPrompt({
    required String topic,
    required String difficulty,
    required int numberOfQuestions,
  }) {
    return '''
Generate a quiz with exactly $numberOfQuestions multiple-choice questions about $topic at $difficulty level.

Requirements:
1. Each question must have exactly 4 options
2. Only one option should be correct
3. Include a brief explanation for the correct answer
4. Make questions progressively challenging
5. Ensure questions are educational and factually accurate

Format your response as a JSON array ONLY. Do not include any markdown, code blocks, or additional text.
Use this exact structure:

[
  {
    "question": "Question text here?",
    "options": ["Option 1", "Option 2", "Option 3", "Option 4"],
    "correct_answer": "Exact text of the correct option",
    "explanation": "Brief explanation of why this answer is correct"
  }
]

Return ONLY the JSON array, nothing else.
''';
  }

  /// Parse the JSON response from Gemini into QuestionModel list
  List<QuestionModel> _parseQuestions(String responseText) {
    try {
      // Clean the response text
      String cleanedText = responseText.trim();

      // Remove markdown code blocks if present
      if (cleanedText.startsWith('```json')) {
        cleanedText = cleanedText.substring(7);
      } else if (cleanedText.startsWith('```')) {
        cleanedText = cleanedText.substring(3);
      }

      if (cleanedText.endsWith('```')) {
        cleanedText = cleanedText.substring(0, cleanedText.length - 3);
      }

      cleanedText = cleanedText.trim();

      // Parse JSON
      final List<dynamic> jsonList = jsonDecode(cleanedText);

      // Convert to QuestionModel list
      final questions = jsonList
          .map((json) => QuestionModel.fromJson(json as Map<String, dynamic>))
          .toList();

      if (questions.isEmpty) {
        throw Exception('No questions generated');
      }

      // Validate questions
      for (final question in questions) {
        if (question.question.isEmpty) {
          throw Exception('Invalid question: empty question text');
        }
        if (question.options.length != 4) {
          throw Exception(
              'Invalid question: must have exactly 4 options, got ${question.options.length}');
        }
        if (question.correctAnswer.isEmpty) {
          throw Exception('Invalid question: empty correct answer');
        }
        if (!question.options.contains(question.correctAnswer)) {
          throw Exception(
              'Invalid question: correct answer not in options list');
        }
      }

      return questions;
    } on FormatException catch (e) {
      throw Exception('Failed to parse JSON response: ${e.message}');
    } catch (e) {
      throw Exception('Failed to parse questions: ${e.toString()}');
    }
  }

  /// Get difficulty-based instructions for question generation
  String _getDifficultyInstructions(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return 'Questions should be basic and suitable for beginners. Focus on fundamental concepts and simple recall.';
      case 'medium':
        return 'Questions should require understanding and application of concepts. Include some problem-solving.';
      case 'hard':
        return 'Questions should be challenging and require deep understanding, analysis, and critical thinking.';
      default:
        return 'Questions should be at a moderate difficulty level.';
    }
  }

  /// Validate API key
  static bool isValidApiKey(String apiKey) {
    return apiKey.isNotEmpty && apiKey.length > 20;
  }

  /// Test API connection
  Future<bool> testConnection() async {
    try {
      final content = [Content.text('Hello')];
      final response = await _model.generateContent(content);
      return response.text != null;
    } catch (e) {
      return false;
    }
  }
}
