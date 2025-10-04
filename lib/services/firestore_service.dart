import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/quiz_model.dart';
import '../models/quiz_result_model.dart';
import '../models/user_model.dart';

/// Service for handling Firestore database operations
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _usersCollection => _firestore.collection('users');
  CollectionReference get _quizResultsCollection =>
      _firestore.collection('quiz_results');
  CollectionReference get _cachedQuizzesCollection =>
      _firestore.collection('cached_quizzes');

  /// Save quiz result to Firestore
  Future<void> saveQuizResult(QuizResultModel result) async {
    try {
      await _quizResultsCollection.doc(result.id).set(result.toFirestore());
    } catch (e) {
      throw Exception('Failed to save quiz result: ${e.toString()}');
    }
  }

  /// Get user's quiz results
  Future<List<QuizResultModel>> getUserQuizResults(String userId) async {
    try {
      final snapshot = await _quizResultsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs
          .map((doc) =>
              QuizResultModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get quiz results: ${e.toString()}');
    }
  }

  /// Get quiz results by category
  Future<List<QuizResultModel>> getQuizResultsByCategory(
    String userId,
    String category,
  ) async {
    try {
      final snapshot = await _quizResultsCollection
          .where('userId', isEqualTo: userId)
          .where('category', isEqualTo: category)
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs
          .map((doc) =>
              QuizResultModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get category results: ${e.toString()}');
    }
  }

  /// Get user statistics
  Future<Map<String, dynamic>> getUserStatistics(String userId) async {
    try {
      final results = await getUserQuizResults(userId);

      if (results.isEmpty) {
        return {
          'totalQuizzes': 0,
          'averageScore': 0.0,
          'bestCategory': 'None',
          'totalCorrectAnswers': 0,
          'totalQuestions': 0,
        };
      }

      // Calculate statistics
      final totalQuizzes = results.length;
      final totalScore =
          results.fold<double>(0, (sum, result) => sum + result.percentageScore);
      final averageScore = totalScore / totalQuizzes;

      // Find best category
      final categoryScores = <String, List<double>>{};
      for (final result in results) {
        categoryScores.putIfAbsent(result.category, () => []);
        categoryScores[result.category]!.add(result.percentageScore);
      }

      String bestCategory = 'None';
      double bestAverage = 0;
      categoryScores.forEach((category, scores) {
        final avg = scores.reduce((a, b) => a + b) / scores.length;
        if (avg > bestAverage) {
          bestAverage = avg;
          bestCategory = category;
        }
      });

      final totalCorrectAnswers =
          results.fold<int>(0, (sum, result) => sum + result.score);
      final totalQuestions =
          results.fold<int>(0, (sum, result) => sum + result.totalQuestions);

      return {
        'totalQuizzes': totalQuizzes,
        'averageScore': averageScore,
        'bestCategory': bestCategory,
        'totalCorrectAnswers': totalCorrectAnswers,
        'totalQuestions': totalQuestions,
        'categoryScores': categoryScores,
      };
    } catch (e) {
      throw Exception('Failed to get statistics: ${e.toString()}');
    }
  }

  /// Update user progress
  Future<void> updateUserProgress(
    String userId,
    String category,
    int progressPercentage,
  ) async {
    try {
      final userDoc = await _usersCollection.doc(userId).get();
      if (!userDoc.exists) {
        throw Exception('User not found');
      }

      final userData = userDoc.data() as Map<String, dynamic>;
      final categoryProgress =
          Map<String, int>.from(userData['categoryProgress'] ?? {});
      categoryProgress[category] = progressPercentage;

      await _usersCollection.doc(userId).update({
        'categoryProgress': categoryProgress,
      });
    } catch (e) {
      throw Exception('Failed to update progress: ${e.toString()}');
    }
  }

  /// Cache a quiz for offline access
  Future<void> cacheQuiz(String userId, QuizModel quiz) async {
    try {
      await _cachedQuizzesCollection.doc(quiz.id).set({
        'userId': userId,
        ...quiz.toFirestore(),
      });
    } catch (e) {
      throw Exception('Failed to cache quiz: ${e.toString()}');
    }
  }

  /// Get cached quizzes
  Future<List<QuizModel>> getCachedQuizzes(String userId) async {
    try {
      final snapshot = await _cachedQuizzesCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(10)
          .get();

      return snapshot.docs
          .map((doc) =>
              QuizModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      throw Exception('Failed to get cached quizzes: ${e.toString()}');
    }
  }

  /// Delete cached quiz
  Future<void> deleteCachedQuiz(String quizId) async {
    try {
      await _cachedQuizzesCollection.doc(quizId).delete();
    } catch (e) {
      throw Exception('Failed to delete cached quiz: ${e.toString()}');
    }
  }

  /// Get recent quiz results stream
  Stream<List<QuizResultModel>> getUserQuizResultsStream(String userId) {
    return _quizResultsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => QuizResultModel.fromFirestore(
                doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  /// Get user data stream
  Stream<UserModel?> getUserDataStream(String userId) {
    return _usersCollection.doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
    });
  }
}
