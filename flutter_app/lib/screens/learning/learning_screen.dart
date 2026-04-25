import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../services/learning_service.dart';
import '../../models/evaluation_model.dart';
import '../../models/learning_path_model.dart';
import '../../widgets/rclos_button.dart';
import '../../widgets/info_card.dart';
import '../../widgets/score_ring.dart';
import 'case_study_screen.dart';

class LearningScreen extends ConsumerStatefulWidget {
  const LearningScreen({super.key});

  @override
  ConsumerState<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends ConsumerState<LearningScreen> {
  final _service = LearningService();
  final _conceptCtrl = TextEditingController();
  final _questionCtrl = TextEditingController();
  final _answerCtrl = TextEditingController();

  bool _loading = false;
  bool _pathLoading = true;
  EvaluationModel? _result;
  LearningPathModel? _path;

  @override
  void initState() {
    super.initState();
    _loadPath();
  }

  Future<void> _loadPath() async {
    try {
      final path = await _service.getLearningPath();
      if (mounted) setState(() { _path = path; _pathLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _pathLoading = false);
    }
  }

  Future<void> _evaluate() async {
    if (_conceptCtrl.text.isEmpty || _answerCtrl.text.isEmpty) return;
    setState(() { _loading = true; _result = null; });
    try {
      final result = await _service.evaluateAnswer(
        concept: _conceptCtrl.text.trim(),
        question: _questionCtrl.text.trim().isEmpty
            ? 'Explain ${_conceptCtrl.text.trim()}'
            : _questionCtrl.text.trim(),
        userAnswer: _answerCtrl.text.trim(),
      );
      setState(() => _result = result);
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('🧠 AI Learning'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPath,
            tooltip: 'Refresh path',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Learning Path Card
            if (_pathLoading)
              const Center(child: CircularProgressIndicator())
            else if (_path != null)
              _buildPathCard(_path!),

            const SizedBox(height: 20),
            const Text('Evaluate Your Answer',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            TextFormField(
              controller: _conceptCtrl,
              decoration: const InputDecoration(
                labelText: 'Concept (e.g. solar energy)',
                prefixIcon: Icon(Icons.lightbulb_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _questionCtrl,
              decoration: const InputDecoration(
                labelText: 'Question (optional)',
                prefixIcon: Icon(Icons.help_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _answerCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Your Answer',
                prefixIcon: Icon(Icons.edit_outlined),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),

            RclosButton(
              label: 'Evaluate Answer',
              isLoading: _loading,
              onPressed: _evaluate,
              icon: Icons.psychology,
            ),

            // Result
            if (_result != null) ...[
              const SizedBox(height: 24),
              _buildResultCard(_result!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPathCard(LearningPathModel path) {
    return InfoCard(
      title: '📍 Your Learning Path',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.play_circle, color: AppTheme.primary, size: 18),
              const SizedBox(width: 6),
              Text('Now: ${path.currentConcept}',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          if (path.completed.isNotEmpty) ...[
            Text('✅ Completed: ${path.completed.join(", ")}',
                style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
            const SizedBox(height: 4),
          ],
          Text('⏭ Next: ${path.nextConcepts.take(2).join(", ")}',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          const SizedBox(height: 12),
          RclosButton(
            label: 'Generate Case Study',
            outlined: true,
            icon: Icons.public,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CaseStudyScreen(concept: path.suggestedFocus),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(EvaluationModel result) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: result.levelColor.withOpacity(0.4), width: 2),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              ScoreRing(score: result.score.toDouble(), label: 'Score'),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: result.levelColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        result.understandingLevel.toUpperCase(),
                        style: TextStyle(
                          color: result.levelColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(result.insight, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
          if (result.misconception != null) ...[
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.warning_amber, color: AppTheme.warning, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Misconception: ${result.misconception}',
                      style: const TextStyle(fontSize: 13)),
                ),
              ],
            ),
          ],
          const Divider(height: 24),
          Row(
            children: [
              const Icon(Icons.arrow_forward, color: AppTheme.primary, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Next: ${result.nextTopic}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CaseStudyScreen(concept: result.nextTopic),
                  ),
                ),
                child: const Text('Explore →'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
