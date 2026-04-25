import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../services/voice_service.dart';

/// Text-based voice input widget.
/// Type your constraint description and tap Parse — backend extracts structure.
class VoiceInputButton extends StatefulWidget {
  final void Function(String transcript, Map<String, dynamic> parsed) onParsed;

  const VoiceInputButton({super.key, required this.onParsed});

  @override
  State<VoiceInputButton> createState() => _VoiceInputButtonState();
}

class _VoiceInputButtonState extends State<VoiceInputButton> {
  final _ctrl = TextEditingController();
  final _service = VoiceService();
  bool _loading = false;

  Future<void> _parse() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() => _loading = true);
    try {
      final parsed = await _service.parseVoiceInput(text);
      widget.onParsed(text, parsed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'e.g. "We need something cheap, no electricity, works in remote area"',
                  hintStyle: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  prefixIcon: const Icon(Icons.mic, color: AppTheme.primary),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _loading ? null : _parse,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _loading
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.auto_fix_high, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text('Describe constraints in plain words → AI extracts structure',
            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
      ],
    );
  }
}
