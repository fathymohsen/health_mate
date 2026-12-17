import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_theme.dart';
import '../core/app_strings.dart';
import '../core/db_helper.dart';
import '../cubits/doctors_cubit.dart';
import '../cubits/medication_cubit.dart';
import '../cubits/readings_cubit.dart';
import '../cubits/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _editNameDialog(
    BuildContext context,
    AppStrings s,
    String currentName,
  ) async {
    final ctrl = TextEditingController(text: currentName);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('patient_name')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(s.t('cancel')),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<SettingsCubit>().setPatientName(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(s.t('save')),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  Future<void> _resetDemo(BuildContext context, AppStrings s) async {
    await DbHelper.instance.resetDemoData();
    if (!context.mounted) return;
    await context.read<MedicationCubit>().loadData();
    if (!context.mounted) return;
    await context.read<ReadingsCubit>().loadReadings();
    if (!context.mounted) return;
    await context.read<DoctorsCubit>().loadDoctors();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(s.t('reset_done'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final s = AppStrings(state.languageCode);

        return Scaffold(
          appBar: AppBar(title: Text(s.t('settings'))),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person_outline,
                          color: AppTheme.primary),
                      title: Text(s.t('patient_name')),
                      subtitle: Text(state.patientName),
                      trailing: const Icon(Icons.edit_outlined, size: 20),
                      onTap: () =>
                          _editNameDialog(context, s, state.patientName),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.language,
                                  color: AppTheme.primary),
                              const SizedBox(width: 14),
                              Text(
                                s.t('language'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<String>(
                              segments: [
                                ButtonSegment(
                                  value: 'ar',
                                  label: Text(s.t('arabic')),
                                ),
                                ButtonSegment(
                                  value: 'en',
                                  label: Text(s.t('english')),
                                ),
                              ],
                              selected: {state.languageCode},
                              onSelectionChanged: (sel) {
                                context
                                    .read<SettingsCubit>()
                                    .setLanguage(sel.first);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.text_fields,
                          color: AppTheme.primary),
                      title: Text(s.t('large_text')),
                      subtitle: Text(s.t('large_text_desc')),
                      value: state.largeText,
                      activeThumbColor: AppTheme.primary,
                      onChanged: (val) {
                        context.read<SettingsCubit>().toggleLargeText(val);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.restart_alt,
                      color: AppTheme.warning),
                  title: Text(s.t('reset_data')),
                  subtitle: Text(s.t('reset_data_desc')),
                  onTap: () => _resetDemo(context, s),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              'assets/icon/app_icon.png',
                              width: 42,
                              height: 42,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.t('about_app'),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                s.t('version'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.t('about_desc'),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
