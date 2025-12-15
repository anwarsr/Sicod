import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import '../../core/constants/constants.dart';
import '../../core/widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final String quizId;

  const QuizScreen({super.key, required this.quizId});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  int _currentQuestionIndex = 0;
  int? _selectedAnswer;
  bool _hasAnswered = false;
  final Map<int, int> _answers = {};
  final Map<int, bool> _correctness = {};
  int _correctCount = 0;

  @override
  Widget build(BuildContext context) {
    final quizAsync = ref.watch(quizByIdProvider(widget.quizId));

    return quizAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Error: $error')),
      ),
      data: (quiz) {
        if (quiz == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Kuis')),
            body: const Center(child: Text('Kuis tidak ditemukan')),
          );
        }
        return _buildQuizContent(context, quiz);
      },
    );
  }

  Widget _buildQuizContent(BuildContext context, QuizModel quiz) {
    final questions = quiz.questions;
    final currentQuestion = questions[_currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kuis'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: AppSizes.paddingM),
              child: Text(
                '${_currentQuestionIndex + 1}/${questions.length}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress
          LinearProgressIndicator(
            value: (_currentQuestionIndex + 1) / questions.length,
            backgroundColor: AppColors.grey200,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question number badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingM,
                      vertical: AppSizes.paddingS,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppSizes.radiusRound),
                    ),
                    child: Text(
                      'Soal ${_currentQuestionIndex + 1}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.primary,
                          ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceM),

                  // Question text
                  Text(
                    currentQuestion.question,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          height: 1.4,
                        ),
                  ),

                  // Code snippet if exists
                  if (currentQuestion.codeSnippet != null) ...[
                    const SizedBox(height: AppSizes.spaceM),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      child: HighlightView(
                        currentQuestion.codeSnippet!,
                        language: 'java',
                        theme: atomOneDarkTheme,
                        padding: const EdgeInsets.all(AppSizes.paddingM),
                        textStyle: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSizes.spaceL),

                  // Options
                  ...List.generate(
                    currentQuestion.options.length,
                    (index) => _buildOptionCard(
                      context,
                      index: index,
                      text: currentQuestion.options[index],
                      correctIndex: currentQuestion.correctAnswerIndex,
                    ),
                  ),

                  // Explanation (shown after answering)
                  if (_hasAnswered) ...[
                    const SizedBox(height: AppSizes.spaceL),
                    _buildExplanation(context, currentQuestion),
                  ],
                ],
              ),
            ),
          ),

          // Navigation
          _buildNavigation(context, questions),
        ],
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context, {
    required int index,
    required String text,
    required int correctIndex,
  }) {
    final isSelected = _selectedAnswer == index;
    final optionLetter = String.fromCharCode(65 + index); // A, B, C, D
    
    // Determine colors based on answer state
    Color bgColor;
    Color borderColor;
    Color textColor;
    IconData? trailingIcon;
    Color? iconColor;

    if (_hasAnswered) {
      if (index == correctIndex) {
        // Correct answer
        bgColor = AppColors.success.withValues(alpha: 0.1);
        borderColor = AppColors.success;
        textColor = AppColors.success;
        trailingIcon = Icons.check_circle;
        iconColor = AppColors.success;
      } else if (isSelected && index != correctIndex) {
        // Wrong selected answer
        bgColor = AppColors.error.withValues(alpha: 0.1);
        borderColor = AppColors.error;
        textColor = AppColors.error;
        trailingIcon = Icons.cancel;
        iconColor = AppColors.error;
      } else {
        // Unselected option after answering
        bgColor = Theme.of(context).cardColor;
        borderColor = AppColors.grey300;
        textColor = AppColors.grey500;
      }
    } else {
      // Not answered yet
      bgColor = isSelected
          ? AppColors.primary.withValues(alpha: 0.1)
          : Theme.of(context).cardColor;
      borderColor = isSelected ? AppColors.primary : AppColors.grey300;
      textColor = isSelected ? AppColors.primary : AppColors.grey800;
      if (isSelected) {
        trailingIcon = Icons.check_circle;
        iconColor = AppColors.primary;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.paddingS),
      child: InkWell(
        onTap: _hasAnswered
            ? null
            : () {
                setState(() {
                  _selectedAnswer = index;
                });
              },
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            border: Border.all(
              color: borderColor,
              width: (isSelected || (_hasAnswered && index == correctIndex)) ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _hasAnswered
                      ? (index == correctIndex
                          ? AppColors.success
                          : (isSelected ? AppColors.error : AppColors.grey100))
                      : (isSelected ? AppColors.primary : AppColors.grey100),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    optionLetter,
                    style: TextStyle(
                      color: _hasAnswered
                          ? (index == correctIndex || isSelected
                              ? AppColors.white
                              : AppColors.grey700)
                          : (isSelected ? AppColors.white : AppColors.grey700),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.spaceM),
              Expanded(
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: textColor,
                      ),
                ),
              ),
              if (trailingIcon != null)
                Icon(trailingIcon, color: iconColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExplanation(BuildContext context, QuestionModel question) {
    final isCorrect = _selectedAnswer == question.correctAnswerIndex;
    
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: isCorrect
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
          color: isCorrect
              ? AppColors.success.withValues(alpha: 0.3)
              : AppColors.error.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                color: isCorrect ? AppColors.success : AppColors.error,
              ),
              const SizedBox(width: AppSizes.spaceS),
              Text(
                isCorrect ? 'Jawaban Benar! 🎉' : 'Jawaban Salah',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isCorrect ? AppColors.success : AppColors.error,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceM),
          Text(
            'Penjelasan:',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: AppSizes.spaceXS),
          Text(
            question.explanation,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.5,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigation(BuildContext context, List<QuestionModel> questions) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (_currentQuestionIndex > 0 && !_hasAnswered)
              Expanded(
                child: SecondaryButton(
                  text: 'Sebelumnya',
                  icon: Icons.arrow_back,
                  onPressed: () {
                    setState(() {
                      _currentQuestionIndex--;
                      _selectedAnswer = _answers[_currentQuestionIndex];
                      _hasAnswered = _correctness.containsKey(_currentQuestionIndex);
                    });
                  },
                ),
              ),
            if (_currentQuestionIndex > 0 && !_hasAnswered)
              const SizedBox(width: AppSizes.spaceM),
            Expanded(
              child: PrimaryButton(
                text: _hasAnswered
                    ? (_currentQuestionIndex < questions.length - 1
                        ? 'Soal Berikutnya'
                        : 'Lihat Hasil')
                    : 'Jawab',
                icon: _hasAnswered
                    ? (_currentQuestionIndex < questions.length - 1
                        ? Icons.arrow_forward
                        : Icons.check)
                    : Icons.send,
                onPressed: _selectedAnswer != null
                    ? () {
                        if (!_hasAnswered) {
                          // Check answer
                          final currentQuestion = questions[_currentQuestionIndex];
                          final isCorrect = _selectedAnswer == currentQuestion.correctAnswerIndex;
                          
                          setState(() {
                            _hasAnswered = true;
                            _answers[_currentQuestionIndex] = _selectedAnswer!;
                            _correctness[_currentQuestionIndex] = isCorrect;
                            if (isCorrect) _correctCount++;
                          });
                        } else {
                          // Move to next question or finish
                          if (_currentQuestionIndex < questions.length - 1) {
                            setState(() {
                              _currentQuestionIndex++;
                              _selectedAnswer = _answers[_currentQuestionIndex];
                              _hasAnswered = _correctness.containsKey(_currentQuestionIndex);
                            });
                          } else {
                            // Navigate to result with score
                            final score = (_correctCount / questions.length * 100).round();
                            context.go('/quiz/${widget.quizId}/result?score=$score&correct=$_correctCount&total=${questions.length}');
                          }
                        }
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
