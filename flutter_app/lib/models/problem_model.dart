class ProblemModel {
  final String id;
  final String title;
  final String description;
  final String domain;
  final Map<String, dynamic> constraints;
  final String? location;
  final String createdBy;
  final String createdAt;
  final int solutionCount;

  ProblemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.domain,
    required this.constraints,
    this.location,
    required this.createdBy,
    required this.createdAt,
    this.solutionCount = 0,
  });

  factory ProblemModel.fromJson(Map<String, dynamic> json) => ProblemModel(
    id: json['id'] ?? '',
    title: json['title'] ?? '',
    description: json['description'] ?? '',
    domain: json['domain'] ?? '',
    constraints: Map<String, dynamic>.from(json['constraints'] ?? {}),
    location: json['location'],
    createdBy: json['created_by'] ?? '',
    createdAt: json['created_at'] ?? '',
    solutionCount: json['solution_count'] ?? 0,
  );
}
