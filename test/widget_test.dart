import 'package:flutter_test/flutter_test.dart';
import 'package:health_mate/core/app_strings.dart';
import 'package:health_mate/models/health_reading.dart';
import 'package:health_mate/models/medication.dart';

void main() {
  test('Medication serializes and deserializes times correctly', () {
    final med = Medication(
      id: 1,
      name: 'Concor 5mg',
      dosage: '1 tablet',
      form: 'tablet',
      times: ['20:00', '08:00'],
      stock: 15,
    );

    final map = med.toMap();
    final restored = Medication.fromMap(map);

    expect(restored.name, 'Concor 5mg');
    expect(restored.times, ['08:00', '20:00']);
    expect(restored.stock, 15);
    expect(restored.isActive, true);
  });

  test('HealthReading flags high and normal blood pressure correctly', () {
    final highBp = HealthReading(
      type: 'bp',
      value1: 145,
      value2: 92,
      context: 'evening',
    );
    final normalBp = HealthReading(
      type: 'bp',
      value1: 120,
      value2: 80,
      context: 'morning',
    );

    expect(highBp.isHigh, true);
    expect(highBp.formattedValue, '145/92');
    expect(normalBp.isHigh, false);
    expect(normalBp.isLow, false);
  });

  test('AppStrings returns Arabic and English translations', () {
    const ar = AppStrings('ar');
    const en = AppStrings('en');

    expect(ar.t('app_name'), 'رفيق الصحة');
    expect(en.t('app_name'), 'Health Mate');
    expect(ar.isAr, true);
    expect(en.isAr, false);
  });
}
