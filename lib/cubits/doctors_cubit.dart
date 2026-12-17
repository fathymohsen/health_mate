import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/db_helper.dart';
import '../models/doctor.dart';

class DoctorsState {
  final List<Doctor> doctors;
  final bool isLoading;

  const DoctorsState({
    this.doctors = const [],
    this.isLoading = false,
  });

  List<Doctor> get emergencyContacts =>
      doctors.where((d) => d.isEmergency).toList();

  List<Doctor> get regularDoctors =>
      doctors.where((d) => !d.isEmergency).toList();

  DoctorsState copyWith({
    List<Doctor>? doctors,
    bool? isLoading,
  }) {
    return DoctorsState(
      doctors: doctors ?? this.doctors,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class DoctorsCubit extends Cubit<DoctorsState> {
  final DbHelper _db;

  DoctorsCubit({DbHelper? db})
      : _db = db ?? DbHelper.instance,
        super(const DoctorsState(isLoading: true));

  Future<void> loadDoctors() async {
    emit(state.copyWith(isLoading: true));
    final list = await _db.getDoctors();
    emit(state.copyWith(doctors: list, isLoading: false));
  }

  Future<void> addDoctor(Doctor doctor) async {
    await _db.insertDoctor(doctor);
    await loadDoctors();
  }

  Future<void> updateDoctor(Doctor doctor) async {
    await _db.updateDoctor(doctor);
    await loadDoctors();
  }

  Future<void> deleteDoctor(int id) async {
    await _db.deleteDoctor(id);
    await loadDoctors();
  }
}
