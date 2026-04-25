import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/problem_model.dart';
import '../../models/solution_model.dart';
import '../../services/lab_service.dart';
import '../../widgets/rclos_button.dart';
import 'feedback_screen.dart';

class SubmitSolutionScreen extends StatefulWidget {
  final ProblemModel problem;
  const SubmitSolutionScreen({super.key, required this.problem});

  @override
  State<SubmitSolutionScreen> createState() => _SubmitSolutionScreenState();
}

class _SubmitSolutionScreenState extends State<SubmitSolutionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = LabService();
  final _descCtrl = TextEditingController();
  final _approachCtrl = TextEditingController();
  final _resourceCtrl = TextEditingController();
  final List<String> _resources = [];
  bool _loading = false;
  SolutionModel? _submitted;

  void _addResource() {
    final r = _resourceCtrl.text.trim();
    if (r.isNotEmpty) {
      setState(() { _resources.add(r); _resourceCtrl.clear(); });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final sol = await _service.submitSolution(
        problemId: widget.problem.id,
        description: _descCtrl.text.trim(),
        approach: _approachCtrl.text.trim(),
        resourcesUsed: _resources,
      );
      setState(() => _submitted = sol);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.error),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_submitted != null) return _buildSuccess(_submitted!);

    return Scaffold(
      appBar: AppBar(title: const Text('Submit Solution')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Problem summary
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('📌 ${widget.problem.title}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Your Solution *',
                  prefixIcon: Icon(Icons.lightbulb_outline),
                  alignLabelWithHint: true,
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _approachCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Approach / Method *',
                  prefixIcon: Icon(Icons.route_outlined),
                  alignLabelWithHint: true,
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),

              // Resources
              const Text('Resources Used',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _resourceCtrl,
                      decoration: const InputDecoration(
                        hintText: 'e.g. solar panel, rope',
                        prefixIcon: Icon(Icons.add_circle_outline),
                      ),
                      onFieldSubmitted: (_) => _addResource(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _addResource,
                    icon: const Icon(Icons.add),
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              if (_resources.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _resources
                      .map((r) => Chip(
                            label: Text(r, style: const TextStyle(fontSize: 12)),
                            onDeleted: () =>
                                setState(() => _resources.remove(r)),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 24),

              RclosButton(
                label: 'Submit Solution',
                isLoading: _loading,
                onPressed: _submit,
                icon: Icons.send,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccess(SolutionModel sol) {
    final passed = sol.constraintCheck?['passed'] == true;
    return Scaffold(
      appBar: AppBar(title: const Text('Solution Submitted')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              passed ? Icons.check_circle : Icons.pending,
              size: 80,
              color: passed ? AppTheme.success : AppTheme.warning,
            ),
            const SizedBox(height: 16),
            Text(
              passed ? 'Solution Validated! ✅' : 'Solution Submitted ⏳',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              sol.constraintCheck?['notes'] ?? 'Your solution is under review.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 32),
            RclosButton(
              label: 'Give Feedback on Solutions',
              outlined: true,
              icon: Icons.rate_review,
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => FeedbackScreen(solutionId: sol.id),
                ),
              ),
            ),
            const SizedBox(height: 12),
            RclosButton(
              label: 'Back to Lab',
              onPressed: () => Navigator.popUntil(
                  context, (r) => r.isFirst || r.settings.name == '/home'),
            ),
          ],
        ),
      ),
    );
  }
}
