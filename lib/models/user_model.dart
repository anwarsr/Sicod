class UserModel {
  final String id;
  final String name;
  final String? avatarUrl;
  final DateTime createdAt;
  final int totalPoints;
  final int level;
  final List<String> completedMaterials;
  final List<String> completedQuizzes;
  final Map<String, int> quizScores;

  UserModel({
    required this.id,
    required this.name,
    this.avatarUrl,
    required this.createdAt,
    this.totalPoints = 0,
    this.level = 1,
    this.completedMaterials = const [],
    this.completedQuizzes = const [],
    this.quizScores = const {},
  });

  factory UserModel.initial(String name) {
    return UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      createdAt: DateTime.now(),
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      totalPoints: json['totalPoints'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
      completedMaterials: List<String>.from(json['completedMaterials'] ?? []),
      completedQuizzes: List<String>.from(json['completedQuizzes'] ?? []),
      quizScores: Map<String, int>.from(json['quizScores'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'avatarUrl': avatarUrl,
      'createdAt': createdAt.toIso8601String(),
      'totalPoints': totalPoints,
      'level': level,
      'completedMaterials': completedMaterials,
      'completedQuizzes': completedQuizzes,
      'quizScores': quizScores,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    DateTime? createdAt,
    int? totalPoints,
    int? level,
    List<String>? completedMaterials,
    List<String>? completedQuizzes,
    Map<String, int>? quizScores,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      totalPoints: totalPoints ?? this.totalPoints,
      level: level ?? this.level,
      completedMaterials: completedMaterials ?? this.completedMaterials,
      completedQuizzes: completedQuizzes ?? this.completedQuizzes,
      quizScores: quizScores ?? this.quizScores,
    );
  }
}
