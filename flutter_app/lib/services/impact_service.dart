import '../core/network/api_client.dart';
import '../models/impact_model.dart';

class ImpactService {
  final _api = ApiClient();

  Future<ImpactModel> getImpact(String userId) async {
    try {
      final data = await _api.get('/impact/$userId');
      return ImpactModel.fromJson(data);
    } catch (_) {
      // Fallback when backend unreachable — show zeroed state, not fake data
      return ImpactModel(
        userId: userId,
        impactScore: 0.0,
        totalSolutions: 0,
        validatedSolutions: 0,
        problemsCreated: 0,
        feedbacksGiven: 0,
        badge: 'Beginner',
        breakdown: {
          'solutions_submitted': 0,
          'solutions_validated': 0,
          'problems_created': 0,
          'feedbacks_given': 0,
        },
      );
    }
  }
}
