import 'dart:math' as math;

import '../models/entities.dart';
import '../models/enums.dart';

enum BmrMethod {
  mifflinStJeor('Mifflin-St Jeor'),
  katchMcArdle('Katch-McArdle');

  const BmrMethod(this.label);
  final String label;
}

enum BodyFatMethod {
  usNavy('US Navy Tape Method'),
  relativeFatMass('Relative Fat Mass (RFM Fallback)');

  const BodyFatMethod(this.label);
  final String label;
}

class BmrResult {
  const BmrResult({
    required this.bmr,
    required this.method,
    required this.reason,
  });

  final double bmr;
  final BmrMethod method;
  final String reason;
}

class BodyFatResult {
  const BodyFatResult({
    required this.bodyFatPercent,
    required this.method,
    required this.isApproximateExtreme,
  });

  final double bodyFatPercent;
  final BodyFatMethod method;
  final bool isApproximateExtreme;
}

/// Pure, deterministic anthropometric, BMR, TDEE, BF%, and FFMI calculations.
class BodyMetricsCalc {
  BodyMetricsCalc._();

  static double _log10(double x) => math.log(x) / math.ln10;

  /// Mifflin-St Jeor BMR equation (Section 7).
  static double calculateMifflinStJeorBmr({
    required double weightKg,
    required double heightCm,
    required int age,
    required Sex sex,
  }) {
    final base = 10.0 * weightKg + 6.25 * heightCm - 5.0 * age;
    return sex == Sex.male ? base + 5.0 : base - 161.0;
  }

  /// Katch-McArdle BMR equation (Section 7).
  static double calculateKatchMcArdleBmr({
    required double weightKg,
    required double bodyFatPercent,
  }) {
    final lbmKg = calculateLeanBodyMassKg(
      weightKg: weightKg,
      bodyFatPercent: bodyFatPercent,
    );
    return 370.0 + 21.6 * lbmKg;
  }

  /// Defaults to Mifflin-St Jeor; switches to Katch-McArdle ONLY when
  /// [measuredBodyFatPercent] is derived from actual tape measurements.
  static BmrResult calculateBmr({
    required double weightKg,
    required double heightCm,
    required int age,
    required Sex sex,
    double? measuredBodyFatPercent,
  }) {
    if (measuredBodyFatPercent != null &&
        measuredBodyFatPercent > 2.0 &&
        measuredBodyFatPercent < 70.0) {
      final bmr = calculateKatchMcArdleBmr(
        weightKg: weightKg,
        bodyFatPercent: measuredBodyFatPercent,
      );
      return BmrResult(
        bmr: bmr,
        method: BmrMethod.katchMcArdle,
        reason:
            'Using Katch-McArdle (370 + 21.6 × LBM) because tape-derived BF% (${measuredBodyFatPercent.toStringAsFixed(1)}%) is available.',
      );
    }

    final bmr = calculateMifflinStJeorBmr(
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      sex: sex,
    );
    return BmrResult(
      bmr: bmr,
      method: BmrMethod.mifflinStJeor,
      reason:
          'Using Mifflin-St Jeor (no tape measurements logged yet; avoids guessing BF%).',
    );
  }

  static double calculateTdee({
    required double bmr,
    required ActivityLevel activityLevel,
  }) {
    return bmr * activityLevel.tdeeMultiplier;
  }

  static double calculateLeanBodyMassKg({
    required double weightKg,
    required double bodyFatPercent,
  }) {
    return weightKg * (1.0 - bodyFatPercent / 100.0);
  }

  /// US Navy body fat % formula (Section 7). Returns null if inputs are invalid.
  static double? estimateBodyFatUsNavy({
    required Sex sex,
    required double heightCm,
    required double waistCm,
    required double neckCm,
    double? hipCm,
  }) {
    if (heightCm <= 0 || waistCm <= 0 || neckCm <= 0) return null;

    if (sex == Sex.male) {
      final diff = waistCm - neckCm;
      if (diff <= 0) return null;
      final denom = 1.0324 - 0.19077 * _log10(diff) + 0.15456 * _log10(heightCm);
      if (denom <= 0) return null;
      final bf = 495.0 / denom - 450.0;
      return bf.clamp(2.0, 70.0);
    } else {
      if (hipCm == null || hipCm <= 0) return null;
      final sum = waistCm + hipCm - neckCm;
      if (sum <= 0) return null;
      final denom = 1.29579 - 0.35004 * _log10(sum) + 0.22100 * _log10(heightCm);
      if (denom <= 0) return null;
      final bf = 495.0 / denom - 450.0;
      return bf.clamp(5.0, 75.0);
    }
  }

  /// Relative Fat Mass (RFM) fallback when neck (or female hip) tape is absent.
  static double? estimateBodyFatRfm({
    required Sex sex,
    required double heightCm,
    required double waistCm,
  }) {
    if (heightCm <= 0 || waistCm <= 0) return null;
    final constant = sex == Sex.male ? 64.0 : 76.0;
    final rfm = constant - 20.0 * (heightCm / waistCm);
    return rfm.clamp(2.0, 75.0);
  }

  /// Primary estimator: US Navy when required measurements exist, else RFM fallback.
  static BodyFatResult? estimateBodyFatFromMeasurement({
    required Sex sex,
    required double heightCm,
    required MeasurementEntry measurement,
  }) {
    if (measurement.neckCm != null &&
        (sex == Sex.male || measurement.hipCm != null)) {
      final navy = estimateBodyFatUsNavy(
        sex: sex,
        heightCm: heightCm,
        waistCm: measurement.waistCm,
        neckCm: measurement.neckCm!,
        hipCm: measurement.hipCm,
      );
      if (navy != null) {
        final extreme = (sex == Sex.male && (navy < 8 || navy > 35)) ||
            (sex == Sex.female && (navy < 15 || navy > 45));
        return BodyFatResult(
          bodyFatPercent: navy,
          method: BodyFatMethod.usNavy,
          isApproximateExtreme: extreme,
        );
      }
    }

    final rfm = estimateBodyFatRfm(
      sex: sex,
      heightCm: heightCm,
      waistCm: measurement.waistCm,
    );
    if (rfm == null) return null;

    final extreme = (sex == Sex.male && (rfm < 8 || rfm > 35)) ||
        (sex == Sex.female && (rfm < 15 || rfm > 45));
    return BodyFatResult(
      bodyFatPercent: rfm,
      method: BodyFatMethod.relativeFatMass,
      isApproximateExtreme: extreme,
    );
  }

  static double calculateBmi({
    required double weightKg,
    required double heightCm,
  }) {
    final hMeters = heightCm / 100.0;
    if (hMeters <= 0) return 0;
    return weightKg / (hMeters * hMeters);
  }

  static double calculateFfmi({
    required double weightKg,
    required double heightCm,
    required double bodyFatPercent,
  }) {
    final hMeters = heightCm / 100.0;
    if (hMeters <= 0) return 0;
    final lbmKg = calculateLeanBodyMassKg(
      weightKg: weightKg,
      bodyFatPercent: bodyFatPercent,
    );
    return lbmKg / (hMeters * hMeters);
  }

  static String classifyFfmi(double ffmi, Sex sex) {
    if (sex == Sex.male) {
      if (ffmi < 17.0) return 'Low';
      if (ffmi < 18.9) return 'Below Average';
      if (ffmi < 21.5) return 'Above Average';
      if (ffmi < 23.7) return 'Athletic';
      if (ffmi < 25.0) return 'Very Muscular';
      if (ffmi <= 28.0) return 'Rare';
      return 'Exceptional (verify BF% input)';
    } else {
      if (ffmi < 15.0) return 'Low';
      if (ffmi < 15.4) return 'Below Average';
      if (ffmi < 17.9) return 'Above Average';
      if (ffmi < 20.9) return 'Athletic';
      if (ffmi < 23.9) return 'Very Muscular';
      return 'Rare';
    }
  }

  static String classifyBodyFatAce(double bfPercent, Sex sex) {
    if (sex == Sex.male) {
      if (bfPercent < 6.0) return 'Essential Fat';
      if (bfPercent < 14.0) return 'Athletes';
      if (bfPercent < 18.0) return 'Fitness';
      if (bfPercent < 25.0) return 'Average';
      return 'Obese';
    } else {
      if (bfPercent < 14.0) return 'Essential Fat';
      if (bfPercent < 21.0) return 'Athletes';
      if (bfPercent < 25.0) return 'Fitness';
      if (bfPercent < 32.0) return 'Average';
      return 'Obese';
    }
  }

  /// Potter et al. 2025 clinical metabolic-risk thresholds.
  static String classifyBodyFatClinical(double bfPercent, Sex sex) {
    if (sex == Sex.male) {
      if (bfPercent >= 30.0) return 'Obesity-equivalent (≥30%)';
      if (bfPercent >= 25.0) return 'Overweight-equivalent (≥25%)';
      return 'Within healthy metabolic range';
    } else {
      if (bfPercent >= 42.0) return 'Obesity-equivalent (≥42%)';
      if (bfPercent >= 36.0) return 'Overweight-equivalent (≥36%)';
      return 'Within healthy metabolic range';
    }
  }

  static double calculateWhtr({
    required double waistCm,
    required double heightCm,
  }) {
    if (heightCm <= 0) return 0;
    return waistCm / heightCm;
  }

  static String classifyWhtr(double whtr) {
    if (whtr < 0.40) return 'Low';
    if (whtr < 0.50) return 'Healthy (0.40–0.49)';
    if (whtr < 0.60) return 'Increased Risk (0.50–0.59)';
    return 'High Risk (≥0.60)';
  }

  static double? calculateWhr({
    required double waistCm,
    double? hipCm,
  }) {
    if (hipCm == null || hipCm <= 0) return null;
    return waistCm / hipCm;
  }
}
