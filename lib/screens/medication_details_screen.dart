import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_theme.dart';
import '../core/app_strings.dart';
import '../core/db_helper.dart';
import '../cubits/medication_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../models/dose_log.dart';
import '../models/medication.dart';
import '../widgets/med_helpers.dart';
import 'add_edit_medication_screen.dart';

class MedicationDetailsScreen extends StatefulWidget {
  final int medicationId;

  const MedicationDetailsScreen({super.key, required this.medicationId});

  @override
  State<MedicationDetailsScreen> createState() =>
      _MedicationDetailsScreenState();
}

class _MedicationDetailsScreenState extends State<MedicationDetailsScreen> {
  List<DoseLog> _history = [];
  bool _loadingHistory = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final logs = await DbHelper.instance.getLogsForMedication(widget.medicationId);
    if (!mounted) return;
    setState(() {
      _history = logs;
      _loadingHistory = false;
    });
  }

  Future<void> _confirmDelete(AppStrings s, Medication med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('confirm_delete')),
        content: Text(s.t('delete_med_msg')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.t('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
            child: Text(s.t('delete')),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted && med.id != null) {
      await context.read<MedicationCubit>().deleteMedication(med.id!);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsCubit>().state.languageCode;
    final s = AppStrings(lang);

    return BlocBuilder<MedicationCubit, MedicationState>(
      builder: (context, state) {
        final match =
            state.medications.where((m) => m.id == widget.medicationId);
        if (match.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(s.t('med_details'))),
            body: Center(child: Text(s.t('no_meds_found'))),
          );
        }

        final med = match.first;
        final accent = AppTheme.medColorAt(med.colorIndex);
        final isLowStock = med.stock <= 5;

        return Scaffold(
          appBar: AppBar(
            title: Text(s.t('med_details')),
            actions: [
              IconButton(
                tooltip: s.t('edit'),
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditMedicationScreen(medication: med),
                    ),
                  );
                  _loadHistory();
                },
              ),
              IconButton(
                tooltip: s.t('delete'),
                icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                onPressed: () => _confirmDelete(s, med),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              medicationFormIcon(med.form),
                              color: accent,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  med.name,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${med.dosage} • ${s.formLabel(med.form)}',
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: med.isActive
                                  ? AppTheme.primaryLight
                                  : AppTheme.background,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              s.t(med.isActive ? 'active' : 'paused'),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: med.isActive
                                    ? AppTheme.primary
                                    : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      _infoRow(
                        Icons.restaurant_outlined,
                        s.t('meal_timing'),
                        s.mealLabel(med.mealTiming),
                      ),
                      const SizedBox(height: 12),
                      _infoRow(
                        Icons.schedule,
                        s.t('dose_times'),
                        med.times
                            .map((t) => formatTime12h(t, s.isAr))
                            .join('  •  '),
                      ),
                      if (med.notes.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _infoRow(
                          Icons.notes_outlined,
                          s.t('notes'),
                          med.notes,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        isLowStock
                            ? Icons.warning_amber_rounded
                            : Icons.inventory_2_outlined,
                        color: isLowStock ? AppTheme.warning : AppTheme.primary,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.t('stock_remaining'),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            Text(
                              '${med.stock} ${s.t('left')}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: isLowStock
                                    ? AppTheme.warning
                                    : AppTheme.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          context.read<MedicationCubit>().refillStock(med);
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(s.t('refill_stock')),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                s.t('recent_history'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              if (_loadingHistory)
                const Center(child: CircularProgressIndicator())
              else if (_history.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        s.t('no_history'),
                        style: const TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  ),
                )
              else
                Card(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _history.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final log = _history[index];
                      final isTaken = log.status == 'taken';
                      return ListTile(
                        leading: Icon(
                          isTaken
                              ? Icons.check_circle_outline
                              : Icons.cancel_outlined,
                          color: isTaken
                              ? AppTheme.success
                              : AppTheme.textSecondary,
                        ),
                        title: Text(
                          '${log.date}  •  ${formatTime12h(log.scheduledTime, s.isAr)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: Text(
                          s.t(isTaken ? 'taken' : 'skipped'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isTaken
                                ? AppTheme.success
                                : AppTheme.textSecondary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppTheme.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
