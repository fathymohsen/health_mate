import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_theme.dart';
import '../core/app_strings.dart';
import '../cubits/medication_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../models/medication.dart';
import '../widgets/empty_state.dart';
import '../widgets/med_helpers.dart';
import 'add_edit_medication_screen.dart';
import 'medication_details_screen.dart';

class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({super.key});

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  String _query = '';
  String _filter = 'all'; // all, active, paused, low_stock

  List<Medication> _applyFilters(List<Medication> meds) {
    return meds.where((m) {
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!m.name.toLowerCase().contains(q) &&
            !m.dosage.toLowerCase().contains(q)) {
          return false;
        }
      }
      switch (_filter) {
        case 'active':
          return m.isActive;
        case 'paused':
          return !m.isActive;
        case 'low_stock':
          return m.stock <= 5;
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsCubit>().state.languageCode;
    final s = AppStrings(lang);

    return Scaffold(
      appBar: AppBar(title: Text(s.t('my_medications'))),
      body: BlocBuilder<MedicationCubit, MedicationState>(
        builder: (context, state) {
          final filtered = _applyFilters(state.medications);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: s.t('search_meds'),
                    prefixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (val) => setState(() => _query = val.trim()),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: ['all', 'active', 'paused', 'low_stock'].map((key) {
                    final selected = _filter == key;
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(s.t(key)),
                        selected: selected,
                        selectedColor: AppTheme.primary,
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppTheme.textPrimary,
                          fontWeight: FontWeight.w500,
                        ),
                        onSelected: (_) => setState(() => _filter = key),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyState(
                        icon: Icons.medication_outlined,
                        title: s.t('no_meds_found'),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          final med = filtered[index];
                          final accent = AppTheme.medColorAt(med.colorIndex);
                          final isLow = med.stock <= 5;

                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              leading: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  medicationFormIcon(med.form),
                                  color: accent,
                                ),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      med.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  if (!med.isActive)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppTheme.background,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        s.t('paused'),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${med.dosage} • ${med.times.map((t) => formatTime12h(t, s.isAr)).join(', ')}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${s.t('stock_remaining')}: ${med.stock}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isLow
                                            ? AppTheme.warning
                                            : AppTheme.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                if (med.id == null) return;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MedicationDetailsScreen(
                                      medicationId: med.id!,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_meds',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditMedicationScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
