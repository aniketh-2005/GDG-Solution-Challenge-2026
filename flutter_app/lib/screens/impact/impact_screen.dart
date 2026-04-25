import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/impact_provider.dart';
import '../../models/impact_model.dart';
import '../../widgets/score_ring.dart';

class ImpactScreen extends ConsumerWidget {
  const ImpactScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('Error: $e'))),
      data: (user) {
        if (user == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final impactAsync = ref.watch(impactProvider(user.uid));

        return Scaffold(
          appBar: AppBar(
            title: const Text('📊 My Impact'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.invalidate(impactProvider(user.uid)),
              ),
            ],
          ),
          body: impactAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => _buildBody(context, _fallbackImpact(user.uid, user.impactScore)),
            data: (impact) => _buildBody(context, impact),
          ),
        );
      },
    );
  }

  ImpactModel _fallbackImpact(String uid, double score) => ImpactModel(
        userId: uid,
        impactScore: score,
        totalSolutions: 0,
        validatedSolutions: 0,
        problemsCreated: 0,
        feedbacksGiven: 0,
        badge: score >= 200 ? 'Champion' : score >= 100 ? 'Innovator' : score >= 40 ? 'Contributor' : 'Beginner',
        breakdown: {'solutions_submitted': 0, 'solutions_validated': 0, 'problems_created': 0, 'feedbacks_given': 0},
      );

  Widget _buildBody(BuildContext context, ImpactModel impact) {
    final badgeColor = AppTheme.badgeColors[impact.badge] ?? AppTheme.textSecondary;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Hero card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primary, AppTheme.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                ScoreRing(score: impact.impactScore, maxScore: 300, label: 'Impact', size: 140)
                    .animate().scale(delay: 200.ms),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(20)),
                  child: Text('🏆 ${impact.badge}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ).animate().fadeIn(delay: 400.ms),
              ],
            ),
          ).animate().fadeIn().slideY(begin: 0.2),
          const SizedBox(height: 20),

          // Stats grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _StatCard(icon: Icons.lightbulb, label: 'Solutions', value: impact.totalSolutions.toString(), color: const Color(0xFF52B788)),
              _StatCard(icon: Icons.verified, label: 'Validated', value: impact.validatedSolutions.toString(), color: const Color(0xFF2D6A4F)),
              _StatCard(icon: Icons.science, label: 'Problems', value: impact.problemsCreated.toString(), color: const Color(0xFFFF6B35)),
              _StatCard(icon: Icons.rate_review, label: 'Feedbacks', value: impact.feedbacksGiven.toString(), color: const Color(0xFF6C63FF)),
            ],
          ).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 20),

          // Breakdown
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Score Breakdown', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 16),
                ...impact.breakdown.entries.map((e) => _BreakdownRow(
                      label: e.key.replaceAll('_', ' '),
                      points: (e.value as num).toInt(),
                      total: impact.impactScore > 0 ? impact.impactScore.toInt() : 1,
                    )),
              ],
            ),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 20),

          _BadgeProgressCard(currentBadge: impact.badge, score: impact.impactScore)
              .animate().fadeIn(delay: 500.ms),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 28),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: TextStyle(fontSize: 12, color: color.withOpacity(0.8))),
          ]),
        ],
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  final String label;
  final int points;
  final int total;
  const _BreakdownRow({required this.label, required this.points, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = (points / total).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: const TextStyle(fontSize: 13)),
          Text('$points pts', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 6,
            backgroundColor: AppTheme.primary.withOpacity(0.1),
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
          ),
        ),
      ]),
    );
  }
}

class _BadgeProgressCard extends StatelessWidget {
  final String currentBadge;
  final double score;
  const _BadgeProgressCard({required this.currentBadge, required this.score});

  @override
  Widget build(BuildContext context) {
    final badges = [
      ('Beginner', 0, AppTheme.textSecondary),
      ('Contributor', 40, const Color(0xFF52B788)),
      ('Innovator', 100, const Color(0xFFAD85FF)),
      ('Champion', 200, const Color(0xFFFFD700)),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Badge Progression', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: badges.map((b) {
            final unlocked = score >= b.$2;
            return Column(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(shape: BoxShape.circle, color: unlocked ? b.$3 : Colors.grey[200]),
                child: Icon(Icons.emoji_events, color: unlocked ? Colors.white : Colors.grey[400], size: 24),
              ),
              const SizedBox(height: 4),
              Text(b.$1, style: TextStyle(fontSize: 10, fontWeight: b.$1 == currentBadge ? FontWeight.bold : FontWeight.normal, color: unlocked ? b.$3 : Colors.grey)),
              Text('${b.$2}+', style: TextStyle(fontSize: 9, color: Colors.grey[400])),
            ]);
          }).toList(),
        ),
      ]),
    );
  }
}
