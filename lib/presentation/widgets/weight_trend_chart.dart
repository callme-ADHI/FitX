import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/calc/strength_calc.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/enums.dart';

class WeightSparkline extends StatelessWidget {
  const WeightSparkline({
    super.key,
    required this.points,
    this.height = 56,
  });

  final List<RollingWeightPoint> points;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text(
            'Log weigh-ins to view trend',
            style: TextStyle(color: FitxColors.textMuted, fontSize: 12),
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(points),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter(this.points);

  final List<RollingWeightPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length == 1) {
      final p = Paint()
        ..color = FitxColors.accent
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(size.width / 2, size.height / 2), 3.5, p);
      return;
    }

    final values = points.map((e) => e.rolling7DayAvgKg).toList();
    final minVal = values.reduce(math.min);
    final maxVal = values.reduce(math.max);
    final span = math.max(0.5, maxVal - minVal);

    final path = Path();
    final areaPath = Path();
    for (var i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final normY = (values[i] - minVal) / span;
      final y = size.height - 8 - normY * (size.height - 16);
      if (i == 0) {
        path.moveTo(x, y);
        areaPath.moveTo(x, size.height);
        areaPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        areaPath.lineTo(x, y);
      }
    }
    areaPath.lineTo(size.width, size.height);
    areaPath.close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          FitxColors.accent.withValues(alpha: 0.28),
          FitxColors.accent.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(areaPath, areaPaint);

    final linePaint = Paint()
      ..color = FitxColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    final lastNorm = (values.last - minVal) / span;
    final lastY = size.height - 8 - lastNorm * (size.height - 16);
    final tip = Offset(size.width - 2, lastY);
    canvas.drawCircle(
      tip,
      7,
      Paint()..color = FitxColors.accent.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      tip,
      3.5,
      Paint()..color = FitxColors.textPrimary,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.points != points;
}

class WeightRollingAverageChart extends StatelessWidget {
  const WeightRollingAverageChart({
    super.key,
    required this.points,
    required this.unitPreference,
    this.targetWeightKg,
    this.height = 190,
  });

  final List<RollingWeightPoint> points;
  final UnitPreference unitPreference;
  final double? targetWeightKg;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text(
            'No weight entries logged yet',
            style: TextStyle(color: FitxColors.textMuted, fontSize: 13),
          ),
        ),
      );
    }

    final rawValues = points.map((p) => p.rawWeightKg);
    final avgValues = points.map((p) => p.rolling7DayAvgKg);
    final all = [...rawValues, ...avgValues, if (targetWeightKg != null) targetWeightKg!];
    final minVal = all.reduce(math.min) - 0.5;
    final maxVal = all.reduce(math.max) + 0.5;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: CustomPaint(
            painter: _WeightChartPainter(
              points: points,
              minKg: minVal,
              maxKg: maxVal,
              targetWeightKg: targetWeightKg,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Min: ${UnitConverter.formatWeight(minVal + 0.5, unitPreference)}',
              style: const TextStyle(color: FitxColors.textMuted, fontSize: 11),
            ),
            Text(
              '${FitxFormatters.shortDate(points.first.date)} → ${FitxFormatters.shortDate(points.last.date)}',
              style: const TextStyle(color: FitxColors.textMuted, fontSize: 11),
            ),
            Text(
              'Max: ${UnitConverter.formatWeight(maxVal - 0.5, unitPreference)}',
              style: const TextStyle(color: FitxColors.textMuted, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }
}

class _WeightChartPainter extends CustomPainter {
  _WeightChartPainter({
    required this.points,
    required this.minKg,
    required this.maxKg,
    required this.targetWeightKg,
  });

  final List<RollingWeightPoint> points;
  final double minKg;
  final double maxKg;
  final double? targetWeightKg;

  @override
  void paint(Canvas canvas, Size size) {
    final span = math.max(1.0, maxKg - minKg);
    double yFor(double kg) {
      final norm = (kg - minKg) / span;
      return size.height - 12 - norm * (size.height - 24);
    }

    // Subtle horizontal grid lines
    final gridPaint = Paint()
      ..color = FitxColors.borderSubtle
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = 12 + (size.height - 24) * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Target line if provided
    if (targetWeightKg != null) {
      final ty = yFor(targetWeightKg!);
      final targetPaint = Paint()
        ..color = FitxColors.secondary.withValues(alpha: 0.75)
        ..strokeWidth = 1.25;
      for (double x = 0; x < size.width; x += 8) {
        canvas.drawLine(
          Offset(x, ty),
          Offset(math.min(x + 4, size.width), ty),
          targetPaint,
        );
      }
    }

    if (points.length == 1) {
      final pt = Offset(size.width / 2, yFor(points.first.rolling7DayAvgKg));
      canvas.drawCircle(
        pt,
        8,
        Paint()..color = FitxColors.accent.withValues(alpha: 0.25),
      );
      canvas.drawCircle(pt, 4.5, Paint()..color = FitxColors.accent);
      return;
    }

    final dotPaint = Paint()
      ..color = FitxColors.textMuted.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;

    final avgPath = Path();
    final areaPath = Path();
    Offset lastAvgPt = Offset.zero;
    for (var i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final rawY = yFor(points[i].rawWeightKg);
      final avgY = yFor(points[i].rolling7DayAvgKg);
      lastAvgPt = Offset(x, avgY);

      canvas.drawCircle(Offset(x, rawY), 2.3, dotPaint);
      if (i == 0) {
        avgPath.moveTo(x, avgY);
        areaPath.moveTo(x, size.height - 12);
        areaPath.lineTo(x, avgY);
      } else {
        avgPath.lineTo(x, avgY);
        areaPath.lineTo(x, avgY);
      }
    }
    areaPath.lineTo(lastAvgPt.dx, size.height - 12);
    areaPath.close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          FitxColors.accent.withValues(alpha: 0.24),
          FitxColors.accent.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(areaPath, areaPaint);

    final avgPaint = Paint()
      ..color = FitxColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(avgPath, avgPaint);
    canvas.drawCircle(
      lastAvgPt,
      7.5,
      Paint()..color = FitxColors.accent.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      lastAvgPt,
      3.5,
      Paint()..color = FitxColors.textPrimary,
    );
  }

  @override
  bool shouldRepaint(covariant _WeightChartPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.targetWeightKg != targetWeightKg;
}
