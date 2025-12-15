import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';
import '../models/models.dart';

// Auth state
enum AuthStatus { initial, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final UserModel? user;
  final String? errorMessage;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
    this.isLoading = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? errorMessage,
    bool? isLoading,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final DatabaseService _db = DatabaseService();
  static const String _userIdKey = 'current_user_id';

  AuthNotifier() : super(const AuthState()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    state = state.copyWith(isLoading: true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getString(_userIdKey);

      if (userId != null) {
        final userData = await _db.getUserById(userId);
        if (userData != null) {
          final user = _userFromMap(userData);
          state = AuthState(
            status: AuthStatus.authenticated,
            user: user,
            isLoading: false,
          );
          return;
        }
      }

      state = const AuthState(
        status: AuthStatus.unauthenticated,
        isLoading: false,
      );
    } catch (e) {
      state = const AuthState(
        status: AuthStatus.unauthenticated,
        isLoading: false,
      );
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      // Check if email exists
      final emailExists = await _db.isEmailExists(email);
      if (emailExists) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Email sudah terdaftar',
        );
        return false;
      }

      // Register user
      final userId = await _db.registerUser(
        name: name,
        email: email,
        password: password,
      );

      if (userId != null) {
        // Save user ID to preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userIdKey, userId);

        // Get user data
        final userData = await _db.getUserById(userId);
        if (userData != null) {
          final user = _userFromMap(userData);
          state = AuthState(
            status: AuthStatus.authenticated,
            user: user,
            isLoading: false,
          );
          return true;
        }
      }

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal mendaftar. Silakan coba lagi.',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Terjadi kesalahan: $e',
      );
      return false;
    }
  }

  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final userData = await _db.loginUser(email: email, password: password);

      if (userData != null) {
        // Save user ID to preferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_userIdKey, userData['id'] as String);

        final user = _userFromMap(userData);
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
          isLoading: false,
        );
        return true;
      }

      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Email atau password salah',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Terjadi kesalahan: $e',
      );
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);

    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> updateUserName(String name) async {
    if (state.user == null) return;

    await _db.updateUser(state.user!.id, {'name': name});
    state = state.copyWith(user: state.user!.copyWith(name: name));
  }

  Future<void> addPoints(int points) async {
    if (state.user == null) return;

    await _db.updateUserPoints(state.user!.id, points);
    final newPoints = state.user!.totalPoints + points;

    // Check for level up (every 100 points)
    final newLevel = (newPoints ~/ 100) + 1;
    if (newLevel > state.user!.level) {
      await _db.updateUserLevel(state.user!.id, newLevel);
    }

    state = state.copyWith(
      user: state.user!.copyWith(
        totalPoints: newPoints,
        level: newLevel > state.user!.level ? newLevel : state.user!.level,
      ),
    );
  }

  Future<void> resetProgress() async {
    if (state.user == null) return;

    await _db.resetUserProgress(state.user!.id);
    state = state.copyWith(
      user: state.user!.copyWith(totalPoints: 0, level: 1),
    );
  }

  Future<void> updateDarkMode(bool isDark) async {
    if (state.user == null) return;
    await _db.updateDarkMode(state.user!.id, isDark);
  }

  Future<void> refreshUser() async {
    if (state.user == null) return;

    final userData = await _db.getUserById(state.user!.id);
    if (userData != null) {
      state = state.copyWith(user: _userFromMap(userData));
    }
  }

  UserModel _userFromMap(Map<String, dynamic> data) {
    return UserModel(
      id: data['id'] as String,
      name: data['name'] as String,
      avatarUrl: data['avatar_url'] as String?,
      createdAt: DateTime.parse(data['created_at'] as String),
      totalPoints: data['total_points'] as int? ?? 0,
      level: data['level'] as int? ?? 1,
    );
  }

  String? get currentUserId => state.user?.id;
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

// Extension to get user ID easily
extension AuthProviderExtension on WidgetRef {
  String? get currentUserId => read(authProvider).user?.id;
}
