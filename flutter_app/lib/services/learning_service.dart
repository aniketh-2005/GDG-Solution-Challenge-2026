import '../core/network/api_client.dart';
import '../models/evaluation_model.dart';
import '../models/learning_path_model.dart';
import '../models/case_study_model.dart';

class LearningService {
  final _api = ApiClient();

  Future<EvaluationModel> evaluateAnswer({
    required String concept,
    required String question,
    required String userAnswer,
  }) async {
    try {
      final data = await _api.post('/learning/evaluate-answer', {
        'concept': concept,
        'question': question,
        'user_answer': userAnswer,
      });
      return EvaluationModel.fromJson(data);
    } catch (_) {
      // Mock response when backend is offline
      return EvaluationModel(
        understandingLevel: 'partial',
        score: 68,
        insight:
            'Good attempt! You covered the basics of $concept. Try to include more specific details about the mechanism.',
        nextTopic: 'Advanced $concept Applications',
        misconception: null,
      );
    }
  }

  Future<LearningPathModel> getLearningPath() async {
    try {
      final data = await _api.get('/learning/learning-path');
      return LearningPathModel.fromJson(data);
    } catch (_) {
      return LearningPathModel(
        currentConcept: 'Solar Energy',
        completed: ['Introduction', 'Problem Identification'],
        nextConcepts: ['Solution Design', 'Prototyping', 'Impact Measurement'],
        suggestedFocus: 'Solution Design',
      );
    }
  }

  Future<CaseStudyModel> generateCaseStudy({
    required String concept,
    String? context,
  }) async {
    try {
      final data = await _api.post('/reality-bridge/generate-case-study', {
        'concept': concept,
        if (context != null) 'context': context,
      });
      return CaseStudyModel.fromJson(data);
    } catch (_) {
      return CaseStudyModel(
        concept: concept,
        title: '$concept in Rural India',
        realWorldApplication:
            '$concept is being used to solve everyday problems in underserved communities.',
        caseStudy:
            'In a small village in Rajasthan, a group of students applied the principles of $concept to address a critical local challenge. '
            'With limited resources and no electricity, they designed a low-cost solution that improved the lives of over 200 families. '
            'The project was recognized by the district government and replicated in 5 neighboring villages.',
        keyTakeaways: [
          'Real-world problems require creative, context-aware solutions',
          '$concept can be applied with minimal resources',
          'Community involvement is key to sustainable impact',
        ],
      );
    }
  }
}
