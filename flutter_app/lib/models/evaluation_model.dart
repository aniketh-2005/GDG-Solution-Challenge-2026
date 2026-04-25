import 'package:flutter/material.dart';

class EvaluationModel {
  final String understandingLevel;
  final int score;
  final String insight;
  final String nextTopic;
  final String? misconception;

  EvaluationModel({
    required this.understandingLevel,
    required this.score,
    required this.insight,
    required this.nextTopic,
    this.misconception,
  });

  factory EvaluationModel.fromJson(Map<String, dynamic> json) => EvaluationModel(
    understandingLevel: json['understanding_level'] ?? 'partial',
    score: json['score'] ?? 50,
    insight: json['insight'] ?? '',
    nextTopic: json['next_topic'] ?? '',
    misconception: json['misconception'],
  );

  Color get levelColor {
    switch (understandingLevel) {
      case 'strong': return const Color(0xFF2D6A4F);
      case 'partial': return const Color(0xFFFFB703);
      default: return const Color(0xFFE63946);
    }
  }
}
