import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/constants.dart';
import '../../core/widgets/widgets.dart';
import '../../providers/providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final progressList = ref.watch(progressNotifierProvider);
    ref.watch(quizProgressProvider); // Keep state fresh
    
    // Calculate progress
    final completedMateris = progressList.where((p) => p.isCompleted).length;
    const totalMateris = 8;
    final materiProgress = completedMateris / totalMateris;
    
    // Calculate quiz progress
    final passedQuizzes = ref.read(quizProgressProvider.notifier).passedQuizzesCount;
    const totalQuizzes = 5;
    final quizProgress = passedQuizzes / totalQuizzes;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(context, user?.name ?? 'Siswa'),
              const SizedBox(height: AppSizes.spaceL),

              // Welcome Card
              _buildWelcomeCard(context, user?.totalPoints ?? 0, user?.level ?? 1),
              const SizedBox(height: AppSizes.spaceL),

              // Progress Section
              Text(
                AppStrings.yourProgress,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSizes.spaceM),
              _buildProgressCards(
                context,
                completedMateris,
                totalMateris,
                materiProgress,
                passedQuizzes,
                totalQuizzes,
                quizProgress,
              ),
              const SizedBox(height: AppSizes.spaceL),

              // Quick Menu
              Text(
                'Menu Cepat',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSizes.spaceM),
              _buildQuickMenu(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String name) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $name! 👋',
                style: Theme.of(context).textTheme.headlineSmall,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Siap belajar Java hari ini?',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.grey600,
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.spaceM),
        Container(
          padding: const EdgeInsets.all(AppSizes.paddingS),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
          ),
          child: Image.asset(
            'assets/icons/sicod_logo.png',
            width: AppSizes.avatarM,
            height: AppSizes.avatarM,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.code,
                size: AppSizes.avatarM,
                color: AppColors.primary,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWelcomeCard(BuildContext context, int points, int level) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.welcomeTitle,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: AppSizes.spaceXS),
                    Text(
                      AppStrings.appTagline,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.white.withValues(alpha: 0.9),
                          ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.spaceS),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                  vertical: AppSizes.paddingS,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppSizes.radiusL),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.stars, color: AppColors.warning, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      '$points',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceM),
          Row(
            children: [
              ElevatedButton(
                onPressed: () => GoRouter.of(context).go('/materi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.primary,
                ),
                child: const Text(AppStrings.startLearning),
              ),
              const SizedBox(width: AppSizes.spaceM),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                  vertical: AppSizes.paddingS,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.white.withValues(alpha: 0.5)),
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                ),
                child: Text(
                  'Level $level',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCards(
    BuildContext context,
    int completedMateris,
    int totalMateris,
    double materiProgress,
    int passedQuizzes,
    int totalQuizzes,
    double quizProgress,
  ) {
    return Column(
      children: [
        ProgressCard(
          title: 'Materi Pembelajaran',
          subtitle: '$completedMateris dari $totalMateris bab selesai',
          progress: materiProgress,
          icon: Icons.menu_book,
          progressColor: AppColors.primary,
          onTap: () => GoRouter.of(context).go('/materi'),
        ),
        ProgressCard(
          title: 'Kuis & Latihan',
          subtitle: '$passedQuizzes dari $totalQuizzes kuis lulus',
          progress: quizProgress,
          icon: Icons.quiz,
          progressColor: AppColors.secondary,
          onTap: () => GoRouter.of(context).go('/quiz'),
        ),
      ],
    );
  }

  Widget _buildQuickMenu(BuildContext context) {
    return Column(
      children: [
        MenuCard(
          title: 'Materi Java',
          subtitle: 'Pelajari dasar-dasar pemrograman Java',
          icon: Icons.school,
          color: AppColors.primary,
          onTap: () => GoRouter.of(context).go('/materi'),
        ),
        MenuCard(
          title: 'Code Playground',
          subtitle: 'Latihan menulis kode Java',
          icon: Icons.code,
          color: AppColors.accent,
          onTap: () => GoRouter.of(context).go('/playground'),
        ),
        MenuCard(
          title: 'Kuis Interaktif',
          subtitle: 'Uji pemahamanmu dengan kuis',
          icon: Icons.quiz,
          color: AppColors.success,
          onTap: () => GoRouter.of(context).go('/quiz'),
        ),
      ],
    );
  }
}
