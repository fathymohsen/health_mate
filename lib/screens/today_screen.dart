import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../app_theme.dart';
import '../core/app_strings.dart';
import '../cubits/medication_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/dose_card.dart';
import '../widgets/empty_state.dart';
import 'add_edit_medication_screen.dart';
import 'medication_details_screen.dart';
import 'settings_screen.dart';

class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final s = AppStrings(settings.languageCode);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.isAr
                  ? '${s.t('hello')}، ${settings.patientName}'
                  : '${s.t('hello')}, ${settings.patientName}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(
              DateFormat('EEEE, d MMM', settings.languageCode)
                  .format(DateTime.now()),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: s.t('settings'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<MedicationCubit, MedicationState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final doses = state.scheduledDoses;
          final lowStock = state.lowStockMedications;

          return RefreshIndicator(
            onRefresh: () => context.read<MedicationCubit>().loadData(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
              children: [
                _DateStrip(
                  selectedDate: state.selectedDate,
                  langCode: settings.languageCode,
                  onSelect: (date) {
                    context.read<MedicationCubit>().changeDate(date);
                  },
                ),
                const SizedBox(height: 14),
                _ProgressCard(state: state, strings: s),
                if (lowStock.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _LowStockBanner(
                    medName: lowStock.first.name,
                    stock: lowStock.first.stock,
                    strings: s,
                    onTap: () {
                      if (lowStock.first.id == null) return;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MedicationDetailsScreen(
                            medicationId: lowStock.first.id!,
                          ),
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.t('today_schedule'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    if (!_isSameDay(state.selectedDate, DateTime.now()))
                      TextButton(
                        onPressed: () {
                          context
                              .read<MedicationCubit>()
                              .changeDate(DateTime.now());
                        },
                        child: Text(s.t('today')),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (doses.isEmpty)
                  EmptyState(
                    icon: Icons.medication_outlined,
                    title: s.t('no_doses_today'),
                    subtitle: s.t('add_first_med'),
                    action: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddEditMedicationScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: Text(s.t('add_medication')),
                    ),
                  )
                else
                  ...doses.map(
                    (dose) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: DoseCard(
                        dose: dose,
                        strings: s,
                        onTake: () => context
                            .read<MedicationCubit>()
                            .setDoseStatus(dose, 'taken'),
                        onSkip: () => context
                            .read<MedicationCubit>()
                            .setDoseStatus(dose, 'skipped'),
                        onUndo: () => context
                            .read<MedicationCubit>()
                            .setDoseStatus(dose, 'pending'),
                        onTap: () {
                          if (dose.medication.id == null) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MedicationDetailsScreen(
                                medicationId: dose.medication.id!,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_today',
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditMedicationScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: Text(s.t('add_medication')),
      ),
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _DateStrip extends StatelessWidget {
  final DateTime selectedDate;
  final String langCode;
  final ValueChanged<DateTime> onSelect;

  const _DateStrip({
    required this.selectedDate,
    required this.langCode,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day).add(Duration(days: i - 3)),
    );

    return SizedBox(
      height: 70,
      child: Row(
        children: days.map((day) {
          final isSelected = day.year == selectedDate.year &&
              day.month == selectedDate.month &&
              day.day == selectedDate.day;
          final isToday = day.year == today.year &&
              day.month == today.month &&
              day.day == today.day;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: InkWell(
                onTap: () => onSelect(day),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primary : AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primary
                          : isToday
                              ? AppTheme.primary.withValues(alpha: 0.5)
                              : AppTheme.border,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('E', langCode).format(day),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.9)
                              : AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final MedicationState state;
  final AppStrings strings;

  const _ProgressCard({required this.state, required this.strings});

  @override
  Widget build(BuildContext context) {
    final pct = (state.adherenceRatio * 100).round();
    final allDone = state.totalCount > 0 && state.takenCount == state.totalCount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.t('daily_progress'),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$pct%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: state.adherenceRatio,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            allDone
                ? strings.t('all_done')
                : '${state.takenCount} ${strings.t('of')} ${state.totalCount} ${strings.t('doses_completed')}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _LowStockBanner extends StatelessWidget {
  final String medName;
  final int stock;
  final AppStrings strings;
  final VoidCallback onTap;

  const _LowStockBanner({
    required this.medName,
    required this.stock,
    required this.strings,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: AppTheme.warning.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.warning.withValues(alpha: 0.35)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: AppTheme.warning,
              size: 22,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${strings.t('low_stock_alert')}: $medName ($stock ${strings.t('left')})',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
          ],
        ),
      ),
    );
  }
}
