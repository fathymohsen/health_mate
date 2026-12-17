import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../core/db_helper.dart';
import '../models/dose_log.dart';
import '../models/medication.dart';

class ScheduledDose {
  final Medication medication;
  final String time; // HH:mm
  final String status; // pending, taken, skipped

  const ScheduledDose({
    required this.medication,
    required this.time,
    required this.status,
  });
}

class MedicationState {
  final List<Medication> medications;
  final List<DoseLog> dayLogs;
  final DateTime selectedDate;
  final bool isLoading;
  final String? error;

  MedicationState({
    this.medications = const [],
    this.dayLogs = const [],
    DateTime? selectedDate,
    this.isLoading = false,
    this.error,
  }) : selectedDate = selectedDate ?? DateTime.now();

  String get formattedDate => DateFormat('yyyy-MM-dd').format(selectedDate);

  List<ScheduledDose> get scheduledDoses {
    final items = <ScheduledDose>[];
    for (final med in medications) {
      if (!med.isActive || med.id == null) continue;
      for (final time in med.times) {
        final match = dayLogs.where(
          (log) => log.medicationId == med.id && log.scheduledTime == time,
        );
        final status = match.isNotEmpty ? match.first.status : 'pending';
        items.add(ScheduledDose(
          medication: med,
          time: time,
          status: status,
        ));
      }
    }
    items.sort((a, b) => a.time.compareTo(b.time));
    return items;
  }

  int get takenCount =>
      scheduledDoses.where((d) => d.status == 'taken').length;

  int get totalCount => scheduledDoses.length;

  double get adherenceRatio =>
      totalCount == 0 ? 0 : takenCount / totalCount;

  List<Medication> get lowStockMedications =>
      medications.where((m) => m.isActive && m.stock <= 5).toList();

  MedicationState copyWith({
    List<Medication>? medications,
    List<DoseLog>? dayLogs,
    DateTime? selectedDate,
    bool? isLoading,
    String? error,
  }) {
    return MedicationState(
      medications: medications ?? this.medications,
      dayLogs: dayLogs ?? this.dayLogs,
      selectedDate: selectedDate ?? this.selectedDate,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class MedicationCubit extends Cubit<MedicationState> {
  final DbHelper _db;

  MedicationCubit({DbHelper? db})
      : _db = db ?? DbHelper.instance,
        super(MedicationState(isLoading: true));

  Future<void> loadData({DateTime? date}) async {
    final targetDate = date ?? state.selectedDate;
    emit(state.copyWith(isLoading: true, selectedDate: targetDate));
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(targetDate);
      final meds = await _db.getMedications();
      final logs = await _db.getLogsForDate(dateStr);
      emit(state.copyWith(
        medications: meds,
        dayLogs: logs,
        selectedDate: targetDate,
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  Future<void> changeDate(DateTime date) async {
    await loadData(date: date);
  }

  Future<void> addMedication(Medication med) async {
    await _db.insertMedication(med);
    await loadData();
  }

  Future<void> updateMedication(Medication med) async {
    await _db.updateMedication(med);
    await loadData();
  }

  Future<void> deleteMedication(int id) async {
    await _db.deleteMedication(id);
    await loadData();
  }

  Future<void> refillStock(Medication med, {int amount = 10}) async {
    await _db.updateMedication(med.copyWith(stock: med.stock + amount));
    await loadData();
  }

  Future<void> setDoseStatus(ScheduledDose dose, String newStatus) async {
    final medId = dose.medication.id;
    if (medId == null) return;

    final prevStatus = dose.status;
    final dateStr = state.formattedDate;

    if (newStatus == 'pending') {
      await _db.deleteDoseLog(
        medicationId: medId,
        date: dateStr,
        scheduledTime: dose.time,
      );
      if (prevStatus == 'taken') {
        await _db.updateMedication(
          dose.medication.copyWith(stock: dose.medication.stock + 1),
        );
      }
    } else {
      await _db.upsertDoseLog(DoseLog(
        medicationId: medId,
        date: dateStr,
        scheduledTime: dose.time,
        status: newStatus,
      ));

      if (newStatus == 'taken' && prevStatus != 'taken') {
        final nextStock = dose.medication.stock > 0 ? dose.medication.stock - 1 : 0;
        await _db.updateMedication(dose.medication.copyWith(stock: nextStock));
      } else if (prevStatus == 'taken' && newStatus != 'taken') {
        await _db.updateMedication(
          dose.medication.copyWith(stock: dose.medication.stock + 1),
        );
      }
    }

    await loadData();
  }
}
