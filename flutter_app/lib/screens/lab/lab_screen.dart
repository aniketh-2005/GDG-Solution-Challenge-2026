import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/lab_provider.dart';
import '../../models/problem_model.dart';
import '../../widgets/info_card.dart';
import 'create_problem_screen.dart';
import 'problem_detail_screen.dart';

class LabScreen extends ConsumerWidget {
  const LabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final domain = ref.watch(selectedDomainProvider);
    final problemsAsync = ref.watch(problemsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🔬 Reality Lab'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(problemsProvider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const CreateProblemScreen()));
          ref.invalidate(problemsProvider);
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Problem'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Domain filter chips
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _DomainChip(label: 'All', selected: domain == null,
                    onTap: () => ref.read(selectedDomainProvider.notifier).state = null),
                ...AppConstants.domains.map((d) => _DomainChip(
                  label: d,
                  selected: domain == d,
                  onTap: () => ref.read(selectedDomainProvider.notifier).state = d,
                )),
              ],
            ),
          ),

          // Problems list
          Expanded(
            child: problemsAsync.when(
              loading: () => _buildShimmer(),
              error: (e, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: AppTheme.error),
                    const SizedBox(height: 8),
                    Text(e.toString(), textAlign: TextAlign.center),
                    TextButton(
                      onPressed: () => ref.invalidate(problemsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (problems) => problems.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.science_outlined, size: 64,
                              color: AppTheme.textSecondary),
                          SizedBox(height: 12),
                          Text('No problems yet.\nBe the first to add one!',
                              textAlign: TextAlign.center),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: problems.length,
                      itemBuilder: (_, i) => _ProblemTile(
                        problem: problems[i],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProblemDetailScreen(problemId: problems[i].id),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          height: 100,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _DomainChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DomainChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppTheme.primary : const Color(0xFFDEE2E6),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppTheme.textPrimary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class _ProblemTile extends StatelessWidget {
  final ProblemModel problem;
  final VoidCallback onTap;

  const _ProblemTile({required this.problem, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      title: problem.title,
      subtitle: problem.description,
      onTap: onTap,
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(problem.domain,
                style: const TextStyle(
                    fontSize: 11, color: AppTheme.primary,
                    fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 4),
          Text('${problem.solutionCount} solutions',
              style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
      child: problem.location != null
          ? Row(
              children: [
                const Icon(Icons.location_on, size: 14, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text(problem.location!,
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
              ],
            )
          : null,
    );
  }
}
