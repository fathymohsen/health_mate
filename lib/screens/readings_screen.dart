import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../app_theme.dart';
import '../core/app_strings.dart';
import '../cubits/readings_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../models/health_reading.dart';
import '../widgets/empty_state.dart';
import '../widgets/reading_chart.dart';

class ReadingsScreen extends StatelessWidget {
  const ReadingsScreen({super.key});

  Future<void> _openAddSheet(
    BuildContext context,
    AppStrings s,
    String initialType,
  ) async {
    final formKey = GlobalKey<FormState>();
    final val1Ctrl = TextEditingController();
    final val2Ctrl = TextEditingController();
    final noteCtrl = TextEditingController();

    String type = initialType;
    String ctx = type == 'bp' ? 'morning' : 'fasting';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setModalState) {
            final contexts = type == 'bp'
                ? ['morning', 'evening', 'resting']
                : ['fasting', 'after_meal', 'random'];

            return Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                20,
                16,
                MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.t('add_reading'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'bp',
                          label: Text(s.t('blood_pressure')),
                          icon: const Icon(Icons.favorite_outline, size: 18),
                        ),
                        ButtonSegment(
                          value: 'sugar',
                          label: Text(s.t('blood_sugar')),
                          icon: const Icon(Icons.water_drop_outlined, size: 18),
                        ),
                      ],
                      selected: {type},
                      onSelectionChanged: (sel) {
                        setModalState(() {
                          type = sel.first;
                          ctx = type == 'bp' ? 'morning' : 'fasting';
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    if (type == 'bp')
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: val1Ctrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: s.t('systolic'),
                                hintText: '120',
                              ),
                              validator: (v) {
                                final n = double.tryParse((v ?? '').trim());
                                if (n == null || n < 50 || n > 260) {
                                  return s.t('invalid_number');
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: val2Ctrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: s.t('diastolic'),
                                hintText: '80',
                              ),
                              validator: (v) {
                                final n = double.tryParse((v ?? '').trim());
                                if (n == null || n < 30 || n > 160) {
                                  return s.t('invalid_number');
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      )
                    else
                      TextFormField(
                        controller: val1Ctrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: s.t('sugar_level'),
                          hintText: '110',
                        ),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n < 20 || n > 600) {
                            return s.t('invalid_number');
                          }
                          return null;
                        },
                      ),
                    const SizedBox(height: 14),
                    Text(
                      s.t('measurement_time'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: contexts.map((c) {
                        final selected = ctx == c;
                        return ChoiceChip(
                          label: Text(s.contextLabel(c)),
                          selected: selected,
                          selectedColor: AppTheme.primary,
                          labelStyle: TextStyle(
                            color:
                                selected ? Colors.white : AppTheme.textPrimary,
                          ),
                          onSelected: (_) => setModalState(() => ctx = c),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: noteCtrl,
                      decoration: InputDecoration(
                        labelText: s.t('notes'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final v1 = double.parse(val1Ctrl.text.trim());
                          final v2 = type == 'bp'
                              ? double.parse(val2Ctrl.text.trim())
                              : null;

                          await context.read<ReadingsCubit>().addReading(
                                HealthReading(
                                  type: type,
                                  value1: v1,
                                  value2: v2,
                                  context: ctx,
                                  note: noteCtrl.text.trim(),
                                ),
                              );
                          if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                        },
                        child: Text(s.t('save')),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    val1Ctrl.dispose();
    val2Ctrl.dispose();
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsCubit>().state.languageCode;
    final s = AppStrings(lang);

    return BlocBuilder<ReadingsCubit, ReadingsState>(
      builder: (context, state) {
        final isBp = state.selectedType == 'bp';
        final list = state.filteredReadings;

        return Scaffold(
          appBar: AppBar(title: Text(s.t('health_readings'))),
          body: state.isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                  children: [
                    SegmentedButton<String>(
                      segments: [
                        ButtonSegment(
                          value: 'bp',
                          label: Text(s.t('blood_pressure')),
                          icon: const Icon(Icons.favorite_outline, size: 18),
                        ),
                        ButtonSegment(
                          value: 'sugar',
                          label: Text(s.t('blood_sugar')),
                          icon: const Icon(Icons.water_drop_outlined, size: 18),
                        ),
                      ],
                      selected: {state.selectedType},
                      onSelectionChanged: (sel) {
                        context.read<ReadingsCubit>().selectType(sel.first);
                      },
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: s.t('latest_reading'),
                            value: state.latest == null
                                ? '--'
                                : isBp
                                    ? '${state.latest!.formattedValue} mmHg'
                                    : '${state.latest!.formattedValue} mg/dL',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            label: s.t('average'),
                            value: state.averageFormatted,
                          ),
                        ),
                      ],
                    ),
                    if (list.length >= 2) ...[
                      const SizedBox(height: 14),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.t('trend_chart'),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ReadingChart(
                                readings: list,
                                isBloodPressure: isBp,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    if (list.isEmpty)
                      EmptyState(
                        icon: Icons.monitor_heart_outlined,
                        title: s.t('no_readings'),
                      )
                    else
                      ...list.map((r) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _ReadingTile(
                              reading: r,
                              strings: s,
                              langCode: lang,
                              onDelete: () {
                                if (r.id != null) {
                                  context
                                      .read<ReadingsCubit>()
                                      .deleteReading(r.id!);
                                }
                              },
                            ),
                          )),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab_readings',
            onPressed: () => _openAddSheet(context, s, state.selectedType),
            icon: const Icon(Icons.add),
            label: Text(s.t('add_reading')),
          ),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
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
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadingTile extends StatelessWidget {
  final HealthReading reading;
  final AppStrings strings;
  final String langCode;
  final VoidCallback onDelete;

  const _ReadingTile({
    required this.reading,
    required this.strings,
    required this.langCode,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = reading.isHigh
        ? AppTheme.danger
        : reading.isLow
            ? AppTheme.warning
            : AppTheme.success;
    final statusText = reading.isHigh
        ? strings.t('status_high')
        : reading.isLow
            ? strings.t('status_low')
            : strings.t('status_normal');
    final unit = reading.type == 'bp' ? 'mmHg' : 'mg/dL';
    final dateText =
        DateFormat('d MMM, h:mm a', langCode).format(reading.recordedAt);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        title: Row(
          children: [
            Text(
              '${reading.formattedValue} $unit',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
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
                '${strings.contextLabel(reading.context)} • $dateText',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              if (reading.note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    reading.note,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline,
              size: 20, color: AppTheme.textSecondary),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
