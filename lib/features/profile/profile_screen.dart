import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/constants.dart';
import '../../core/widgets/widgets.dart';
import '../../providers/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final progressList = ref.watch(progressNotifierProvider);
    ref.watch(quizProgressProvider); // Keep quiz state updated
    final themeMode = ref.watch(themeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;

    // Calculate statistics
    final completedMateris = progressList.where((p) => p.isCompleted).length;
    const totalMateris = 8;
    final passedQuizzes = ref
        .read(quizProgressProvider.notifier)
        .passedQuizzesCount;
    const totalQuizzes = 5;
    final averageScore = ref.read(quizProgressProvider.notifier).averageScore;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.myProfile)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          children: [
            // Profile Header
            _buildProfileHeader(
              context,
              user?.name ?? 'Siswa',
              user?.totalPoints ?? 0,
              user?.level ?? 1,
            ),
            const SizedBox(height: AppSizes.spaceL),

            // Statistics
            _buildStatisticsSection(
              context,
              completedMateris: completedMateris,
              totalMateris: totalMateris,
              passedQuizzes: passedQuizzes,
              totalQuizzes: totalQuizzes,
              averageScore: averageScore,
            ),
            const SizedBox(height: AppSizes.spaceL),

            // Achievements
            _buildAchievementsSection(context, completedMateris, passedQuizzes),
            const SizedBox(height: AppSizes.spaceL),

            // Menu Items
            _buildMenuItems(context, ref, isDarkMode, user?.name ?? 'Siswa'),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(
    BuildContext context,
    String name,
    int points,
    int level,
  ) {
    String levelName;
    if (level <= 1) {
      levelName = 'Pemula';
    } else if (level <= 3) {
      levelName = 'Pelajar';
    } else if (level <= 5) {
      levelName = 'Mahir';
    } else {
      levelName = 'Master';
    }

    return CustomCard(
      child: Column(
        children: [
          // Avatar
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
              ),
            ),
            child: const CircleAvatar(
              radius: AppSizes.avatarL,
              backgroundColor: AppColors.white,
              child: Icon(
                Icons.person,
                size: AppSizes.iconXXL,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.spaceM),

          // Name
          Text(name, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSizes.spaceXS),

          // Level
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingM,
              vertical: AppSizes.paddingXS,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSizes.radiusRound),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star,
                  color: AppColors.warning,
                  size: AppSizes.iconS,
                ),
                const SizedBox(width: AppSizes.spaceXS),
                Text(
                  'Level $level - $levelName',
                  style: Theme.of(
                    context,
                  ).textTheme.labelLarge?.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.spaceM),

          // Points
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.monetization_on,
                color: AppColors.warning,
                size: AppSizes.iconM,
              ),
              const SizedBox(width: AppSizes.spaceXS),
              Text(
                '$points Poin',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection(
    BuildContext context, {
    required int completedMateris,
    required int totalMateris,
    required int passedQuizzes,
    required int totalQuizzes,
    required int averageScore,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.statistics,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSizes.spaceM),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.menu_book,
                label: 'Materi Selesai',
                value: '$completedMateris/$totalMateris',
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSizes.spaceM),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.quiz,
                label: 'Kuis Lulus',
                value: '$passedQuizzes/$totalQuizzes',
                color: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceM),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.emoji_events,
                label: 'Rata-rata Skor',
                value: '$averageScore%',
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: AppSizes.spaceM),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.access_time,
                label: 'Total Kuis',
                value:
                    '${passedQuizzes + (totalQuizzes - passedQuizzes)} dikerjakan',
                color: AppColors.info,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return CustomCard(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          Icon(icon, color: color, size: AppSizes.iconL),
          const SizedBox(height: AppSizes.spaceS),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: AppSizes.spaceXS),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: AppColors.grey600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection(
    BuildContext context,
    int completedMateris,
    int passedQuizzes,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.achievements,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceS),
        SizedBox(
          height: 100,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildAchievementBadge(
                context,
                icon: Icons.rocket_launch,
                label: 'Pemula',
                isUnlocked: true, // Always unlocked
              ),
              _buildAchievementBadge(
                context,
                icon: Icons.auto_awesome,
                label: 'Rajin',
                isUnlocked: completedMateris >= 3, // Unlock after 3 chapters
              ),
              _buildAchievementBadge(
                context,
                icon: Icons.local_fire_department,
                label: 'On Fire',
                isUnlocked: passedQuizzes >= 3, // Unlock after 3 quizzes passed
              ),
              _buildAchievementBadge(
                context,
                icon: Icons.workspace_premium,
                label: 'Master',
                isUnlocked:
                    completedMateris >= 8 &&
                    passedQuizzes >= 5, // All completed
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementBadge(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isUnlocked,
  }) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: AppSizes.spaceM),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            decoration: BoxDecoration(
              color: isUnlocked
                  ? AppColors.warning.withValues(alpha: 0.2)
                  : AppColors.grey200,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isUnlocked ? AppColors.warning : AppColors.grey400,
              size: AppSizes.iconL,
            ),
          ),
          const SizedBox(height: AppSizes.spaceS),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isUnlocked ? AppColors.grey800 : AppColors.grey400,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItems(
    BuildContext context,
    WidgetRef ref,
    bool isDarkMode,
    String currentName,
  ) {
    return Column(
      children: [
        _buildMenuItem(
          context,
          icon: Icons.person_outline,
          title: 'Edit Profil',
          onTap: () => _showEditProfileDialog(context, ref, currentName),
        ),
        _buildMenuItem(
          context,
          icon: Icons.dark_mode_outlined,
          title: 'Mode Gelap',
          trailing: Switch(
            value: isDarkMode,
            onChanged: (value) {
              ref.read(themeProvider.notifier).toggleTheme();
            },
            activeColor: AppColors.primary,
          ),
        ),
        _buildMenuItem(
          context,
          icon: Icons.info_outline,
          title: 'Tentang Aplikasi',
          onTap: () => _showAboutDialog(context),
        ),
        _buildMenuItem(
          context,
          icon: Icons.refresh,
          title: 'Reset Progress',
          textColor: AppColors.warning,
          onTap: () => _showResetConfirmDialog(context, ref),
        ),
        _buildMenuItem(
          context,
          icon: Icons.logout,
          title: 'Keluar',
          textColor: AppColors.error,
          onTap: () => _showLogoutConfirmDialog(context, ref),
        ),
      ],
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    Widget? trailing,
    Color? textColor,
    VoidCallback? onTap,
  }) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingS),
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingM,
        vertical: AppSizes.paddingS,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: textColor ?? AppColors.grey700,
            size: AppSizes.iconM,
          ),
          const SizedBox(width: AppSizes.spaceM),
          Expanded(
            child: Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: textColor),
            ),
          ),
          trailing ?? const Icon(Icons.chevron_right, color: AppColors.grey400),
        ],
      ),
    );
  }

  void _showEditProfileDialog(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) {
    final controller = TextEditingController(text: currentName);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Profil'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nama',
            hintText: 'Masukkan nama kamu',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                ref.read(authProvider.notifier).updateUserName(newName);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profil berhasil diperbarui'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showResetConfirmDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning, color: AppColors.error),
            const SizedBox(width: AppSizes.spaceS),
            const Text('Reset Progress'),
          ],
        ),
        content: const Text(
          'Apakah kamu yakin ingin mereset semua progress pembelajaran? '
          'Tindakan ini tidak dapat dibatalkan dan akan menghapus:\n\n'
          '• Progress materi\n'
          '• Hasil kuis\n'
          '• Poin yang dikumpulkan',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              // Reset all progress
              await ref.read(authProvider.notifier).resetProgress();

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Progress berhasil direset'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.logout, color: AppColors.error),
            const SizedBox(width: AppSizes.spaceS),
            const Text('Keluar'),
          ],
        ),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go('/login');
              }
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingS),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: const Icon(Icons.code, color: AppColors.primary),
            ),
            const SizedBox(width: AppSizes.spaceM),
            const Text(AppStrings.appName),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.appFullName,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSizes.spaceS),
            Text(
              AppStrings.appDescription,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.grey600),
            ),
            const SizedBox(height: AppSizes.spaceM),
            const Divider(),
            const SizedBox(height: AppSizes.spaceS),
            Text('Fitur Utama:', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSizes.spaceXS),
            _buildFeatureItem(context, '📚 8 Bab Materi Java'),
            _buildFeatureItem(context, '📝 5 Kuis Interaktif'),
            _buildFeatureItem(context, '💻 Code Playground'),
            _buildFeatureItem(context, '🏆 Sistem Poin & Level'),
            const SizedBox(height: AppSizes.spaceM),
            Text(
              'Versi 1.0.0',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.grey500),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}
