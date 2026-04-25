class SolutionModel {
  final String id;
  final String problemId;
  final String description;
  final String approach;
  final List<String> resourcesUsed;
  final String submittedBy;
  final String submittedAt;
  final String validationStatus;
  final Map<String, dynamic>? constraintCheck;

  SolutionModel({
    required this.id,
    required this.problemId,
    required this.description,
    required this.approach,
    required this.resourcesUsed,
    required this.submittedBy,
    required this.submittedAt,
    required this.validationStatus,
    this.constraintCheck,
  });

  factory SolutionModel.fromJson(Map<String, dynamic> json) => SolutionModel(
    id: json['id'] ?? '',
    problemId: json['problem_id'] ?? '',
    description: json['description'] ?? '',
    approach: json['approach'] ?? '',
    resourcesUsed: List<String>.from(json['resources_used'] ?? []),
    submittedBy: json['submitted_by'] ?? '',
    submittedAt: json['submitted_at'] ?? '',
    validationStatus: json['validation_status'] ?? 'pending',
    constraintCheck: json['constraint_check'],
  );
}
