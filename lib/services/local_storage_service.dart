import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class LocalStorageService {
  static const String _userKey = 'user_data';
  static const String _progressKey = 'progress_data';
  static const String _quizResultsKey = 'quiz_results_data';
  static const String _settingsKey = 'settings_data';
  static const String _onboardingKey = 'onboarding_completed';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // User Data
  Future<void> saveUser(UserModel user) async {
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  UserModel? getUser() {
    final String? data = _prefs.getString(_userKey);
    if (data != null) {
      return UserModel.fromJson(jsonDecode(data));
    }
    return null;
  }

  Future<void> deleteUser() async {
    await _prefs.remove(_userKey);
  }

  // Progress Data
  Future<void> saveProgress(List<ProgressModel> progressList) async {
    final List<Map<String, dynamic>> jsonList =
        progressList.map((e) => e.toJson()).toList();
    await _prefs.setString(_progressKey, jsonEncode(jsonList));
  }

  List<ProgressModel> getProgress() {
    final String? data = _prefs.getString(_progressKey);
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data);
      return jsonList
          .map((e) => ProgressModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  Future<void> updateMaterialProgress(ProgressModel progress) async {
    final List<ProgressModel> progressList = getProgress();
    final int index = progressList.indexWhere((p) => p.materiId == progress.materiId);
    
    if (index >= 0) {
      progressList[index] = progress;
    } else {
      progressList.add(progress);
    }
    
    await saveProgress(progressList);
  }

  ProgressModel? getMaterialProgress(String materiId) {
    final List<ProgressModel> progressList = getProgress();
    try {
      return progressList.firstWhere((p) => p.materiId == materiId);
    } catch (e) {
      return null;
    }
  }

  // Quiz Results
  Future<void> saveQuizResult(QuizResultModel result) async {
    final List<QuizResultModel> results = getQuizResults();
    results.add(result);
    
    final List<Map<String, dynamic>> jsonList =
        results.map((e) => e.toJson()).toList();
    await _prefs.setString(_quizResultsKey, jsonEncode(jsonList));
  }

  List<QuizResultModel> getQuizResults() {
    final String? data = _prefs.getString(_quizResultsKey);
    if (data != null) {
      final List<dynamic> jsonList = jsonDecode(data);
      return jsonList
          .map((e) => QuizResultModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  QuizResultModel? getQuizResult(String quizId) {
    final List<QuizResultModel> results = getQuizResults();
    try {
      return results.lastWhere((r) => r.quizId == quizId);
    } catch (e) {
      return null;
    }
  }

  int? getBestQuizScore(String quizId) {
    final List<QuizResultModel> results = getQuizResults();
    final List<QuizResultModel> quizResults =
        results.where((r) => r.quizId == quizId).toList();
    
    if (quizResults.isEmpty) return null;
    
    return quizResults.map((r) => r.score).reduce((a, b) => a > b ? a : b);
  }

  // Onboarding
  Future<void> setOnboardingCompleted(bool completed) async {
    await _prefs.setBool(_onboardingKey, completed);
  }

  bool isOnboardingCompleted() {
    return _prefs.getBool(_onboardingKey) ?? false;
  }

  // Settings
  Future<void> saveSetting(String key, dynamic value) async {
    final Map<String, dynamic> settings = getSettings();
    settings[key] = value;
    await _prefs.setString(_settingsKey, jsonEncode(settings));
  }

  Map<String, dynamic> getSettings() {
    final String? data = _prefs.getString(_settingsKey);
    if (data != null) {
      return jsonDecode(data) as Map<String, dynamic>;
    }
    return {};
  }

  dynamic getSetting(String key, {dynamic defaultValue}) {
    final Map<String, dynamic> settings = getSettings();
    return settings[key] ?? defaultValue;
  }

  // Dark Mode
  static const String _darkModeKey = 'dark_mode';

  Future<void> setDarkMode(bool isDark) async {
    await _prefs.setBool(_darkModeKey, isDark);
  }

  bool getDarkMode() {
    return _prefs.getBool(_darkModeKey) ?? false;
  }

  // Clear All Data
  Future<void> clearAllData() async {
    await _prefs.clear();
  }

  // Reset Progress Only (keeps user and settings)
  Future<void> resetProgress() async {
    await _prefs.remove(_progressKey);
    await _prefs.remove(_quizResultsKey);
  }
}
