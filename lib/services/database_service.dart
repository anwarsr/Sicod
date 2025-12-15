import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sicod.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        avatar_url TEXT,
        total_points INTEGER DEFAULT 0,
        level INTEGER DEFAULT 1,
        dark_mode INTEGER DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // Progress table
    await db.execute('''
      CREATE TABLE progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        materi_id TEXT NOT NULL,
        completed_sub_materis TEXT DEFAULT '[]',
        progress REAL DEFAULT 0.0,
        is_completed INTEGER DEFAULT 0,
        last_accessed_at TEXT,
        completed_at TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
        UNIQUE(user_id, materi_id)
      )
    ''');

    // Quiz results table
    await db.execute('''
      CREATE TABLE quiz_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        quiz_id TEXT NOT NULL,
        total_questions INTEGER NOT NULL,
        correct_answers INTEGER NOT NULL,
        wrong_answers INTEGER NOT NULL,
        score INTEGER NOT NULL,
        points INTEGER DEFAULT 0,
        passed INTEGER DEFAULT 0,
        completed_at TEXT NOT NULL,
        answers TEXT DEFAULT '[]',
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }

  // ========== USER METHODS ==========

  Future<String?> registerUser({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final db = await database;
      final id = DateTime.now().millisecondsSinceEpoch.toString();

      await db.insert('users', {
        'id': id,
        'name': name,
        'email': email.toLowerCase().trim(),
        'password': password, // In production, hash this!
        'total_points': 0,
        'level': 1,
        'dark_mode': 0,
        'created_at': DateTime.now().toIso8601String(),
      });

      return id;
    } catch (e) {
      debugPrint('Register error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final db = await database;
      final result = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email.toLowerCase().trim(), password],
      );

      if (result.isNotEmpty) {
        return result.first;
      }
      return null;
    } catch (e) {
      debugPrint('Login error: $e');
      return null;
    }
  }

  Future<bool> isEmailExists(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.toLowerCase().trim()],
    );
    return result.isNotEmpty;
  }

  Future<Map<String, dynamic>?> getUserById(String userId) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    final db = await database;
    await db.update('users', data, where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> updateUserPoints(String userId, int points) async {
    final db = await database;
    await db.rawUpdate(
      'UPDATE users SET total_points = total_points + ? WHERE id = ?',
      [points, userId],
    );
  }

  Future<void> updateUserLevel(String userId, int level) async {
    await updateUser(userId, {'level': level});
  }

  Future<void> updateDarkMode(String userId, bool isDark) async {
    await updateUser(userId, {'dark_mode': isDark ? 1 : 0});
  }

  // ========== PROGRESS METHODS ==========

  Future<List<ProgressModel>> getUserProgress(String userId) async {
    final db = await database;
    final result = await db.query(
      'progress',
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    return result
        .map(
          (row) => ProgressModel(
            materiId: row['materi_id'] as String,
            completedSubMateris: List<String>.from(
              jsonDecode(row['completed_sub_materis'] as String? ?? '[]'),
            ),
            progress: row['progress'] as double? ?? 0.0,
            lastAccessedAt: row['last_accessed_at'] != null
                ? DateTime.parse(row['last_accessed_at'] as String)
                : null,
            completedAt: row['completed_at'] != null
                ? DateTime.parse(row['completed_at'] as String)
                : null,
          ),
        )
        .toList();
  }

  Future<void> saveProgress(String userId, ProgressModel progress) async {
    final db = await database;

    await db.insert('progress', {
      'user_id': userId,
      'materi_id': progress.materiId,
      'completed_sub_materis': jsonEncode(progress.completedSubMateris),
      'progress': progress.progress,
      'is_completed': progress.isCompleted ? 1 : 0,
      'last_accessed_at': progress.lastAccessedAt?.toIso8601String(),
      'completed_at': progress.completedAt?.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> resetUserProgress(String userId) async {
    final db = await database;
    await db.delete('progress', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('quiz_results', where: 'user_id = ?', whereArgs: [userId]);
    await updateUser(userId, {'total_points': 0, 'level': 1});
  }

  // ========== QUIZ RESULTS METHODS ==========

  Future<List<QuizResultModel>> getUserQuizResults(String userId) async {
    final db = await database;
    final result = await db.query(
      'quiz_results',
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    return result
        .map(
          (row) => QuizResultModel(
            quizId: row['quiz_id'] as String,
            totalQuestions: row['total_questions'] as int,
            correctAnswers: row['correct_answers'] as int,
            wrongAnswers: row['wrong_answers'] as int,
            score: row['score'] as int,
            points: row['points'] as int? ?? 0,
            passed: (row['passed'] as int? ?? 0) == 1,
            completedAt: DateTime.parse(row['completed_at'] as String),
            answers: (jsonDecode(row['answers'] as String? ?? '[]') as List)
                .map((e) => AnswerModel.fromJson(e as Map<String, dynamic>))
                .toList(),
          ),
        )
        .toList();
  }

  Future<void> saveQuizResult(String userId, QuizResultModel result) async {
    final db = await database;

    await db.insert('quiz_results', {
      'user_id': userId,
      'quiz_id': result.quizId,
      'total_questions': result.totalQuestions,
      'correct_answers': result.correctAnswers,
      'wrong_answers': result.wrongAnswers,
      'score': result.score,
      'points': result.points,
      'passed': result.passed ? 1 : 0,
      'completed_at': result.completedAt.toIso8601String(),
      'answers': jsonEncode(result.answers.map((e) => e.toJson()).toList()),
    });
  }

  Future<int?> getBestQuizScore(String userId, String quizId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT MAX(score) as best_score FROM quiz_results WHERE user_id = ? AND quiz_id = ?',
      [userId, quizId],
    );

    if (result.isNotEmpty && result.first['best_score'] != null) {
      return result.first['best_score'] as int;
    }
    return null;
  }
}
