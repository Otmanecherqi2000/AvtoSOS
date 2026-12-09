import 'dart:math';

/// Стандартное ускорение свободного падения, м/с².
const double gravity = 9.80665;

/// Суммарное ускорение по трём осям акселерометра, в единицах g.
double accelerationG(double x, double y, double z) =>
    sqrt(x * x + y * y + z * z) / gravity;

/// Признак удара: ускорение не ниже порога и скорость не ниже минимальной.
bool isImpact({
  required double g,
  required double speedKmh,
  double thresholdG = 2.0,
  double minSpeedKmh = 0,
}) =>
    g >= thresholdG && speedKmh >= minSpeedKmh;
