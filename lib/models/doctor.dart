class Doctor {
  final int? id;
  final String name;
  final String specialty;
  final String phone;
  final String clinicAddress;
  final String nextVisit;
  final bool isEmergency;

  Doctor({
    this.id,
    required this.name,
    required this.specialty,
    required this.phone,
    this.clinicAddress = '',
    this.nextVisit = '',
    this.isEmergency = false,
  });

  Doctor copyWith({
    int? id,
    String? name,
    String? specialty,
    String? phone,
    String? clinicAddress,
    String? nextVisit,
    bool? isEmergency,
  }) {
    return Doctor(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      phone: phone ?? this.phone,
      clinicAddress: clinicAddress ?? this.clinicAddress,
      nextVisit: nextVisit ?? this.nextVisit,
      isEmergency: isEmergency ?? this.isEmergency,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'specialty': specialty,
      'phone': phone,
      'clinic_address': clinicAddress,
      'next_visit': nextVisit,
      'is_emergency': isEmergency ? 1 : 0,
    };
  }

  factory Doctor.fromMap(Map<String, dynamic> map) {
    return Doctor(
      id: map['id'] as int?,
      name: map['name'] as String,
      specialty: map['specialty'] as String,
      phone: map['phone'] as String,
      clinicAddress: map['clinic_address'] as String? ?? '',
      nextVisit: map['next_visit'] as String? ?? '',
      isEmergency: (map['is_emergency'] as int? ?? 0) == 1,
    );
  }
}
