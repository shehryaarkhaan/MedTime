import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/medicine.dart';
import '../models/medicine_labels.dart';
import '../router/app_router.dart';
import '../services/medicine_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';
import '../widgets/buttons.dart';
import '../widgets/form_widgets.dart';
import '../widgets/page_scaffold.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key, this.medicineId});

  /// Non-null when editing an existing medicine.
  final String? medicineId;

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  // Each list is in the same order as its enum.
  static const _types = [
    'Tablet',
    'Capsule',
    'Softgel',
    'Syrup',
    'Injection',
    'Drops',
  ];
  static const _units = ['Tablet', 'Capsule', 'Softgel', 'ml', 'Drops'];
  static const _categories = ['Medication', 'Supplement'];
  static const _frequencies = [
    'Daily',
    'Selected days',
    'Every X days',
    'Every X hours',
    'Once',
  ];
  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final _name = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _interval = TextEditingController(text: '2');
  final _instruction = TextEditingController();
  final _notes = TextEditingController();
  final Set<int> _weekdays = {};

  Medicine? _existing;
  String _type = _types.first;
  int _unit = 0;
  int _category = 0;
  int _frequency = 0;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  DateTime _startDate = DateUtils.dateOnly(DateTime.now());
  DateTime? _endDate;
  bool _saving = false;

  bool get _isEditing => _existing != null;

  ScheduleKind get _kind => ScheduleKind.values[_frequency];

  bool get _needsInterval =>
      _kind == ScheduleKind.everyXDays || _kind == ScheduleKind.everyXHours;

  @override
  void initState() {
    super.initState();
    final existing = MedicineStore.instance.byId(widget.medicineId);
    if (existing != null) {
      _existing = existing;
      _name.text = existing.name;
      _type = _types[existing.type.index];
      _quantity.text = existing.quantityLabel;
      _unit = existing.unit.index;
      _category = existing.category.index;
      _frequency = existing.schedule.kind.index;
      _weekdays.addAll(existing.schedule.weekdays);
      _interval.text = '${existing.schedule.interval}';
      final mins = existing.schedule.times.first;
      _time = TimeOfDay(hour: mins ~/ 60, minute: mins % 60);
      _startDate = DateUtils.dateOnly(existing.startDate);
      _endDate =
          existing.endDate == null ? null : DateUtils.dateOnly(existing.endDate!);
      _instruction.text = existing.instruction;
      _notes.text = existing.notes;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _interval.dispose();
    _instruction.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) {
      setState(() {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate,
      firstDate: _startDate,
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null && mounted) setState(() => _endDate = picked);
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (_saving) return;

    final name = _name.text.trim();
    final quantity = double.tryParse(_quantity.text.trim().replaceAll(',', '.'));
    final interval = _needsInterval ? int.tryParse(_interval.text.trim()) : 1;

    if (name.isEmpty) return _message('Please enter a medicine name');
    if (quantity == null || !quantity.isFinite || quantity <= 0) {
      return _message('Please enter a valid quantity');
    }
    if (interval == null || interval < 1) {
      return _message('Please enter a whole number of 1 or more');
    }
    if (_kind == ScheduleKind.weekdays && _weekdays.isEmpty) {
      return _message('Please select at least one day');
    }
    if (_endDate != null && _endDate!.isBefore(_startDate)) {
      return _message('End date cannot be before start date');
    }

    final existing = _existing;
    final medicine = Medicine(
      id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      type: MedicineType.values[_types.indexOf(_type)],
      category: MedicineCategory.values[_category],
      quantity: quantity,
      unit: DoseUnit.values[_unit],
      schedule: Schedule(
        kind: _kind,
        times: [_time.hour * 60 + _time.minute],
        weekdays: _kind == ScheduleKind.weekdays ? _weekdays : const {},
        interval: interval,
      ),
      startDate: _startDate,
      endDate: _endDate,
      instruction: _instruction.text.trim(),
      notes: _notes.text.trim(),
    );

    setState(() => _saving = true);
    try {
      await MedicineStore.instance.save(medicine);
      if (!mounted) return;
      _message(existing == null ? '$name saved' : '$name updated');
      goBack(
        context,
        existing == null
            ? AppRoutes.home
            : AppRoutes.medicineDetails(existing.id),
      );
    } catch (e) {
      debugPrint('Save failed: $e');
      if (mounted) _message('Could not save. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final backFallback = _isEditing
        ? AppRoutes.medicineDetails(_existing!.id)
        : AppRoutes.home;

    return PageScaffold(
      topBar: AppTopBar.back(
        context: context,
        title: _isEditing ? 'Edit Medicine' : 'Add Medicine',
        onBack: () => goBack(context, backFallback),
      ),
      children: [
        const Text('MEDICINE DETAILS', style: AppText.eyebrow),
        const SizedBox(height: 5),
        Text(
          _isEditing ? 'Update medicine' : 'Add a new medicine',
          style: AppText.h1,
        ),
        const SizedBox(height: 7),
        Text(
          _isEditing
              ? 'Update your medicine schedule and details.'
              : 'Enter the details to create a reminder.',
          style: AppText.sub,
        ),
        LabeledField(
          label: 'Medicine name',
          child: TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'e.g. Vitamin D'),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LabeledField(
                label: 'Medicine type',
                child: AppDropdown<String>(
                  value: _type,
                  items: _types,
                  onChanged: (v) => setState(() => _type = v),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: LabeledField(
                label: 'Quantity',
                child: TextField(
                  controller: _quantity,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(hintText: '1'),
                ),
              ),
            ),
          ],
        ),
        LabeledField(
          label: 'Dosage unit',
          child: ChoiceGroup(
            options: _units,
            selected: _unit,
            onChanged: (i) => setState(() => _unit = i),
          ),
        ),
        LabeledField(
          label: 'Category',
          child: ChoiceGroup(
            options: _categories,
            selected: _category,
            onChanged: (i) => setState(() => _category = i),
          ),
        ),
        const Divider(height: 29, thickness: 1, color: AppColors.line),
        const Text('REMINDER SCHEDULE', style: AppText.eyebrow),
        LabeledField(
          label: 'How often?',
          child: ChoiceGroup(
            options: _frequencies,
            selected: _frequency,
            onChanged: (i) => setState(() => _frequency = i),
          ),
        ),
        if (_kind == ScheduleKind.weekdays)
          LabeledField(
            label: 'Which days?',
            child: Wrap(
              spacing: 8,
              children: [
                for (var day = 1; day <= 7; day++)
                  FilterChip(
                    label: Text(_dayNames[day - 1]),
                    selected: _weekdays.contains(day),
                    onSelected: (on) => setState(
                      () => on ? _weekdays.add(day) : _weekdays.remove(day),
                    ),
                  ),
              ],
            ),
          ),
        if (_needsInterval)
          LabeledField(
            label: _kind == ScheduleKind.everyXDays
                ? 'Every how many days?'
                : 'Every how many hours?',
            child: TextField(
              controller: _interval,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(hintText: '2'),
            ),
          ),
        LabeledField(
          label: _kind == ScheduleKind.everyXHours
              ? 'First dose time'
              : 'Reminder time',
          child: PickerField(
            text: _time.format(context),
            hint: 'Select time',
            icon: AppIcons.clock,
            onTap: _pickTime,
          ),
        ),
        LabeledField(
          label: 'Start date',
          child: PickerField(
            text: DateFormat('d MMM y').format(_startDate),
            hint: 'Select date',
            icon: AppIcons.calendar,
            onTap: _pickDate,
          ),
        ),
        LabeledField(
          label: 'End date (optional)',
          child: Row(
            children: [
              Expanded(
                child: PickerField(
                  text: _endDate == null
                      ? null
                      : DateFormat('d MMM y').format(_endDate!),
                  hint: 'No end date',
                  icon: AppIcons.calendar,
                  onTap: _pickEndDate,
                ),
              ),
              if (_endDate != null) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => setState(() => _endDate = null),
                  child: const Text('Clear'),
                ),
              ],
            ],
          ),
        ),
        LabeledField(
          label: 'Instruction (optional)',
          child: TextField(
            controller: _instruction,
            decoration: const InputDecoration(
              hintText: 'e.g. After breakfast',
            ),
          ),
        ),
        LabeledField(
          label: 'Additional notes (optional)',
          child: TextField(
            controller: _notes,
            decoration: const InputDecoration(
              hintText: 'e.g. Take with food',
            ),
          ),
        ),
        PrimaryButton(
          label: _saving
              ? 'Saving...'
              : (_isEditing ? 'Update Medicine' : 'Save Medicine'),
          onPressed: _saving ? null : _save,
        ),
        SecondaryButton(
          label: 'Cancel',
          onPressed: () => goBack(context, backFallback),
        ),
      ],
    );
  }
}