class Medication {
  final int? id;
  final String name;
  final String dosage;
  final String form; // tablet, capsule, syrup, injection, drops
  final List<String> times; // e.g. ["08:00", "20:00"]
  final String mealTiming; // before_meal, after_meal, anytime
  final int stock;
  final String notes;
  final int colorIndex;
  final bool isActive;
  final DateTime createdAt;

  Medication({
    this.id,
    required this.name,
    required this.dosage,
    required this.form,
    required this.times,
    this.mealTiming = 'after_meal',
    this.stock = 30,
    this.notes = '',
    this.colorIndex = 0,
    this.isActive = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Medication copyWith({
    int? id,
    String? name,
    String? dosage,
    String? form,
    List<String>? times,
    String? mealTiming,
    int? stock,
    String? notes,
    int? colorIndex,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Medication(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      form: form ?? this.form,
      times: times ?? this.times,
      mealTiming: mealTiming ?? this.mealTiming,
      stock: stock ?? this.stock,
      notes: notes ?? this.notes,
      colorIndex: colorIndex ?? this.colorIndex,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'dosage': dosage,
      'form': form,
      'times': times.join(','),
      'meal_timing': mealTiming,
      'stock': stock,
      'notes': notes,
      'color_index': colorIndex,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Medication.fromMap(Map<String, dynamic> map) {
    final rawTimes = (map['times'] as String? ?? '').trim();
    final parsedTimes = rawTimes.isEmpty
        ? <String>[]
        : rawTimes.split(',').where((e) => e.trim().isNotEmpty).toList();
    parsedTimes.sort();

    return Medication(
      id: map['id'] as int?,
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      form: map['form'] as String? ?? 'tablet',
      times: parsedTimes,
      mealTiming: map['meal_timing'] as String? ?? 'after_meal',
      stock: map['stock'] as int? ?? 0,
      notes: map['notes'] as String? ?? '',
      colorIndex: map['color_index'] as int? ?? 0,
      isActive: (map['is_active'] as int? ?? 1) == 1,
      createdAt: DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
