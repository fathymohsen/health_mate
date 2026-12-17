import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app_theme.dart';
import '../core/app_strings.dart';
import '../cubits/medication_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../models/medication.dart';
import '../widgets/med_helpers.dart';

class AddEditMedicationScreen extends StatefulWidget {
  final Medication? medication;

  const AddEditMedicationScreen({super.key, this.medication});

  @override
  State<AddEditMedicationScreen> createState() =>
      _AddEditMedicationScreenState();
}

class _AddEditMedicationScreenState extends State<AddEditMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _dosageCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _notesCtrl;

  late String _form;
  late String _mealTiming;
  late List<String> _times;
  late int _colorIndex;
  late bool _isActive;

  static const _forms = ['tablet', 'capsule', 'syrup', 'injection', 'drops'];
  static const _mealTimings = ['before_meal', 'after_meal', 'anytime'];

  bool get _isEditing => widget.medication != null;

  @override
  void initState() {
    super.initState();
    final med = widget.medication;
    _nameCtrl = TextEditingController(text: med?.name ?? '');
    _dosageCtrl = TextEditingController(text: med?.dosage ?? '');
    _stockCtrl = TextEditingController(text: (med?.stock ?? 30).toString());
    _notesCtrl = TextEditingController(text: med?.notes ?? '');
    _form = med?.form ?? 'tablet';
    _mealTiming = med?.mealTiming ?? 'after_meal';
    _times = List<String>.from(med?.times ?? ['08:00']);
    _colorIndex = med?.colorIndex ?? 0;
    _isActive = med?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dosageCtrl.dispose();
    _stockCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked == null) return;
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    if (!_times.contains(formatted)) {
      setState(() {
        _times.add(formatted);
        _times.sort();
      });
    }
  }

  Future<void> _save(AppStrings s) async {
    if (!_formKey.currentState!.validate()) return;
    if (_times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.t('pick_one_time'))),
      );
      return;
    }

    final stock = int.tryParse(_stockCtrl.text.trim()) ?? 0;
    final med = Medication(
      id: widget.medication?.id,
      name: _nameCtrl.text.trim(),
      dosage: _dosageCtrl.text.trim(),
      form: _form,
      times: _times,
      mealTiming: _mealTiming,
      stock: stock < 0 ? 0 : stock,
      notes: _notesCtrl.text.trim(),
      colorIndex: _colorIndex,
      isActive: _isActive,
      createdAt: widget.medication?.createdAt,
    );

    final cubit = context.read<MedicationCubit>();
    if (_isEditing) {
      await cubit.updateMedication(med);
    } else {
      await cubit.addMedication(med);
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsCubit>().state.languageCode;
    final s = AppStrings(lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t(_isEditing ? 'edit_medication' : 'add_medication')),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionLabel(s.t('med_name')),
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(hintText: s.t('med_name_hint')),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? s.t('required_field') : null,
            ),
            const SizedBox(height: 16),
            _sectionLabel(s.t('dosage')),
            TextFormField(
              controller: _dosageCtrl,
              decoration: InputDecoration(hintText: s.t('dosage_hint')),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? s.t('required_field') : null,
            ),
            const SizedBox(height: 16),
            _sectionLabel(s.t('form')),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _forms.map((f) {
                final selected = _form == f;
                return ChoiceChip(
                  avatar: Icon(
                    medicationFormIcon(f),
                    size: 18,
                    color: selected ? Colors.white : AppTheme.textSecondary,
                  ),
                  label: Text(s.formLabel(f)),
                  selected: selected,
                  selectedColor: AppTheme.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _form = f),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _sectionLabel(s.t('meal_timing')),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _mealTimings.map((m) {
                final selected = _mealTiming == m;
                return ChoiceChip(
                  label: Text(s.mealLabel(m)),
                  selected: selected,
                  selectedColor: AppTheme.primary,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppTheme.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) => setState(() => _mealTiming = m),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionLabel(s.t('dose_times'), bottomPad: 0),
                TextButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.add_alarm, size: 18),
                  label: Text(s.t('add_time')),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _times.map((t) {
                return InputChip(
                  avatar: const Icon(Icons.schedule, size: 16),
                  label: Text(formatTime12h(t, s.isAr)),
                  onDeleted: () => setState(() => _times.remove(t)),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _sectionLabel(s.t('stock_count')),
            TextFormField(
              controller: _stockCtrl,
              keyboardType: TextInputType.number,
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                if (n == null || n < 0) return s.t('invalid_number');
                return null;
              },
            ),
            const SizedBox(height: 16),
            _sectionLabel(s.t('tag_color')),
            Row(
              children: List.generate(AppTheme.medColors.length, (index) {
                final color = AppTheme.medColors[index];
                final selected = _colorIndex == index;
                return Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: InkWell(
                    onTap: () => setState(() => _colorIndex = index),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: selected
                            ? Border.all(color: AppTheme.textPrimary, width: 2.5)
                            : null,
                      ),
                      child: selected
                          ? const Icon(Icons.check, color: Colors.white, size: 18)
                          : null,
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),
            _sectionLabel(s.t('notes')),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: InputDecoration(hintText: s.t('notes_hint')),
            ),
            const SizedBox(height: 12),
            Card(
              child: SwitchListTile(
                title: Text(
                  s.t('active_status'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                value: _isActive,
                activeThumbColor: AppTheme.primary,
                onChanged: (val) => setState(() => _isActive = val),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _save(s),
                child: Text(s.t('save')),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text, {double bottomPad = 8}) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPad),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }
}
