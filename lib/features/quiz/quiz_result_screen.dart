import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/constants.dart';
import '../../core/widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

class QuizResultScreen extends ConsumerStatefulWidget {
  final String quizId;
  final int score;
  final int correctAnswers;
  final int totalQuestions;

  const QuizResultScreen({
    super.key,
    required this.quizId,
    required this.score,
    required this.correctAnswers,
    required this.totalQuestions,
  });

  @override
  ConsumerState<QuizResultScreen> createState() => _QuizResultScreenState();
}

class _QuizResultScreenState extends ConsumerState<QuizResultScreen> {
  bool _hasSaved = false;

  @override
  void initState() {
    super.initState();
    _saveResult();
  }

  Future<void> _saveResult() async {
    if (_hasSaved) return;
    _hasSaved = true;

    final wrongAnswers = widget.totalQuestions - widget.correctAnswers;
    final passed = widget.score >= 70;
    final points = passed ? 20 : 0;

    final result = QuizResultModel(
      quizId: widget.quizId,
      score: widget.score,
      correctAnswers: widget.correctAnswers,
      wrongAnswers: wrongAnswers,
      totalQuestions: widget.totalQuestions,
      points: points,
      passed: passed,
      completedAt: DateTime.now(),
      answers: [], // No detailed answers tracked in this implementation
    );

    await ref.read(quizProgressProvider.notifier).saveResult(result);

    // Add points if passed
    if (passed) {
      await ref.read(authProvider.notifier).addPoints(points);
    }
  }

  @override
  Widget build(BuildContext context) {
    final passed = widget.score >= 70;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            children: [
              const Spacer(),

              // Result Icon
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingXL),
                decoration: BoxDecoration(
                  color: passed
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.error.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  passed ? Icons.emoji_events : Icons.sentiment_dissatisfied,
                  size: 80,
                  color: passed ? AppColors.success : AppColors.error,
                ),
              ),
              const SizedBox(height: AppSizes.spaceL),

              // Title
              Text(
                passed ? 'Selamat! 🎉' : 'Coba Lagi! 💪',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: passed ? AppColors.success : AppColors.error,
                ),
              ),
              const SizedBox(height: AppSizes.spaceS),

              Text(
                passed
                    ? 'Kamu berhasil lulus kuis! +20 poin'
                    : 'Jangan menyerah, terus belajar!',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: AppColors.grey600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSizes.spaceXL),

              // Score Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSizes.paddingL),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: passed
                        ? [
                            AppColors.success,
                            AppColors.success.withValues(alpha: 0.8),
                          ]
                        : [
                            AppColors.error,
                            AppColors.error.withValues(alpha: 0.8),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.radiusL),
                ),
                child: Column(
                  children: [
                    Text(
                      'Skor Kamu',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spaceS),
                    Text(
                      '${widget.score}%',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSizes.spaceS),
                    Text(
                      'Nilai minimum lulus: 70%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spaceM),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildStatItem(
                          context,
                          icon: Icons.check_circle,
                          label: 'Benar',
                          value: widget.correctAnswers.toString(),
                        ),
                        const SizedBox(width: AppSizes.spaceXL),
                        _buildStatItem(
                          context,
                          icon: Icons.cancel,
                          label: 'Salah',
                          value: (widget.totalQuestions - widget.correctAnswers)
                              .toString(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Buttons
              PrimaryButton(
                text: 'Kembali ke Daftar Kuis',
                icon: Icons.list,
                onPressed: () => context.go('/quiz'),
              ),
              const SizedBox(height: AppSizes.spaceM),
              if (!passed)
                SecondaryButton(
                  text: 'Coba Lagi',
                  icon: Icons.refresh,
                  onPressed: () => context.go('/quiz/${widget.quizId}'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: AppColors.white, size: AppSizes.iconM),
        const SizedBox(height: AppSizes.spaceXS),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.white.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }
}
