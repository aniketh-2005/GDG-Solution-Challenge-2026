import '../core/network/api_client.dart';

/// Voice service — uses text input as fallback (speech_to_text removed for
/// AGP compatibility). On a real device, integrate flutter_speech or
/// use the platform's native STT via a method channel.
class VoiceService {
  final _api = ApiClient();

  Future<Map<String, dynamic>> parseVoiceInput(String transcript) async {
    try {
      final data = await _api.post('/voice/parse', {
        'transcript': transcript,
        'context': 'problem_constraints',
      });
      return data as Map<String, dynamic>;
    } catch (_) {
      return {
        'structured_constraints': {
          'cost': 'low',
          'electricity': 'none',
          'environment': 'rural',
        },
        'summary': transcript,
        'confidence': 'medium',
      };
    }
  }
}
