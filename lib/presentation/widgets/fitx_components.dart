import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';

class FitxCard extends StatelessWidget {
  const FitxCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    return Material(
      color: FitxColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: borderColor ?? FitxColors.border,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              child: content,
            ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.text, {
    super.key,
    this.trailing,
  });

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          text.toUpperCase(),
          style: const TextStyle(
            color: FitxColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.9,
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class MetricValue extends StatelessWidget {
  const MetricValue({
    super.key,
    required this.label,
    required this.value,
    this.subtitle,
    this.valueColor,
  });

  final String label;
  final String value;
  final String? subtitle;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: FitxColors.textSecondary,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? FitxColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: const TextStyle(
              color: FitxColors.textMuted,
              fontSize: 11.5,
            ),
          ),
        ],
      ],
    );
  }
}

class MinimalTag extends StatelessWidget {
  const MinimalTag(
    this.text, {
    super.key,
    this.color = FitxColors.textSecondary,
    this.borderColor = FitxColors.border,
  });

  final String text;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: FitxColors.surfaceElevated,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Architectural hero card with subtle radial wash and precision 1px rim.
class FitxHeroSurface extends StatelessWidget {
  const FitxHeroSurface({
    super.key,
    required this.child,
    this.accentColor = FitxColors.primary,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 20,
    this.onTap,
  });

  final Widget child;
  final Color accentColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final surface = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.34),
          width: 1,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(FitxColors.surface, accentColor, 0.14)!,
            FitxColors.surface,
            const Color(0xFF101010),
          ],
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius - 1),
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -44,
              child: IgnorePointer(
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        accentColor.withValues(alpha: 0.18),
                        accentColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: Padding(padding: padding, child: child),
            ),
          ],
        ),
      ),
    );

    if (onTap == null) return surface;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: onTap,
        child: surface,
      ),
    );
  }
}

/// Precision editorial header with micro-tracked title, hairline rule, and optional CTA.
class FitxHudHeader extends StatelessWidget {
  const FitxHudHeader(
    this.title, {
    super.key,
    this.actionLabel,
    this.onActionTap,
    this.actionColor = FitxColors.primary,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final Color actionColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: FitxColors.textSecondary,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.35,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Divider(
            color: FitxColors.borderSubtle,
            thickness: 1,
            height: 1,
          ),
        ),
        if (actionLabel != null && onActionTap != null) ...[
          const SizedBox(width: 10),
          InkWell(
            onTap: onActionTap,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text(
                actionLabel!,
                style: TextStyle(
                  color: actionColor,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// 240-degree industrial telemetry ring gauge.
class FitxTelemetryRing extends StatelessWidget {
  const FitxTelemetryRing({
    super.key,
    required this.progress,
    required this.centerValue,
    required this.caption,
    this.accentColor = FitxColors.primary,
    this.size = 86,
    this.strokeWidth = 5.5,
  });

  final double progress;
  final String centerValue;
  final String caption;
  final Color accentColor;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TelemetryRingPainter(
          progress: clamped,
          accentColor: accentColor,
          strokeWidth: strokeWidth,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  centerValue,
                  style: TextStyle(
                    fontSize: size * 0.22,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                    color: FitxColors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(
                  caption.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.7,
                    color: FitxColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TelemetryRingPainter extends CustomPainter {
  const _TelemetryRingPainter({
    required this.progress,
    required this.accentColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color accentColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    const startAngle = 150.0 * math.pi / 180.0;
    const totalSweep = 240.0 * math.pi / 180.0;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = const Color(0xFF212124)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, totalSweep, false, trackPaint);

    if (progress <= 0) return;

    final sweep = totalSweep * progress;
    final activePaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 3.5
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, startAngle, sweep, false, glowPaint);
    canvas.drawArc(rect, startAngle, sweep, false, activePaint);
  }

  @override
  bool shouldRepaint(covariant _TelemetryRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accentColor != accentColor;
}

/// Segmented horizontal macro distribution bar + aligned tabular columns.
class FitxMacroBar extends StatelessWidget {
  const FitxMacroBar({
    super.key,
    required this.proteinGrams,
    required this.carbGrams,
    required this.fatGrams,
  });

  final double proteinGrams;
  final double carbGrams;
  final double fatGrams;

  @override
  Widget build(BuildContext context) {
    final pKcal = math.max(1.0, proteinGrams * 4);
    final cKcal = math.max(1.0, carbGrams * 4);
    final fKcal = math.max(1.0, fatGrams * 9);
    final total = pKcal + cKcal + fKcal;

    final pFlex = math.max(8, (pKcal / total * 100).round());
    final cFlex = math.max(8, (cKcal / total * 100).round());
    final fFlex = math.max(8, (fKcal / total * 100).round());

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 7,
            child: Row(
              children: [
                Expanded(
                  flex: pFlex,
                  child: Container(color: FitxColors.primary),
                ),
                const SizedBox(width: 2),
                Expanded(
                  flex: cFlex,
                  child: Container(color: FitxColors.textSecondary),
                ),
                const SizedBox(width: 2),
                Expanded(
                  flex: fFlex,
                  child: Container(color: FitxColors.secondary),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _MacroColumn(
              label: 'PROTEIN',
              grams: '${proteinGrams.round()}g',
              share: '${(pKcal / total * 100).round()}%',
              dotColor: FitxColors.primary,
            ),
            _MacroColumn(
              label: 'CARBS',
              grams: '${carbGrams.round()}g',
              share: '${(cKcal / total * 100).round()}%',
              dotColor: FitxColors.textSecondary,
            ),
            _MacroColumn(
              label: 'FATS',
              grams: '${fatGrams.round()}g',
              share: '${(fKcal / total * 100).round()}%',
              dotColor: FitxColors.secondary,
            ),
          ],
        ),
      ],
    );
  }
}

/// Precision twin-arc chronograph dial: outer crimson arc shows weekly volume
/// completion; inner arc shows 30-day consistency adherence with watch tick marks.
class FitxChronoDial extends StatelessWidget {
  const FitxChronoDial({
    super.key,
    required this.volumeProgress,
    required this.consistencyProgress,
    required this.setsLabel,
    this.size = 176,
  });

  final double volumeProgress;
  final double consistencyProgress;
  final String setsLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final volPct = (volumeProgress.clamp(0.0, 1.0) * 100).round();
    final consistencyColor = consistencyProgress >= 0.8
        ? FitxColors.success
        : FitxColors.secondary;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ChronoDialPainter(
          volumeProgress: volumeProgress.clamp(0.0, 1.0),
          consistencyProgress: consistencyProgress.clamp(0.0, 1.0),
          consistencyColor: consistencyColor,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'WEEKLY DRIVE',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.35,
                    color: FitxColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$volPct%',
                  style: TextStyle(
                    fontSize: size * 0.215,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.4,
                    height: 1.05,
                    color: FitxColors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    setsLabel,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: FitxColors.textSecondary,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChronoDialPainter extends CustomPainter {
  const _ChronoDialPainter({
    required this.volumeProgress,
    required this.consistencyProgress,
    required this.consistencyColor,
  });

  final double volumeProgress;
  final double consistencyProgress;
  final Color consistencyColor;

  @override
  void paint(Canvas canvas, Size size) {
    const startDeg = 135.0;
    const sweepDeg = 270.0;
    const startRad = startDeg * math.pi / 180.0;
    const sweepRad = sweepDeg * math.pi / 180.0;

    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = (math.min(size.width, size.height) / 2) - 10;
    final outerRect = Rect.fromCircle(center: center, radius: outerRadius);

    // Subtle bezel perimeter ticks
    const tickCount = 30;
    for (var i = 0; i <= tickCount; i++) {
      final frac = i / tickCount;
      final angle = startRad + frac * sweepRad;
      final isMajor = i % 5 == 0;
      final rIn = outerRadius + (isMajor ? 2.5 : 4.0);
      final rOut = outerRadius + 8.5;
      final tickPaint = Paint()
        ..color = isMajor
            ? FitxColors.textMuted.withValues(alpha: 0.75)
            : FitxColors.border
        ..strokeWidth = isMajor ? 1.5 : 1.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(
          center.dx + rIn * math.cos(angle),
          center.dy + rIn * math.sin(angle),
        ),
        Offset(
          center.dx + rOut * math.cos(angle),
          center.dy + rOut * math.sin(angle),
        ),
        tickPaint,
      );
    }

    // Outer track & active crimson sweep
    final outerTrack = Paint()
      ..color = const Color(0xFF1F1F23)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.0
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(outerRect, startRad, sweepRad, false, outerTrack);

    if (volumeProgress > 0) {
      final activeSweep = sweepRad * volumeProgress;
      final outerGlow = Paint()
        ..color = FitxColors.primary.withValues(alpha: 0.20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15.0
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(outerRect, startRad, activeSweep, false, outerGlow);

      final outerActive = Paint()
        ..shader = const SweepGradient(
          startAngle: startRad,
          endAngle: startRad + sweepRad,
          colors: [
            FitxColors.primaryVariant,
            FitxColors.primary,
            Color(0xFFD64545),
          ],
        ).createShader(outerRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9.0
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(outerRect, startRad, activeSweep, false, outerActive);

      final tipAngle = startRad + activeSweep;
      final tip = Offset(
        center.dx + outerRadius * math.cos(tipAngle),
        center.dy + outerRadius * math.sin(tipAngle),
      );
      canvas.drawCircle(tip, 3.2, Paint()..color = FitxColors.textPrimary);
    }

    // Inner track & consistency arc
    final innerRadius = outerRadius - 14.5;
    final innerRect = Rect.fromCircle(center: center, radius: innerRadius);
    final innerTrack = Paint()
      ..color = const Color(0xFF1A1A1E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(innerRect, startRad, sweepRad, false, innerTrack);

    if (consistencyProgress > 0) {
      final innerActive = Paint()
        ..color = consistencyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        innerRect,
        startRad,
        sweepRad * consistencyProgress,
        false,
        innerActive,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChronoDialPainter oldDelegate) =>
      oldDelegate.volumeProgress != volumeProgress ||
      oldDelegate.consistencyProgress != consistencyProgress ||
      oldDelegate.consistencyColor != consistencyColor;
}

/// Segmented P/C/F calorie donut ring with crisp gap separation.
class FitxMacroDonutRing extends StatelessWidget {
  const FitxMacroDonutRing({
    super.key,
    required this.calories,
    required this.proteinGrams,
    required this.carbGrams,
    required this.fatGrams,
    this.size = 114,
  });

  final double calories;
  final double proteinGrams;
  final double carbGrams;
  final double fatGrams;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MacroDonutPainter(
          proteinKcal: math.max(1.0, proteinGrams * 4),
          carbKcal: math.max(1.0, carbGrams * 4),
          fatKcal: math.max(1.0, fatGrams * 9),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${calories.round()}',
                style: TextStyle(
                  fontSize: size * 0.21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.9,
                  color: FitxColors.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const Text(
                'KCAL',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  color: FitxColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MacroDonutPainter extends CustomPainter {
  const _MacroDonutPainter({
    required this.proteinKcal,
    required this.carbKcal,
    required this.fatKcal,
  });

  final double proteinKcal;
  final double carbKcal;
  final double fatKcal;

  @override
  void paint(Canvas canvas, Size size) {
    final total = proteinKcal + carbKcal + fatKcal;
    const stroke = 8.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final track = Paint()
      ..color = const Color(0xFF1E1E22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);

    const gapRad = 0.12; // clean visual gap between rounded caps
    final usable = (math.pi * 2) - (gapRad * 3);
    final segments = [
      (share: proteinKcal / total, color: FitxColors.primary),
      (share: carbKcal / total, color: FitxColors.textSecondary),
      (share: fatKcal / total, color: FitxColors.secondary),
    ];

    double cursor = -math.pi / 2 + (gapRad / 2);
    for (final seg in segments) {
      final sweep = math.max(0.08, usable * seg.share);
      final p = Paint()
        ..color = seg.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, cursor, sweep, false, p);
      cursor += sweep + gapRad;
    }
  }

  @override
  bool shouldRepaint(covariant _MacroDonutPainter oldDelegate) =>
      oldDelegate.proteinKcal != proteinKcal ||
      oldDelegate.carbKcal != carbKcal ||
      oldDelegate.fatKcal != fatKcal;
}

class _MacroColumn extends StatelessWidget {
  const _MacroColumn({
    required this.label,
    required this.grams,
    required this.share,
    required this.dotColor,
  });

  final String label;
  final String grams;
  final String share;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: FitxColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                grams,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: FitxColors.textPrimary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 4),
              Text(
                share,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: FitxColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
