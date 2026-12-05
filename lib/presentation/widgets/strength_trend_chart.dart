import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/calc/unit_converter.dart';
import '../../domain/models/enums.dart';

class StrengthTrendChart extends StatelessWidget {
  const StrengthTrendChart({
    super.key,
    required this.points,
    required this.unitPreference,
    this.height = 170,
  });

  final List<({DateTime date, double e1RmKg})> points;
  final UnitPreference unitPreference;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text(
            'Log sets for this lift to plot e1RM progression',
            style: TextStyle(color: FitxColors.textMuted, fontSize: 12.5),
          ),
        ),
      );
    }

    final vals = points.map((p) => p.e1RmKg).toList();
    final minVal = vals.reduce(math.min);
    final maxVal = vals.reduce(math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: CustomPaint(
            painter: _StrengthPainter(points, minVal, maxVal),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Start: ${UnitConverter.formatWeight(points.first.e1RmKg, unitPreference)}',
              style: const TextStyle(color: FitxColors.textMuted, fontSize: 11),
            ),
            Text(
              '${FitxFormatters.shortDate(points.first.date)} → ${FitxFormatters.shortDate(points.last.date)}',
              style: const TextStyle(color: FitxColors.textMuted, fontSize: 11),
            ),
            Text(
              'Latest: ${UnitConverter.formatWeight(points.last.e1RmKg, unitPreference)}',
              style: const TextStyle(color: FitxColors.textPrimary, fontSize: 11),
            ),
          ],
        ),
      ],
    );
  }
}

class _StrengthPainter extends CustomPainter {
  _StrengthPainter(this.points, this.minVal, this.maxVal);

  final List<({DateTime date, double e1RmKg})> points;
  final double minVal;
  final double maxVal;

  @override
  void paint(Canvas canvas, Size size) {
    final span = math.max(2.5, maxVal - minVal);
    final padMin = minVal - span * 0.15;
    final padSpan = span * 1.3;

    double yFor(double val) {
      final norm = (val - padMin) / padSpan;
      return size.height - 12 - norm * (size.height - 24);
    }

    final gridPaint = Paint()
      ..color = FitxColors.borderSubtle
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = 12 + (size.height - 24) * (i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (points.length == 1) {
      final pt = Offset(size.width / 2, yFor(points.first.e1RmKg));
      canvas.drawCircle(
        pt,
        8,
        Paint()..color = FitxColors.secondary.withValues(alpha: 0.25),
      );
      canvas.drawCircle(
        pt,
        4.5,
        Paint()..color = FitxColors.secondary,
      );
      return;
    }

    final path = Path();
    final areaPath = Path();
    final dotPaint = Paint()..color = FitxColors.secondary;
    final plotted = <Offset>[];
    for (var i = 0; i < points.length; i++) {
      final x = (i / (points.length - 1)) * size.width;
      final y = yFor(points[i].e1RmKg);
      final pt = Offset(x, y);
      plotted.add(pt);
      if (i == 0) {
        path.moveTo(x, y);
        areaPath.moveTo(x, size.height - 12);
        areaPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        areaPath.lineTo(x, y);
      }
    }
    areaPath.lineTo(plotted.last.dx, size.height - 12);
    areaPath.close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          FitxColors.secondary.withValues(alpha: 0.24),
          FitxColors.secondary.withValues(alpha: 0.0),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(areaPath, areaPaint);

    final linePaint = Paint()
      ..color = FitxColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.3
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, linePaint);

    for (final pt in plotted) {
      canvas.drawCircle(pt, 2.8, dotPaint);
    }
    canvas.drawCircle(
      plotted.last,
      7.5,
      Paint()..color = FitxColors.secondary.withValues(alpha: 0.25),
    );
    canvas.drawCircle(plotted.last, 3.5, Paint()..color = FitxColors.textPrimary);
  }

  @override
  bool shouldRepaint(covariant _StrengthPainter oldDelegate) =>
      oldDelegate.points != points;
}
