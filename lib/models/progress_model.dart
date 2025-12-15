class ProgressModel {
  final String materiId;
  final double progress; // 0.0 to 1.0
  final List<String> completedSubMateris;
  final DateTime? lastAccessedAt;
  final DateTime? completedAt;

  ProgressModel({
    required this.materiId,
    this.progress = 0.0,
    this.completedSubMateris = const [],
    this.lastAccessedAt,
    this.completedAt,
  });

  bool get isCompleted => progress >= 1.0;

  factory ProgressModel.fromJson(Map<String, dynamic> json) {
    return ProgressModel(
      materiId: json['materiId'] as String,
      progress: (json['progress'] as num).toDouble(),
      completedSubMateris: List<String>.from(json['completedSubMateris'] ?? []),
      lastAccessedAt: json['lastAccessedAt'] != null
          ? DateTime.parse(json['lastAccessedAt'] as String)
          : null,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'materiId': materiId,
      'progress': progress,
      'completedSubMateris': completedSubMateris,
      'lastAccessedAt': lastAccessedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  ProgressModel copyWith({
    String? materiId,
    double? progress,
    List<String>? completedSubMateris,
    DateTime? lastAccessedAt,
    DateTime? completedAt,
  }) {
    return ProgressModel(
      materiId: materiId ?? this.materiId,
      progress: progress ?? this.progress,
      completedSubMateris: completedSubMateris ?? this.completedSubMateris,
      lastAccessedAt: lastAccessedAt ?? this.lastAccessedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

class OverallProgressModel {
  final int totalMateris;
  final int completedMateris;
  final int totalQuizzes;
  final int completedQuizzes;
  final int totalPoints;
  final double overallProgress;

  OverallProgressModel({
    required this.totalMateris,
    required this.completedMateris,
    required this.totalQuizzes,
    required this.completedQuizzes,
    required this.totalPoints,
    required this.overallProgress,
  });

  factory OverallProgressModel.initial() {
    return OverallProgressModel(
      totalMateris: 0,
      completedMateris: 0,
      totalQuizzes: 0,
      completedQuizzes: 0,
      totalPoints: 0,
      overallProgress: 0.0,
    );
  }
}
