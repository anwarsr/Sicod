import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_strings.dart';
import 'core/constants/app_colors.dart';
import 'providers/providers.dart';
import 'services/database_service.dart';
import 'routes/app_router.dart';

// Global database service
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database
  final db = DatabaseService();
  await db.database;
  
  runApp(
    const ProviderScope(
      child: SicodApp(),
    ),
  );
}

class SicodApp extends ConsumerWidget {
  const SicodApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final authState = ref.watch(authProvider);
    
    // Show loading screen while checking auth
    if (authState.status == AuthStatus.initial || authState.isLoading) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.code,
                  size: 80,
                  color: AppColors.primary,
                ),
                SizedBox(height: 24),
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Memuat...'),
              ],
            ),
          ),
        ),
      );
    }
    
    final router = createAppRouter(ref);
    
    return MaterialApp.router(
      title: AppStrings.appFullName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
