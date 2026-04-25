import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../models/problem_model.dart';
import '../../providers/lab_provider.dart';
import '../../widgets/rclos_button.dart';
import 'submit_solution_screen.dart';

class ProblemDetailScreen extends ConsumerWidget {
  final String problemId;
  const ProblemDetailScreen({super.key, required this.problemId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final problemAsync = ref.watch(problemDetailProvider(problemId));

    return Scaffold(
      appBar: AppBar(title: const Text('Problem Details')),
      body: problemAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (problem) => _buildBody(context, problem),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProblemModel problem) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Domain badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(problem.domain.toUpperCase(),
                style: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
          ),
          const SizedBox(height: 12),

          Text(problem.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),

          if (problem.location != null)
            Row(
              children: [
                const Icon(Icons.location_on, size: 16, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text(problem.location!,
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              ],
            ),
          const SizedBox(height: 16),

          Text(problem.description, style: const TextStyle(height: 1.6, fontSize: 15)),
          const SizedBox(height: 20),

          // Constraints
          if (problem.constraints.isNotEmpty) ...[
            const Text('⚙️ Constraints',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            ...problem.constraints.entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  _constraintIcon(e.key),
                  const SizedBox(width: 8),
                  Text('${e.key}: ',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(e.value.toString()),
                ],
              ),
            )),
            const SizedBox(height: 16),
          ],

          // Stats
          Row(
            children: [
              _StatChip(
                icon: Icons.lightbulb_outline,
                label: '${problem.solutionCount} Solutions',
              ),
            ],
          ),
          const SizedBox(height: 24),

          RclosButton(
            label: 'Submit a Solution',
            icon: Icons.upload,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SubmitSolutionScreen(problem: problem),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _constraintIcon(String key) {
    final icons = {
      'cost': Icons.attach_money,
      'electricity': Icons.bolt,
      'environment': Icons.nature,
    };
    return Icon(icons[key] ?? Icons.info_outline,
        size: 18, color: AppTheme.primary);
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.primary),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.primary,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
