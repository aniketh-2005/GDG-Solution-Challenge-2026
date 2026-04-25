import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../services/lab_service.dart';
import '../../widgets/rclos_button.dart';

class FeedbackScreen extends StatefulWidget {
  final String solutionId;
  const FeedbackScreen({super.key, required this.solutionId});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _service = LabService();
  final _commentCtrl = TextEditingController();
  int _rating = 3;
  bool _loading = false;
  bool _submitted = false;

  Future<void> _submit() async {
    setState(() => _loading = true);
    try {
      await _service.submitFeedback(
        solutionId: widget.solutionId,
        rating: _rating,
        comment: _commentCtrl.text.isEmpty ? null : _commentCtrl.text.trim(),
      );
      setState(() => _submitted = true);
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
    if (_submitted) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.favorite, size: 72, color: AppTheme.accent),
              const SizedBox(height: 16),
              const Text('Thank you for your feedback!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Your input helps improve real-world solutions.',
                  style: TextStyle(color: AppTheme.textSecondary)),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: RclosButton(
                  label: 'Done',
                  onPressed: () =>
                      Navigator.popUntil(context, (r) => r.isFirst),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Rate this Solution')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('How helpful was this solution?',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),

            // Star rating
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return GestureDetector(
                    onTap: () => setState(() => _rating = star),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        star <= _rating ? Icons.star : Icons.star_border,
                        size: 44,
                        color: star <= _rating
                            ? AppTheme.warning
                            : AppTheme.textSecondary,
                      ),
                    ),
                  );
                }),
              ),
            ),
            Center(
              child: Text(
                _ratingLabel(_rating),
                style: TextStyle(
                    color: AppTheme.textSecondary, fontStyle: FontStyle.italic),
              ),
            ),
            const SizedBox(height: 24),

            TextFormField(
              controller: _commentCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Comment (optional)',
                prefixIcon: Icon(Icons.comment_outlined),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),

            RclosButton(
              label: 'Submit Feedback',
              isLoading: _loading,
              onPressed: _submit,
              icon: Icons.send,
            ),
          ],
        ),
      ),
    );
  }

  String _ratingLabel(int r) {
    const labels = ['', 'Not helpful', 'Needs work', 'Okay', 'Good', 'Excellent!'];
    return labels[r];
  }
}
