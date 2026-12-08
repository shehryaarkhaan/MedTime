import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../router/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';
import '../widgets/buttons.dart';
import '../widgets/form_widgets.dart';
import '../widgets/page_scaffold.dart';

class AddMedicineScreen extends StatefulWidget {
  const AddMedicineScreen({super.key});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  static const _types = ['Tablet', 'Capsule', 'Syrup', 'Injection', 'Drops'];
  static const _units = ['Tablet', 'Capsule', 'ml', 'Drops'];
  static const _frequencies = [
    'Daily',
    'Selected days',
    'Every X days',
    'Every X hours',
    'Once',
  ];

  final _name = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _notes = TextEditingController();

  String _type = _types.first;
  int _unit = 0;
  int _frequency = 0;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);
  DateTime? _startDate;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  void _save() {
    final messenger = ScaffoldMessenger.of(context);
    if (_name.text.trim().isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Please enter a medicine name')));
      return;
    }
    // TODO: persist the medicine + schedule the notification here.
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${_name.text.trim()} saved')));
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      topBar: AppTopBar.back(
        context: context,
        title: 'Add Medicine',
        onBack: () => goBack(context, AppRoutes.home),
      ),
      children: [
        const Text('MEDICINE DETAILS', style: AppText.eyebrow),
        const SizedBox(height: 5),
        const Text('Add a new medicine', style: AppText.h1),
        const SizedBox(height: 7),
        const Text('Enter the details to create a reminder.', style: AppText.sub),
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
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
        LabeledField(
          label: 'Reminder time',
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
            text: _startDate == null
                ? null
                : DateFormat('d MMM y').format(_startDate!),
            hint: 'Select date',
            icon: AppIcons.calendar,
            onTap: _pickDate,
          ),
        ),
        LabeledField(
          label: 'Additional notes (optional)',
          child: TextField(
            controller: _notes,
            decoration: const InputDecoration(
              hintText: 'e.g. Take after breakfast',
            ),
          ),
        ),
        PrimaryButton(label: 'Save Medicine', onPressed: _save),
        SecondaryButton(
          label: 'Cancel',
          onPressed: () => goBack(context, AppRoutes.home),
        ),
      ],
    );
  }
}
