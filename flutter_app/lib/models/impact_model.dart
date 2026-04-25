class ImpactModel {
  final String userId;
  final double impactScore;
  final int totalSolutions;
  final int validatedSolutions;
  final int problemsCreated;
  final int feedbacksGiven;
  final String badge;
  final Map<String, dynamic> breakdown;

  ImpactModel({
    required this.userId,
    required this.impactScore,
    required this.totalSolutions,
    required this.validatedSolutions,
    required this.problemsCreated,
    required this.feedbacksGiven,
    required this.badge,
    required this.breakdown,
  });

  factory ImpactModel.fromJson(Map<String, dynamic> json) => ImpactModel(
    userId: json['user_id'] ?? '',
    impactScore: (json['impact_score'] ?? 0).toDouble(),
    totalSolutions: json['total_solutions'] ?? 0,
    validatedSolutions: json['validated_solutions'] ?? 0,
    problemsCreated: json['problems_created'] ?? 0,
    feedbacksGiven: json['feedbacks_given'] ?? 0,
    badge: json['badge'] ?? 'Beginner',
    breakdown: Map<String, dynamic>.from(json['breakdown'] ?? {}),
  );
}
