class CaseStudyModel {
  final String concept;
  final String title;
  final String realWorldApplication;
  final String caseStudy;
  final List<String> keyTakeaways;

  CaseStudyModel({
    required this.concept,
    required this.title,
    required this.realWorldApplication,
    required this.caseStudy,
    required this.keyTakeaways,
  });

  factory CaseStudyModel.fromJson(Map<String, dynamic> json) => CaseStudyModel(
    concept: json['concept'] ?? '',
    title: json['title'] ?? '',
    realWorldApplication: json['real_world_application'] ?? '',
    caseStudy: json['case_study'] ?? '',
    keyTakeaways: List<String>.from(json['key_takeaways'] ?? []),
  );
}
