class LearningPathModel {
  final String currentConcept;
  final List<String> completed;
  final List<String> nextConcepts;
  final String suggestedFocus;

  LearningPathModel({
    required this.currentConcept,
    required this.completed,
    required this.nextConcepts,
    required this.suggestedFocus,
  });

  factory LearningPathModel.fromJson(Map<String, dynamic> json) => LearningPathModel(
    currentConcept: json['current_concept'] ?? '',
    completed: List<String>.from(json['completed'] ?? []),
    nextConcepts: List<String>.from(json['next_concepts'] ?? []),
    suggestedFocus: json['suggested_focus'] ?? '',
  );
}
