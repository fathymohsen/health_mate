import 'package:flutter/material.dart';

IconData medicationFormIcon(String form) {
  switch (form) {
    case 'capsule':
      return Icons.medication_outlined;
    case 'syrup':
      return Icons.local_drink_outlined;
    case 'injection':
      return Icons.vaccines_outlined;
    case 'drops':
      return Icons.water_drop_outlined;
    case 'tablet':
    default:
      return Icons.medication;
  }
}

String formatTime12h(String hhmm, bool isAr) {
  final parts = hhmm.split(':');
  if (parts.length != 2) return hhmm;
  final hour = int.tryParse(parts[0]) ?? 0;
  final minute = int.tryParse(parts[1]) ?? 0;
  final isPm = hour >= 12;
  final h12 = hour % 12 == 0 ? 12 : hour % 12;
  final mm = minute.toString().padLeft(2, '0');
  final suffix = isAr ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM');
  return '$h12:$mm $suffix';
}
