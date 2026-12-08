import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// `.hero` – gradient progress card used on Home and History.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.stat,
    required this.statSuffix,
    required this.progress,
    this.pill,
    this.eyebrowAbove = false,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final String stat;
  final String statSuffix;
  final double progress;
  final String? pill;
  final bool eyebrowAbove;

  @override
  Widget build(BuildContext context) {
    final eyebrowText = Text(
      eyebrow.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.7,
        color: AppColors.onHeroMuted,
      ),
    );

    return Container(
      margin: const EdgeInsets.only(top: 18, bottom: 22),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroStart, AppColors.heroEnd],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppShadows.hero,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrowAbove) ...[eyebrowText, const SizedBox(height: 5)],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!eyebrowAbove) eyebrowText,
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.onHeroMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text.rich(
                TextSpan(
                  text: stat,
                  children: [
                    TextSpan(
                      text: statSuffix,
                      style: const TextStyle(
                        fontSize: 17,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.5,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: AppColors.white22,
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          if (pill != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.white16,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                pill!,
                style: const TextStyle(fontSize: 11, color: Colors.white),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
