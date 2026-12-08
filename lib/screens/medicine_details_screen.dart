import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/sample_data.dart';
import '../router/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';
import '../widgets/app_card.dart';
import '../widgets/app_icon_button.dart';
import '../widgets/buttons.dart';
import '../widgets/list_row.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/quick_card.dart';
import '../widgets/section_header.dart';

class MedicineDetailsScreen extends StatelessWidget {
  const MedicineDetailsScreen({super.key, this.medicineId});

  final String? medicineId;

  void _demo(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final m = medicineById(medicineId);
    final dateFmt = DateFormat('MMMM d, y');

    return PageScaffold(
      topBar: AppTopBar.back(
        context: context,
        title: 'Medicine Details',
        onBack: () => goBack(context, AppRoutes.medicines),
        trailing: AppIconButton(
          icon: AppIcons.ellipsis,
          onTap: () => _demo(context, 'More options – connect to your logic'),
        ),
      ),
      children: [
        // .profile-head
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: AppColors.soft,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Icon(m.icon, size: 32, color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              Text(
                m.name,
                style: AppText.h1.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 7),
              Text('${m.type} · ${m.category}', style: AppText.sub),
              const SizedBox(height: 10),
              const StatusChip('Active reminder'),
            ],
          ),
        ),
        QuickGrid(
          left: QuickCard(overline: 'DOSE', value: m.quantity, caption: m.unit),
          right: QuickCard(
            overline: 'FREQUENCY',
            value: m.frequency,
            caption: m.frequencyHint,
          ),
        ),
        const SectionHeader('Reminder time'),
        AppCard(
          child: MedRow(
            icon: AppIcons.clock,
            title: m.timeLabel,
            subtitles: [m.instruction],
            trailing: GestureDetector(
              onTap: () => _demo(context, 'Edit reminder time'),
              child: const Text('Edit', style: AppText.link),
            ),
          ),
        ),
        const SectionHeader('Schedule'),
        AppCard(
          child: Column(
            children: rowsWithoutLastDivider([
              ListRow(title: 'Start date', subtitle: dateFmt.format(m.startDate)),
              ListRow(
                title: 'End date',
                subtitle:
                    m.endDate == null ? 'No end date' : dateFmt.format(m.endDate!),
              ),
              ListRow(
                title: 'Notes',
                subtitle: m.notes.isEmpty ? '—' : m.notes,
              ),
            ]),
          ),
        ),
        PrimaryButton(
          label: 'Edit Medicine',
          onPressed: () => _demo(context, 'Edit medicine – connect to your logic'),
        ),
        SecondaryButton(
          label: 'Mark as completed today',
          onPressed: () => _demo(context, '${m.name} marked as taken'),
        ),
      ],
    );
  }
}
