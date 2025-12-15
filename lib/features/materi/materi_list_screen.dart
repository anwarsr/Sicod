import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/constants.dart';
import '../../core/widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

class MateriListScreen extends ConsumerWidget {
  const MateriListScreen({super.key});

  IconData _getIconForMateri(String iconName) {
    switch (iconName) {
      case 'rocket_launch':
        return Icons.rocket_launch;
      case 'data_object':
        return Icons.data_object;
      case 'calculate':
        return Icons.calculate;
      case 'call_split':
        return Icons.call_split;
      case 'loop':
        return Icons.loop;
      case 'grid_view':
        return Icons.grid_view;
      case 'functions':
        return Icons.functions;
      case 'category':
        return Icons.category;
      default:
        return Icons.book;
    }
  }

  Color _getColorForIndex(int index) {
    final colors = [
      AppColors.primary,
      AppColors.secondary,
      AppColors.accent,
      AppColors.success,
      AppColors.warning,
      AppColors.info,
      AppColors.primaryDark,
      AppColors.secondaryDark,
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final materisAsync = ref.watch(materisProvider);
    final progressList = ref.watch(progressNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.materiList)),
      body: materisAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (materis) {
          if (materis.isEmpty) {
            return const Center(child: Text('Belum ada materi'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            itemCount: materis.length,
            itemBuilder: (context, index) {
              final materi = materis[index];
              final progress = progressList
                  .where((p) => p.materiId == materi.id)
                  .firstOrNull;
              final progressValue = progress?.progress ?? 0.0;

              // Check if previous chapter is completed (first chapter is always unlocked)
              bool isLocked = false;
              if (index > 0) {
                final previousMateri = materis[index - 1];
                final previousProgress = progressList
                    .where((p) => p.materiId == previousMateri.id)
                    .firstOrNull;
                isLocked = !(previousProgress?.isCompleted ?? false);
              }

              return _buildMateriCard(
                context,
                materi: materi,
                icon: _getIconForMateri(materi.iconName),
                color: _getColorForIndex(index),
                progress: progressValue,
                isCompleted: progress?.isCompleted ?? false,
                isLocked: isLocked,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMateriCard(
    BuildContext context, {
    required MateriModel materi,
    required IconData icon,
    required Color color,
    required double progress,
    required bool isCompleted,
    required bool isLocked,
  }) {
    return CustomCard(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      onTap: isLocked
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Selesaikan bab sebelumnya terlebih dahulu'),
                  backgroundColor: AppColors.warning,
                ),
              );
            }
          : () => context.push('/materi/${materi.id}'),
      child: Opacity(
        opacity: isLocked ? 0.5 : 1.0,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              decoration: BoxDecoration(
                color: isLocked
                    ? AppColors.grey300.withValues(alpha: 0.3)
                    : color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
              ),
              child: Stack(
                children: [
                  Icon(
                    isLocked ? Icons.lock : icon,
                    color: isLocked ? AppColors.grey500 : color,
                    size: AppSizes.iconL,
                  ),
                  if (isCompleted && !isLocked)
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          color: AppColors.white,
                          size: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.spaceM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Bab ${materi.order}: ${materi.title}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: isLocked ? AppColors.grey500 : null,
                              ),
                        ),
                      ),
                      if (isLocked)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.paddingS,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.grey400.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusS,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.lock,
                                size: 12,
                                color: AppColors.grey500,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Terkunci',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(
                                      color: AppColors.grey500,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        )
                      else if (isCompleted)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.paddingS,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusS,
                            ),
                          ),
                          child: Text(
                            'Selesai',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.spaceXS),
                  Text(
                    materi.description,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.grey600),
                  ),
                  const SizedBox(height: AppSizes.spaceS),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppSizes.radiusRound,
                          ),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: AppSizes.progressHeightSmall,
                            backgroundColor: AppColors.grey200,
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.spaceS),
                      Text(
                        '${(progress * 100).toInt()}%',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.grey600,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSizes.spaceXS),
                  Text(
                    '${materi.subMateris.length} sub materi',
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: AppColors.grey500),
                  ),
                ],
              ),
            ),
            Icon(
              isLocked ? Icons.lock_outline : Icons.chevron_right,
              color: isLocked ? AppColors.grey400 : AppColors.grey400,
            ),
          ],
        ),
      ),
    );
  }
}
