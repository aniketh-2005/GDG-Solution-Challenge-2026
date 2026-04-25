import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../services/lab_service.dart';
import '../../widgets/rclos_button.dart';
import '../../widgets/voice_input_button.dart';

class CreateProblemScreen extends StatefulWidget {
  const CreateProblemScreen({super.key});

  @override
  State<CreateProblemScreen> createState() => _CreateProblemScreenState();
}

class _CreateProblemScreenState extends State<CreateProblemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = LabService();

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();

  String _domain = 'health';
  Map<String, dynamic> _constraints = {};
  bool _loading = false;

  void _onVoiceParsed(String transcript, Map<String, dynamic> parsed) {
    final constraints = parsed['structured_constraints'] as Map? ?? {};
    final summary = parsed['summary'] as String? ?? '';
    setState(() {
      _constraints = Map<String, dynamic>.from(constraints);
      if (_descCtrl.text.isEmpty && summary.isNotEmpty) {
        _descCtrl.text = summary;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ Voice parsed into constraints!')),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _service.createProblem(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        domain: _domain,
        constraints: _constraints,
        location: _locationCtrl.text.isEmpty ? null : _locationCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Problem created!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppTheme.error),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Real-World Problem')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Voice input section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    const Text('🎙 Describe with Voice',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text('Speak your problem – we\'ll extract constraints automatically',
                        style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    VoiceInputButton(onParsed: _onVoiceParsed),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Parsed constraints preview
              if (_constraints.isNotEmpty) ...[
                const Text('Extracted Constraints',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _constraints.entries
                      .where((e) => e.value != null && e.value.toString().isNotEmpty)
                      .map((e) => Chip(
                            label: Text('${e.key}: ${e.value}',
                                style: const TextStyle(fontSize: 12)),
                            backgroundColor: AppTheme.primary.withOpacity(0.1),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
              ],

              // Form fields
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Problem Title *',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description *',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                ),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _locationCtrl,
                decoration: const InputDecoration(
                  labelText: 'Location (optional)',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 16),

              // Domain selector
              const Text('Domain', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AppConstants.domains.map((d) {
                  final selected = _domain == d;
                  return GestureDetector(
                    onTap: () => setState(() => _domain = d),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primary : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? AppTheme.primary
                              : const Color(0xFFDEE2E6),
                        ),
                      ),
                      child: Text(d,
                          style: TextStyle(
                            color: selected ? Colors.white : AppTheme.textPrimary,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            fontSize: 13,
                          )),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              RclosButton(
                label: 'Post Problem',
                isLoading: _loading,
                onPressed: _submit,
                icon: Icons.upload,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
