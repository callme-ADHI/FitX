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
    for (var i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final normY = (values[i] - minVal) / span;
      final y = size.height - 8 - normY * (size.height - 16);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = FitxColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    final lastNorm = (values.last - minVal) / span;
    final lastY = size.height - 8 - lastNorm * (size.height - 16);
    canvas.drawCircle(
      Offset(size.width, lastY),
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
        ..color = FitxColors.positive.withValues(alpha: 0.7)
        ..strokeWidth = 1.2;
      for (double x = 0; x < size.width; x += 8) {
        canvas.drawLine(Offset(x, ty), Offset(math.min(x + 4, size.width), ty), targetPaint);
      }
    }

    if (points.length == 1) {
      final pt = Offset(size.width / 2, yFor(points.first.rolling7DayAvgKg));
      canvas.drawCircle(pt, 4, Paint()..color = FitxColors.accent);
      return;
    }

    final dotPaint = Paint()
      ..color = FitxColors.textMuted.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    final avgPath = Path();
    for (var i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final rawY = yFor(points[i].rawWeightKg);
      final avgY = yFor(points[i].rolling7DayAvgKg);

      canvas.drawCircle(Offset(x, rawY), 2.5, dotPaint);
      if (i == 0) {
        avgPath.moveTo(x, avgY);
      } else {
        avgPath.lineTo(x, avgY);
      }
    }

    final avgPaint = Paint()
      ..color = FitxColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(avgPath, avgPaint);
  }

  @override
  bool shouldRepaint(covariant _WeightChartPainter oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.targetWeightKg != targetWeightKg;
}
