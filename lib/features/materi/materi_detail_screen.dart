import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import '../../core/constants/constants.dart';
import '../../core/widgets/widgets.dart';
import '../../providers/providers.dart';
import '../../models/models.dart';

class MateriDetailScreen extends ConsumerStatefulWidget {
  final String materiId;

  const MateriDetailScreen({super.key, required this.materiId});

  @override
  ConsumerState<MateriDetailScreen> createState() => _MateriDetailScreenState();
}

class _MateriDetailScreenState extends ConsumerState<MateriDetailScreen> {
  int _currentSubMateriIndex = 0;

  @override
  Widget build(BuildContext context) {
    final materiAsync = ref.watch(materiByIdProvider(widget.materiId));

    return materiAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text('Error: $error')),
      ),
      data: (materi) {
        if (materi == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Materi')),
            body: const Center(child: Text('Materi tidak ditemukan')),
          );
        }
        return _buildMateriContent(context, materi);
      },
    );
  }

  Widget _buildMateriContent(BuildContext context, MateriModel materi) {
    final subMateris = materi.subMateris;
    final currentSubMateri = subMateris[_currentSubMateriIndex];
    
    // Watch the progress state to rebuild when it changes
    final progressList = ref.watch(progressNotifierProvider);
    final progress = progressList.where((p) => p.materiId == widget.materiId).firstOrNull;
    final isCurrentCompleted = progress?.completedSubMateris.contains(currentSubMateri.id) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(materi.title),
        actions: [
          IconButton(
            icon: Icon(
              isCurrentCompleted ? Icons.check_circle : Icons.check_circle_outline,
              color: isCurrentCompleted ? AppColors.success : null,
            ),
            onPressed: () {
              _markAsCompleted(currentSubMateri.id, subMateris.length);
            },
            tooltip: 'Tandai selesai',
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress indicator
          LinearProgressIndicator(
            value: (_currentSubMateriIndex + 1) / subMateris.length,
            backgroundColor: AppColors.grey200,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),

          // Sub materi tabs
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: subMateris.length,
              itemBuilder: (context, index) {
                final isActive = index == _currentSubMateriIndex;
                final subProgress = progress?.completedSubMateris.contains(subMateris[index].id) ?? false;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSizes.paddingS),
                  child: ChoiceChipButton(
                    label: subProgress ? '✓ Sub ${index + 1}' : 'Sub ${index + 1}',
                    isSelected: isActive,
                    onTap: () {
                      setState(() {
                        _currentSubMateriIndex = index;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sub materi title
                  Text(
                    currentSubMateri.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: AppSizes.spaceM),

                  // Content items
                  ...currentSubMateri.contents.map((content) => _buildContentItem(context, content)),

                  // Code example
                  if (currentSubMateri.codeExample != null) ...[
                    const SizedBox(height: AppSizes.spaceL),
                    _buildCodeSection(context, currentSubMateri),
                  ],

                  const SizedBox(height: AppSizes.spaceXL),
                ],
              ),
            ),
          ),

          // Navigation buttons - Fixed overflow
          _buildNavigationButtons(context, subMateris),
        ],
      ),
    );
  }

  Widget _buildContentItem(BuildContext context, ContentModel content) {
    switch (content.type) {
      case 'text':
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.spaceM),
          child: Text(
            content.content,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  height: 1.7,
                ),
          ),
        );
      case 'note':
        return _buildInfoBox(
          context,
          content.content,
          AppColors.info,
          Icons.lightbulb_outline,
          'Tips',
        );
      case 'warning':
        return _buildInfoBox(
          context,
          content.content,
          AppColors.warning,
          Icons.warning_amber,
          'Perhatian',
        );
      case 'list':
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.spaceM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: content.items?.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.spaceS),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceM),
                  Expanded(
                    child: Text(
                      item,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            height: 1.5,
                          ),
                    ),
                  ),
                ],
              ),
            )).toList() ?? [],
          ),
        );
      case 'code':
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.spaceM),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
            child: HighlightView(
              content.content,
              language: content.language ?? 'java',
              theme: atomOneDarkTheme,
              padding: const EdgeInsets.all(AppSizes.paddingM),
              textStyle: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
              ),
            ),
          ),
        );
      default:
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSizes.spaceM),
          child: Text(content.content),
        );
    }
  }

  Widget _buildInfoBox(
    BuildContext context,
    String content,
    Color color,
    IconData icon,
    String label,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.spaceM),
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: AppSizes.spaceM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: AppSizes.spaceXS),
                Text(
                  content,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.5,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeSection(BuildContext context, SubMateriModel subMateri) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingS),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: const Icon(Icons.code, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: AppSizes.spaceS),
            Text(
              'Contoh Kode',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceM),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
          child: HighlightView(
            subMateri.codeExample!,
            language: 'java',
            theme: atomOneDarkTheme,
            padding: const EdgeInsets.all(AppSizes.paddingM),
            textStyle: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ),
        if (subMateri.codeExplanation != null) ...[
          const SizedBox(height: AppSizes.spaceM),
          Container(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: AppColors.grey600, size: 20),
                const SizedBox(width: AppSizes.spaceS),
                Expanded(
                  child: Text(
                    subMateri.codeExplanation!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.grey700,
                          height: 1.5,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNavigationButtons(BuildContext context, List<SubMateriModel> subMateris) {
    final isFirst = _currentSubMateriIndex == 0;
    final isLast = _currentSubMateriIndex == subMateris.length - 1;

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
            // Previous button
            if (!isFirst)
              Expanded(
                child: SecondaryButton(
                  text: 'Sebelumnya',
                  icon: Icons.arrow_back,
                  onPressed: () {
                    setState(() {
                      _currentSubMateriIndex--;
                    });
                  },
                ),
              ),
            // Spacing between buttons
            if (!isFirst)
              const SizedBox(width: AppSizes.spaceM),
            // Next/Complete button
            Expanded(
              child: isLast
                  ? PrimaryButton(
                      text: 'Selesai',
                      icon: Icons.check,
                      onPressed: () => _completeMateri(subMateris),
                    )
                  : PrimaryButton(
                      text: 'Selanjutnya',
                      icon: Icons.arrow_forward,
                      onPressed: () {
                        setState(() {
                          _currentSubMateriIndex++;
                        });
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _markAsCompleted(String subMateriId, int totalSubMateris) async {
    await ref.read(progressNotifierProvider.notifier).markSubMateriCompleted(
      widget.materiId,
      subMateriId,
      totalSubMateris,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sub materi ditandai selesai ✓'),
          duration: Duration(seconds: 1),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _completeMateri(List<SubMateriModel> subMateris) async {
    // Mark all sub materis as completed at once
    final allSubMateriIds = subMateris.map((s) => s.id).toList();
    await ref.read(progressNotifierProvider.notifier).markAllSubMaterisCompleted(
      widget.materiId,
      allSubMateriIds,
    );
    
    // Add points
    await ref.read(authProvider.notifier).addPoints(10);
    
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Materi berhasil diselesaikan! +10 poin'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }
}
