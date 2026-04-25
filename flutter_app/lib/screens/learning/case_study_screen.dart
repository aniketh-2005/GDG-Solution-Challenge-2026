import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../models/case_study_model.dart';
import '../../services/learning_service.dart';
import '../../widgets/rclos_button.dart';

class CaseStudyScreen extends StatefulWidget {
  final String concept;
  const CaseStudyScreen({super.key, required this.concept});

  @override
  State<CaseStudyScreen> createState() => _CaseStudyScreenState();
}

class _CaseStudyScreenState extends State<CaseStudyScreen> {
  final _service = LearningService();
  final _contextCtrl = TextEditingController();
  bool _loading = false;
  CaseStudyModel? _study;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Future<void> _generate() async {
    setState(() { _loading = true; _study = null; });
    try {
      final study = await _service.generateCaseStudy(
        concept: widget.concept,
        context: _contextCtrl.text.isEmpty ? null : _contextCtrl.text,
      );
      setState(() => _study = study);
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
      appBar: AppBar(title: Text('🌍 ${widget.concept}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Context input
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _contextCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Context (e.g. rural India)',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _loading ? null : _generate,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 20),

            if (_loading)
              const Center(
                child: Column(
                  children: [
                    SizedBox(height: 40),
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Generating case study...'),
                  ],
                ),
              )
            else if (_study != null)
              _buildStudy(_study!),
          ],
        ),
      ),
    );
  }

  Widget _buildStudy(CaseStudyModel study) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Text(study.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))
            .animate().fadeIn().slideY(begin: 0.2),
        const SizedBox(height: 12),

        // Real world application
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.public, color: AppTheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(study.realWorldApplication,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 100.ms),
        const SizedBox(height: 16),

        // Case study body
        const Text('📖 Case Study',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(study.caseStudy, style: const TextStyle(height: 1.6))
            .animate().fadeIn(delay: 200.ms),
        const SizedBox(height: 20),

        // Key takeaways
        const Text('💡 Key Takeaways',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...study.keyTakeaways.asMap().entries.map((e) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24, height: 24,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text('${e.key + 1}',
                      style: const TextStyle(color: Colors.white, fontSize: 12,
                          fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(e.value, style: const TextStyle(height: 1.5))),
            ],
          ).animate().fadeIn(delay: Duration(milliseconds: 300 + e.key * 100)),
        )),
      ],
    );
  }
}
