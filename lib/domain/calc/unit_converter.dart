import '../models/enums.dart';
import 'calc_constants.dart';

/// Deterministic unit conversions between internal SI storage (kg, cm)
/// and user-selected display/input units.
class UnitConverter {
  UnitConverter._();

  static const double kmToMilesFactor = 0.6213711922;

  static double kgToLb(double kg) => kg * CalcConstants.kgToLb;
  static double lbToKg(double lb) => lb / CalcConstants.kgToLb;

  static double cmToInches(double cm) => cm * CalcConstants.cmToInches;
  static double inchesToCm(double inches) => inches / CalcConstants.cmToInches;

  static double toDisplayDistance(double km, UnitPreference unit) {
    return unit == UnitPreference.metric ? km : km * kmToMilesFactor;
  }

  static double fromInputDistance(double inputDist, UnitPreference unit) {
    return unit == UnitPreference.metric
        ? inputDist
        : inputDist / kmToMilesFactor;
  }

  static String distanceUnitLabel(UnitPreference unit) =>
      unit == UnitPreference.metric ? 'km' : 'mi';

  static String formatDistance(
    double km,
    UnitPreference unit, {
    int decimals = 1,
  }) {
    final val = toDisplayDistance(km, unit);
    return '${val.toStringAsFixed(decimals)} ${distanceUnitLabel(unit)}';
  }

  static double toDisplayWeight(double weightKg, UnitPreference unit) {
    return unit == UnitPreference.metric ? weightKg : kgToLb(weightKg);
  }

  static double fromInputWeight(double inputWeight, UnitPreference unit) {
    return unit == UnitPreference.metric ? inputWeight : lbToKg(inputWeight);
  }

  static double toDisplayLength(double lengthCm, UnitPreference unit) {
    return unit == UnitPreference.metric ? lengthCm : cmToInches(lengthCm);
  }

  static double fromInputLength(double inputLength, UnitPreference unit) {
    return unit == UnitPreference.metric ? inputLength : inchesToCm(inputLength);
  }

  static String weightUnitLabel(UnitPreference unit) =>
      unit == UnitPreference.metric ? 'kg' : 'lb';

  static String lengthUnitLabel(UnitPreference unit) =>
      unit == UnitPreference.metric ? 'cm' : 'in';

  static String formatWeight(
    double weightKg,
    UnitPreference unit, {
    int decimals = 1,
  }) {
    final val = toDisplayWeight(weightKg, unit);
    return '${val.toStringAsFixed(decimals)} ${weightUnitLabel(unit)}';
  }

  static String formatWeightDelta(
    double deltaKg,
    UnitPreference unit, {
    int decimals = 2,
  }) {
    final val = toDisplayWeight(deltaKg, unit);
    final prefix = val > 0 ? '+' : '';
    return '$prefix${val.toStringAsFixed(decimals)} ${weightUnitLabel(unit)}';
  }

  static String formatLength(
    double lengthCm,
    UnitPreference unit, {
    int decimals = 1,
  }) {
    final val = toDisplayLength(lengthCm, unit);
    return '${val.toStringAsFixed(decimals)} ${lengthUnitLabel(unit)}';
  }
}
