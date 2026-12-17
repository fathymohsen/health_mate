import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/db_helper.dart';
import '../models/health_reading.dart';

class ReadingsState {
  final List<HealthReading> readings;
  final String selectedType; // 'bp' or 'sugar'
  final bool isLoading;

  const ReadingsState({
    this.readings = const [],
    this.selectedType = 'bp',
    this.isLoading = false,
  });

  List<HealthReading> get filteredReadings =>
      readings.where((r) => r.type == selectedType).toList();

  HealthReading? get latest =>
      filteredReadings.isNotEmpty ? filteredReadings.first : null;

  String get averageFormatted {
    final list = filteredReadings;
    if (list.isEmpty) return '--';
    final avg1 = list.map((e) => e.value1).reduce((a, b) => a + b) / list.length;
    if (selectedType == 'bp') {
      final withVal2 = list.where((e) => e.value2 != null).toList();
      if (withVal2.isEmpty) return avg1.round().toString();
      final avg2 =
          withVal2.map((e) => e.value2!).reduce((a, b) => a + b) / withVal2.length;
      return '${avg1.round()}/${avg2.round()}';
    }
    return '${avg1.round()} mg/dL';
  }

  ReadingsState copyWith({
    List<HealthReading>? readings,
    String? selectedType,
    bool? isLoading,
  }) {
    return ReadingsState(
      readings: readings ?? this.readings,
      selectedType: selectedType ?? this.selectedType,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class ReadingsCubit extends Cubit<ReadingsState> {
  final DbHelper _db;

  ReadingsCubit({DbHelper? db})
      : _db = db ?? DbHelper.instance,
        super(const ReadingsState(isLoading: true));

  Future<void> loadReadings() async {
    emit(state.copyWith(isLoading: true));
    final list = await _db.getReadings();
    emit(state.copyWith(readings: list, isLoading: false));
  }

  void selectType(String type) {
    emit(state.copyWith(selectedType: type));
  }

  Future<void> addReading(HealthReading reading) async {
    await _db.insertReading(reading);
    await loadReadings();
  }

  Future<void> deleteReading(int id) async {
    await _db.deleteReading(id);
    await loadReadings();
  }
}
