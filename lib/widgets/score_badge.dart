import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ScoreStyle {
  final Color bg;
  final Color fg;
  final Color ring;
  final String label;

  const ScoreStyle({
    required this.bg,
    required this.fg,
    required this.ring,
    required this.label,
  });

  factory ScoreStyle.fromScore(int score) {
    if (score >= 80) {
      return const ScoreStyle(
        bg: AppColors.goodBg,
        fg: AppColors.goodText,
        ring: AppColors.goodRing,
        label: 'Good',
      );
    }
    if (score >= 72) {
      return const ScoreStyle(
        bg: AppColors.moderateBg,
        fg: AppColors.moderateText,
        ring: AppColors.moderateRing,
        label: 'Moderate',
      );
    }
    return const ScoreStyle(
      bg: AppColors.avoidBg,
      fg: AppColors.avoidText,
      ring: AppColors.avoidRing,
      label: 'Avoid',
    );
  }
}

class ScoreBadge extends StatelessWidget {
  final int score;
  final bool showIcon;
  final String? customLabel;

  const ScoreBadge({
    super.key,
    required this.score,
    this.showIcon = true,
    this.customLabel,
  });

  @override
  Widget build(BuildContext context) {
    final style = ScoreStyle.fromScore(score);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(Icons.auto_awesome, size: 12, color: style.fg),
            const SizedBox(width: 4),
          ],
          Text(
            customLabel ?? '$score/100',
            style: TextStyle(
              color: style.fg,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class SuitabilityRing extends StatelessWidget {
  final int score;
  final double size;

  const SuitabilityRing({
    super.key,
    required this.score,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    final style = ScoreStyle.fromScore(score);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: (score / 100).clamp(0.0, 1.0),
          progressColor: style.ring,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  fontSize: size * 0.28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                  height: 1,
                ),
              ),
              Text(
                '/100',
                style: TextStyle(
                  fontSize: size * 0.16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color progressColor;

  const _RingPainter({
    required this.progress,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 5.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppColors.ringTrack
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = strokeWidth,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.progressColor != progressColor;
  }
}
