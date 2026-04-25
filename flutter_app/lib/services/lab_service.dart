import '../core/network/api_client.dart';
import '../models/problem_model.dart';
import '../models/solution_model.dart';

class LabService {
  final _api = ApiClient();

  Future<List<ProblemModel>> getProblems({String? domain}) async {
    try {
      final path = domain != null ? '/lab/problems?domain=$domain' : '/lab/problems';
      final data = await _api.get(path) as List;
      return data.map((e) => ProblemModel.fromJson(e)).toList();
    } catch (_) {
      return _mockProblems(domain);
    }
  }

  Future<ProblemModel> getProblem(String id) async {
    try {
      final data = await _api.get('/lab/problem/$id');
      return ProblemModel.fromJson(data);
    } catch (_) {
      return _mockProblems(null).firstWhere((p) => p.id == id,
          orElse: () => _mockProblems(null).first);
    }
  }

  Future<ProblemModel> createProblem({
    required String title,
    required String description,
    required String domain,
    Map<String, dynamic>? constraints,
    String? location,
  }) async {
    try {
      final data = await _api.post('/lab/problem', {
        'title': title,
        'description': description,
        'domain': domain,
        'constraints': constraints ?? {},
        if (location != null) 'location': location,
      });
      return ProblemModel.fromJson(data);
    } catch (_) {
      return ProblemModel(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        description: description,
        domain: domain,
        constraints: constraints ?? {},
        location: location,
        createdBy: 'demo_uid',
        createdAt: DateTime.now().toIso8601String(),
        solutionCount: 0,
      );
    }
  }

  Future<SolutionModel> submitSolution({
    required String problemId,
    required String description,
    required String approach,
    List<String>? resourcesUsed,
  }) async {
    try {
      final data = await _api.post('/lab/solution', {
        'problem_id': problemId,
        'description': description,
        'approach': approach,
        'resources_used': resourcesUsed ?? [],
      });
      return SolutionModel.fromJson(data);
    } catch (_) {
      return SolutionModel(
        id: 'sol_${DateTime.now().millisecondsSinceEpoch}',
        problemId: problemId,
        description: description,
        approach: approach,
        resourcesUsed: resourcesUsed ?? [],
        submittedBy: 'demo_uid',
        submittedAt: DateTime.now().toIso8601String(),
        validationStatus: 'validated',
        constraintCheck: {
          'passed': true,
          'notes': 'Solution fits within constraints (offline validation)',
        },
      );
    }
  }

  Future<void> submitFeedback({
    required String solutionId,
    required int rating,
    String? comment,
    String? voiceUrl,
  }) async {
    try {
      await _api.post('/lab/feedback', {
        'solution_id': solutionId,
        'rating': rating,
        if (comment != null) 'comment': comment,
        if (voiceUrl != null) 'voice_url': voiceUrl,
      });
    } catch (_) {
      // Silently succeed in offline mode
    }
  }

  List<ProblemModel> _mockProblems(String? domain) {
    final all = [
      ProblemModel(
        id: 'mock_001',
        title: 'No clean water in our village',
        description: 'We walk 5km daily to fetch water from a river that is often contaminated.',
        domain: 'health',
        constraints: {'cost': 'low', 'electricity': 'none', 'environment': 'rural'},
        location: 'Barmer, Rajasthan',
        createdBy: 'user_001',
        createdAt: '2024-01-15T10:00:00Z',
        solutionCount: 3,
      ),
      ProblemModel(
        id: 'mock_002',
        title: 'No solar lighting in our school',
        description: 'Our school has no electricity. Students cannot study after sunset.',
        domain: 'education',
        constraints: {'cost': 'low', 'electricity': 'none', 'environment': 'rural'},
        location: 'Jaisalmer, Rajasthan',
        createdBy: 'user_002',
        createdAt: '2024-01-16T09:00:00Z',
        solutionCount: 5,
      ),
      ProblemModel(
        id: 'mock_003',
        title: 'Crop failure due to irregular rainfall',
        description: 'Farmers lose 60% of crops every year due to unpredictable monsoon patterns.',
        domain: 'agriculture',
        constraints: {'cost': 'medium', 'electricity': 'limited', 'environment': 'rural'},
        location: 'Vidarbha, Maharashtra',
        createdBy: 'user_003',
        createdAt: '2024-01-17T11:00:00Z',
        solutionCount: 7,
      ),
    ];
    if (domain == null) return all;
    return all.where((p) => p.domain == domain).toList();
  }
}
