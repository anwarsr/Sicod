import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/constants.dart';
import '../../core/widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

class QuizListScreen extends ConsumerWidget {
  const QuizListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizzesAsync = ref.watch(quizzesProvider);
    final progressList = ref.watch(progressNotifierProvider);
    ref.watch(quizProgressProvider); // Listen to quiz results for best score

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.quizList)),
      body: quizzesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (quizzes) {
          if (quizzes.isEmpty) {
            return const Center(child: Text('Belum ada kuis'));
          }

          return ListView(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            children: [
              // Info Card
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  border: Border.all(
                    color: AppColors.info.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.info),
                    const SizedBox(width: AppSizes.spaceM),
                    Expanded(
                      child: Text(
                        'Selesaikan materi terlebih dahulu untuk membuka kuis',
                        style: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(color: AppColors.info),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.spaceL),

              // Quiz Cards
              ...quizzes.asMap().entries.map((entry) {
                final index = entry.key;
                final quiz = entry.value;

                // Check if materi is completed for this quiz
                final materiProgress = progressList
                    .where((p) => p.materiId == quiz.materiId)
                    .firstOrNull;
                final isMateriCompleted = materiProgress?.isCompleted ?? false;

                // Get best score
                final quizResult = ref
                    .read(quizProgressProvider.notifier)
                    .getResultByQuizId(quiz.id);
                final bestScore = quizResult?.score;

                return _buildQuizCard(
                  context,
                  quiz: quiz,
                  index: index,
                  isLocked: !isMateriCompleted,
                  bestScore: bestScore,
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuizCard(
    BuildContext context, {
    required QuizModel quiz,
    required int index,
    required bool isLocked,
    int? bestScore,
  }) {
    final isPassed = bestScore != null && bestScore >= 70;

    return CustomCard(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      onTap: isLocked ? null : () => context.push('/quiz/${quiz.id}'),
      child: Opacity(
        opacity: isLocked ? 0.5 : 1.0,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              decoration: BoxDecoration(
                color: isLocked
                    ? AppColors.grey300
                    : (isPassed
                          ? AppColors.success.withValues(alpha: 0.1)
                          : AppColors.primary.withValues(alpha: 0.1)),
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
              ),
              child: Icon(
                isLocked
                    ? Icons.lock
                    : (isPassed ? Icons.check_circle : Icons.quiz),
                color: isLocked
                    ? AppColors.grey500
                    : (isPassed ? AppColors.success : AppColors.primary),
                size: AppSizes.iconL,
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
                          'Kuis Bab ${index + 1}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (isPassed)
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
                            'Lulus',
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
                    quiz.title.replaceAll('Kuis Bab ${index + 1}: ', ''),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppColors.grey600),
                  ),
                  const SizedBox(height: AppSizes.spaceS),
                  Row(
                    children: [
                      Icon(
                        Icons.help_outline,
                        size: AppSizes.iconXS,
                        color: AppColors.grey500,
                      ),
                      const SizedBox(width: AppSizes.spaceXS),
                      Text(
                        '${quiz.questions.length} soal',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.grey500,
                        ),
                      ),
                      if (bestScore != null) ...[
                        const SizedBox(width: AppSizes.spaceM),
                        Icon(
                          Icons.emoji_events,
                          size: AppSizes.iconXS,
                          color: isPassed
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                        const SizedBox(width: AppSizes.spaceXS),
                        Text(
                          'Skor: $bestScore%',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: isPassed
                                    ? AppColors.success
                                    : AppColors.warning,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              isLocked ? Icons.lock : Icons.chevron_right,
              color: AppColors.grey400,
            ),
          ],
        ),
      ),
    );
  }
}
