import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/home/home_screen.dart';
import '../features/materi/materi_list_screen.dart';
import '../features/materi/materi_detail_screen.dart';
import '../features/quiz/quiz_list_screen.dart';
import '../features/quiz/quiz_screen.dart';
import '../features/quiz/quiz_result_screen.dart';
import '../features/playground/playground_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/main/main_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../providers/auth_provider.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/';
  static const String home = '/home';
  static const String materi = '/materi';
  static const String materiDetail = '/materi/:id';
  static const String quiz = '/quiz';
  static const String quizPlay = '/quiz/:id';
  static const String quizResult = '/quiz/:id/result';
  static const String playground = '/playground';
  static const String profile = '/profile';
}

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter(WidgetRef ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.main,
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final isLoggedIn = authState.status == AuthStatus.authenticated;
      final isAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;
      
      // Still loading
      if (authState.status == AuthStatus.initial || authState.isLoading) {
        return null;
      }

      // Not logged in and trying to access protected route
      if (!isLoggedIn && !isAuthRoute) {
        return AppRoutes.login;
      }

      // Logged in and trying to access auth routes
      if (isLoggedIn && isAuthRoute) {
        return AppRoutes.main;
      }

      return null;
    },
    routes: [
      // Auth routes
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      
      // Main app routes with bottom navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainScreen(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.main,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.materi,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MateriListScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.quiz,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: QuizListScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.playground,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: PlaygroundScreen(),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.materiDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final String materiId = state.pathParameters['id'] ?? '';
          return MateriDetailScreen(materiId: materiId);
        },
      ),
      GoRoute(
        path: AppRoutes.quizPlay,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final String quizId = state.pathParameters['id'] ?? '';
          return QuizScreen(quizId: quizId);
        },
      ),
      GoRoute(
        path: AppRoutes.quizResult,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final String quizId = state.pathParameters['id'] ?? '';
          final int score = int.tryParse(state.uri.queryParameters['score'] ?? '0') ?? 0;
          final int correct = int.tryParse(state.uri.queryParameters['correct'] ?? '0') ?? 0;
          final int total = int.tryParse(state.uri.queryParameters['total'] ?? '0') ?? 0;
          return QuizResultScreen(
            quizId: quizId,
            score: score,
            correctAnswers: correct,
            totalQuestions: total,
          );
        },
      ),
    ],
  );
}

// Provider for the router
final routerProvider = Provider<GoRouter>((ref) {
  // Listen to auth changes to refresh routes
  ref.watch(authProvider);
  return createAppRouter(ref as WidgetRef);
});
