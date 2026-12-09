// ignore_for_file: avoid_relative_lib_imports

import 'package:flutter_test/flutter_test.dart';

import 'package:auto_sos/services/crash_math.dart';

void main() {
  group('accelerationG', () {
    test('телефон в покое даёт примерно 1 g', () {
      expect(accelerationG(0, 0, 9.80665), closeTo(1.0, 0.001));
    });

    test('удар 25 м/с² по оси Z даёт примерно 2,55 g', () {
      expect(accelerationG(0, 0, 25), closeTo(2.55, 0.01));
    });
  });

  group('isImpact', () {
    test('покой не считается ударом', () {
      expect(isImpact(g: 1.0, speedKmh: 60), isFalse);
    });

    test('ускорение выше порога считается ударом', () {
      expect(isImpact(g: 2.55, speedKmh: 60), isTrue);
    });

    test('граничное значение 2,0 g считается ударом', () {
      expect(isImpact(g: 2.0, speedKmh: 60), isTrue);
    });

    test('скорость ниже минимальной не вызывает тревогу', () {
      expect(isImpact(g: 3.0, speedKmh: 5, minSpeedKmh: 20), isFalse);
    });
  });
}
