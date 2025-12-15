import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import 'auth_provider.dart';

final databaseService = DatabaseService();

// Progress State Notifier
class ProgressNotifier extends StateNotifier<List<ProgressModel>> {
  final String? userId;
  
  ProgressNotifier(this.userId) : super([]) {
    if (userId != null) {
      _loadProgress();
    }
  }

  Future<void> _loadProgress() async {
    if (userId == null) return;
    state = await databaseService.getUserProgress(userId!);
  }

  Future<void> refresh() async {
    if (userId == null) return;
    state = await databaseService.getUserProgress(userId!);
  }

  Future<void> updateProgress(ProgressModel progress) async {
    if (userId == null) return;
    await databaseService.saveProgress(userId!, progress);
    state = await databaseService.getUserProgress(userId!);
  }

  ProgressModel? getProgressByMateriId(String materiId) {
    try {
      return state.firstWhere((p) => p.materiId == materiId);
    } catch (e) {
      return null;
    }
  }

  Future<void> markSubMateriCompleted(String materiId, String subMateriId, int totalSubMateris) async {
    if (userId == null) return;
    
    final existing = getProgressByMateriId(materiId);
    final completedList = List<String>.from(existing?.completedSubMateris ?? []);
    
    if (!completedList.contains(subMateriId)) {
      completedList.add(subMateriId);
    }
    
    final progressValue = completedList.length / totalSubMateris;
    final isCompleted = progressValue >= 1.0;
    
    final newProgress = ProgressModel(
      materiId: materiId,
      progress: progressValue.clamp(0.0, 1.0),
      completedSubMateris: completedList,
      lastAccessedAt: DateTime.now(),
      completedAt: isCompleted ? DateTime.now() : existing?.completedAt,
    );
    
    await updateProgress(newProgress);
  }

  Future<void> markAllSubMaterisCompleted(String materiId, List<String> allSubMateriIds) async {
    if (userId == null) return;
    
    final newProgress = ProgressModel(
      materiId: materiId,
      progress: 1.0,
      completedSubMateris: allSubMateriIds,
      lastAccessedAt: DateTime.now(),
      completedAt: DateTime.now(),
    );
    
    await updateProgress(newProgress);
  }

  int get completedMaterisCount {
    return state.where((p) => p.isCompleted).length;
  }

  double get overallProgress {
    if (state.isEmpty) return 0.0;
    final total = state.fold<double>(0.0, (sum, p) => sum + p.progress);
    return total / 8; // Assuming 8 total chapters
  }

  Future<void> resetProgress() async {
    if (userId == null) return;
    await databaseService.resetUserProgress(userId!);
    state = [];
  }
}

final progressNotifierProvider = StateNotifierProvider<ProgressNotifier, List<ProgressModel>>((ref) {
  final authState = ref.watch(authProvider);
  return ProgressNotifier(authState.user?.id);
});

// Quiz Progress Notifier
class QuizProgressNotifier extends StateNotifier<List<QuizResultModel>> {
  final String? userId;
  
  QuizProgressNotifier(this.userId) : super([]) {
    if (userId != null) {
      _loadResults();
    }
  }

  Future<void> _loadResults() async {
    if (userId == null) return;
    state = await databaseService.getUserQuizResults(userId!);
  }

  Future<void> refresh() async {
    if (userId == null) return;
    state = await databaseService.getUserQuizResults(userId!);
  }

  Future<void> saveResult(QuizResultModel result) async {
    if (userId == null) return;
    await databaseService.saveQuizResult(userId!, result);
    state = await databaseService.getUserQuizResults(userId!);
  }

  QuizResultModel? getResultByQuizId(String quizId) {
    try {
      return state.lastWhere((r) => r.quizId == quizId);
    } catch (e) {
      return null;
    }
  }

  bool isQuizPassed(String quizId) {
    final result = getResultByQuizId(quizId);
    return result != null && result.score >= 70;
  }

  int get passedQuizzesCount {
    final passedQuizIds = <String>{};
    for (final result in state) {
      if (result.score >= 70) {
        passedQuizIds.add(result.quizId);
      }
    }
    return passedQuizIds.length;
  }

  int get averageScore {
    if (state.isEmpty) return 0;
    final total = state.fold<int>(0, (sum, r) => sum + r.score);
    return (total / state.length).round();
  }

  Future<void> resetQuizResults() async {
    if (userId == null) return;
    await databaseService.resetUserProgress(userId!);
    state = [];
  }
}

final quizProgressProvider = StateNotifierProvider<QuizProgressNotifier, List<QuizResultModel>>((ref) {
  final authState = ref.watch(authProvider);
  return QuizProgressNotifier(authState.user?.id);
});
