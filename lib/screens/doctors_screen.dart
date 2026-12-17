import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_theme.dart';
import '../core/app_strings.dart';
import '../cubits/doctors_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../models/doctor.dart';
import '../widgets/empty_state.dart';

class DoctorsScreen extends StatelessWidget {
  const DoctorsScreen({super.key});

  Future<void> _openFormSheet(
    BuildContext context,
    AppStrings s, {
    Doctor? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final specCtrl = TextEditingController(text: existing?.specialty ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final addressCtrl =
        TextEditingController(text: existing?.clinicAddress ?? '');
    final visitCtrl = TextEditingController(text: existing?.nextVisit ?? '');
    bool isEmergency = existing?.isEmergency ?? false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                20,
                16,
                MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.t('add_doctor'),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: nameCtrl,
                        decoration: InputDecoration(labelText: s.t('doctor_name')),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? s.t('required_field')
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: specCtrl,
                        decoration: InputDecoration(labelText: s.t('specialty')),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? s.t('required_field')
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(labelText: s.t('phone')),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? s.t('required_field')
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: addressCtrl,
                        decoration:
                            InputDecoration(labelText: s.t('clinic_address')),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: visitCtrl,
                        decoration: InputDecoration(labelText: s.t('next_visit')),
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(s.t('mark_emergency')),
                        value: isEmergency,
                        activeThumbColor: AppTheme.danger,
                        onChanged: (v) => setModalState(() => isEmergency = v),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!formKey.currentState!.validate()) return;
                            final doc = Doctor(
                              id: existing?.id,
                              name: nameCtrl.text.trim(),
                              specialty: specCtrl.text.trim(),
                              phone: phoneCtrl.text.trim(),
                              clinicAddress: addressCtrl.text.trim(),
                              nextVisit: visitCtrl.text.trim(),
                              isEmergency: isEmergency,
                            );
                            final cubit = context.read<DoctorsCubit>();
                            if (existing != null) {
                              await cubit.updateDoctor(doc);
                            } else {
                              await cubit.addDoctor(doc);
                            }
                            if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                          },
                          child: Text(s.t('save')),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    specCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();
    visitCtrl.dispose();
  }

  void _copyPhone(BuildContext context, String phone, AppStrings s) {
    Clipboard.setData(ClipboardData(text: phone));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${s.t('number_copied')}: $phone')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsCubit>().state.languageCode;
    final s = AppStrings(lang);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('doctors_emergency'))),
      body: BlocBuilder<DoctorsCubit, DoctorsState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.doctors.isEmpty) {
            return EmptyState(
              icon: Icons.local_hospital_outlined,
              title: s.t('no_doctors'),
            );
          }

          final emergency = state.emergencyContacts;
          final regular = state.regularDoctors;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
            children: [
              if (emergency.isNotEmpty) ...[
                Text(
                  s.t('emergency_contacts'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.danger,
                  ),
                ),
                const SizedBox(height: 8),
                ...emergency.map((doc) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _DoctorCard(
                        doctor: doc,
                        strings: s,
                        onCopy: () => _copyPhone(context, doc.phone, s),
                        onEdit: () => _openFormSheet(context, s, existing: doc),
                        onDelete: () {
                          if (doc.id != null) {
                            context.read<DoctorsCubit>().deleteDoctor(doc.id!);
                          }
                        },
                      ),
                    )),
                const SizedBox(height: 12),
              ],
              if (regular.isNotEmpty) ...[
                Text(
                  s.t('my_doctors'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                ...regular.map((doc) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _DoctorCard(
                        doctor: doc,
                        strings: s,
                        onCopy: () => _copyPhone(context, doc.phone, s),
                        onEdit: () => _openFormSheet(context, s, existing: doc),
                        onDelete: () {
                          if (doc.id != null) {
                            context.read<DoctorsCubit>().deleteDoctor(doc.id!);
                          }
                        },
                      ),
                    )),
              ],
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_doctors',
        onPressed: () => _openFormSheet(context, s),
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(s.t('add_doctor')),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  final Doctor doctor;
  final AppStrings strings;
  final VoidCallback onCopy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DoctorCard({
    required this.doctor,
    required this.strings,
    required this.onCopy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final accent = doctor.isEmergency ? AppTheme.danger : AppTheme.primary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    doctor.isEmergency
                        ? Icons.emergency_outlined
                        : Icons.medical_services_outlined,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        doctor.specialty,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (val) {
                    if (val == 'edit') onEdit();
                    if (val == 'delete') onDelete();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(value: 'edit', child: Text(strings.t('edit'))),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        strings.t('delete'),
                        style: const TextStyle(color: AppTheme.danger),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (doctor.clinicAddress.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      doctor.clinicAddress,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (doctor.nextVisit.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.event_outlined,
                      size: 16, color: AppTheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    doctor.nextVisit,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCopy,
                    icon: Icon(Icons.phone_outlined, size: 18, color: accent),
                    label: Text(
                      '${doctor.phone}  •  ${strings.t('copy_number')}',
                      style: TextStyle(color: accent, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: accent.withValues(alpha: 0.4)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
