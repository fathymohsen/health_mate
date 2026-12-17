class DoseLog {
  final int? id;
  final int medicationId;
  final String date; // yyyy-MM-dd
  final String scheduledTime; // HH:mm
  final String status; // taken, skipped
  final DateTime loggedAt;

  DoseLog({
    this.id,
    required this.medicationId,
    required this.date,
    required this.scheduledTime,
    required this.status,
    DateTime? loggedAt,
  }) : loggedAt = loggedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'medication_id': medicationId,
      'date': date,
      'scheduled_time': scheduledTime,
      'status': status,
      'logged_at': loggedAt.toIso8601String(),
    };
  }

  factory DoseLog.fromMap(Map<String, dynamic> map) {
    return DoseLog(
      id: map['id'] as int?,
      medicationId: map['medication_id'] as int,
      date: map['date'] as String,
      scheduledTime: map['scheduled_time'] as String,
      status: map['status'] as String,
      loggedAt: DateTime.tryParse(map['logged_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
