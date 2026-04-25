import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class ScoreRing extends StatelessWidget {
  final double score;
  final double maxScore;
  final String label;
  final double size;

  const ScoreRing({
    super.key,
    required this.score,
    this.maxScore = 100,
    required this.label,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (score / maxScore).clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 10,
              backgroundColor: AppTheme.primary.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(
                progress >= 0.7
                    ? AppTheme.success
                    : progress >= 0.4
                        ? AppTheme.warning
                        : AppTheme.error,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                score.toInt().toString(),
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold),
              ),
              Text(label,
                  style: TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}
