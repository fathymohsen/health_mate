class HealthReading {
  final int? id;
  final String type; // bp, sugar
  final double value1; // systolic (bp) or mg/dL (sugar)
  final double? value2; // diastolic (bp) or null (sugar)
  final String context; // fasting, after_meal, random, morning, evening, resting
  final String note;
  final DateTime recordedAt;

  HealthReading({
    this.id,
    required this.type,
    required this.value1,
    this.value2,
    required this.context,
    this.note = '',
    DateTime? recordedAt,
  }) : recordedAt = recordedAt ?? DateTime.now();

  String get formattedValue {
    if (type == 'bp' && value2 != null) {
      return '${value1.round()}/${value2!.round()}';
    }
    return value1.round().toString();
  }

  bool get isHigh {
    if (type == 'bp') {
      return value1 >= 140 || (value2 ?? 0) >= 90;
    }
    if (context == 'fasting') {
      return value1 >= 126;
    }
    return value1 >= 180;
  }

  bool get isLow {
    if (type == 'bp') {
      return value1 < 90 || (value2 ?? 60) < 60;
    }
    return value1 < 70;
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'type': type,
      'value1': value1,
      'value2': value2,
      'context': context,
      'note': note,
      'recorded_at': recordedAt.toIso8601String(),
    };
  }

  factory HealthReading.fromMap(Map<String, dynamic> map) {
    return HealthReading(
      id: map['id'] as int?,
      type: map['type'] as String,
      value1: (map['value1'] as num).toDouble(),
      value2: map['value2'] == null ? null : (map['value2'] as num).toDouble(),
      context: map['context'] as String? ?? 'resting',
      note: map['note'] as String? ?? '',
      recordedAt: DateTime.tryParse(map['recorded_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
