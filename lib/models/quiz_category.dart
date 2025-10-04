import 'package:flutter/material.dart';

/// Quiz category model with predefined categories
class QuizCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final String description;

  const QuizCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
  });

  /// Predefined quiz categories
  static const List<QuizCategory> categories = [
    QuizCategory(
      id: 'mathematics',
      name: 'Mathematics',
      icon: Icons.calculate,
      color: Color(0xFF6366F1),
      description: 'Numbers, algebra, geometry, and more',
    ),
    QuizCategory(
      id: 'science',
      name: 'Science',
      icon: Icons.science,
      color: Color(0xFF10B981),
      description: 'Physics, chemistry, biology, and astronomy',
    ),
    QuizCategory(
      id: 'history',
      name: 'History',
      icon: Icons.history_edu,
      color: Color(0xFFF59E0B),
      description: 'World history, civilizations, and events',
    ),
    QuizCategory(
      id: 'geography',
      name: 'Geography',
      icon: Icons.public,
      color: Color(0xFF3B82F6),
      description: 'Countries, capitals, landmarks, and maps',
    ),
    QuizCategory(
      id: 'general_knowledge',
      name: 'General Knowledge',
      icon: Icons.lightbulb,
      color: Color(0xFFEC4899),
      description: 'Current affairs, culture, and trivia',
    ),
    QuizCategory(
      id: 'custom',
      name: 'Custom Topic',
      icon: Icons.edit_note,
      color: Color(0xFF8B5CF6),
      description: 'Create your own quiz on any topic',
    ),
  ];

  /// Get category by id
  static QuizCategory? getCategoryById(String id) {
    try {
      return categories.firstWhere((cat) => cat.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get category name by id
  static String getCategoryName(String id) {
    final category = getCategoryById(id);
    return category?.name ?? 'Custom';
  }
}
