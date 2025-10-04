/// User model representing authenticated users in the app
class UserModel {
  final String id;
  final String name;
  final String email;
  final DateTime createdAt;
  final Map<String, int> categoryProgress; // category -> progress percentage

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    this.categoryProgress = const {},
  });

  /// Create UserModel from Firestore document
  factory UserModel.fromFirestore(Map<String, dynamic> data, String id) {
    return UserModel(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      createdAt: data['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(data['createdAt'])
          : DateTime.now(),
      categoryProgress: Map<String, int>.from(data['categoryProgress'] ?? {}),
    );
  }

  /// Convert UserModel to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'categoryProgress': categoryProgress,
    };
  }

  /// Create a copy of UserModel with updated fields
  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    DateTime? createdAt,
    Map<String, int>? categoryProgress,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      categoryProgress: categoryProgress ?? this.categoryProgress,
    );
  }
}
