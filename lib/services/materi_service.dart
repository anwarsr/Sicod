import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/models.dart';

class MateriService {
  List<MateriModel>? _cachedMateris;
  List<QuizModel>? _cachedQuizzes;

  Future<List<MateriModel>> loadMateris() async {
    if (_cachedMateris != null) {
      return _cachedMateris!;
    }

    try {
      final String jsonString =
          await rootBundle.loadString('assets/data/materi_java.json');
      final List<dynamic> jsonList = jsonDecode(jsonString);
      _cachedMateris = jsonList
          .map((e) => MateriModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return _cachedMateris!;
    } catch (e) {
      // Return empty list if file not found
      return [];
    }
  }

  Future<MateriModel?> getMateriById(String id) async {
    final List<MateriModel> materis = await loadMateris();
    try {
      return materis.firstWhere((m) => m.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<List<QuizModel>> loadQuizzes() async {
    if (_cachedQuizzes != null) {
      return _cachedQuizzes!;
    }

    try {
      final String jsonString =
          await rootBundle.loadString('assets/data/quiz_java.json');
      final List<dynamic> jsonList = jsonDecode(jsonString);
      _cachedQuizzes = jsonList
          .map((e) => QuizModel.fromJson(e as Map<String, dynamic>))
          .toList();
      return _cachedQuizzes!;
    } catch (e) {
      // Return empty list if file not found
      return [];
    }
  }

  Future<QuizModel?> getQuizById(String id) async {
    final List<QuizModel> quizzes = await loadQuizzes();
    try {
      return quizzes.firstWhere((q) => q.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<QuizModel?> getQuizByMateriId(String materiId) async {
    final List<QuizModel> quizzes = await loadQuizzes();
    try {
      return quizzes.firstWhere((q) => q.materiId == materiId);
    } catch (e) {
      return null;
    }
  }

  void clearCache() {
    _cachedMateris = null;
    _cachedQuizzes = null;
  }
}
