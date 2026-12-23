import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../models/medicine.dart';
import '../models/medicine_labels.dart';
import '../router/app_router.dart';
import '../services/medicine_store.dart';
import '../services/settings_store.dart';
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

  void _show(ScaffoldMessengerState messenger, String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _markTaken(BuildContext context, Medicine m) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final dose = await MedicineStore.instance.markNextDoseTaken(m.id);
      _show(
        messenger,
        dose == null
            ? 'No dose left to mark today'
            : '${m.name} (${timeLabel(dose.at)}) marked as taken',
      );
    } catch (e) {
      debugPrint('Mark taken failed: $e');
      _show(messenger, 'Could not save. Please try again.');
    }
  }

  Future<void> _delete(BuildContext context, Medicine m) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${m.name}?'),
        content: const Text('Its dose history will also be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await MedicineStore.instance.delete(m.id);
      if (context.mounted) goBack(context, AppRoutes.medicines);
      _show(messenger, '${m.name} deleted');
    } catch (e) {
      debugPrint('Delete failed: $e');
      _show(messenger, 'Could not delete. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        MedicineStore.instance,
        SettingsStore.instance,
      ]),
      builder: (context, _) {
        final m = MedicineStore.instance.byId(medicineId);

        if (m == null) {
          return PageScaffold(
            topBar: AppTopBar.back(
              context: context,
              title: 'Medicine Details',
              onBack: () => goBack(context, AppRoutes.medicines),
            ),
            children: const [Text('Medicine not found', style: AppText.sub)],
          );
        }

        return _details(context, m);
      },
    );
  }

  Widget _details(BuildContext context, Medicine m) {
    final dateFmt = DateFormat('MMMM d, y');

    return PageScaffold(
      topBar: AppTopBar.back(
        context: context,
        title: 'Medicine Details',
        onBack: () => goBack(context, AppRoutes.medicines),
        trailing: AppIconButton(
          icon: AppIcons.ellipsis,
          tooltip: 'Delete medicine',
          onTap: () => _delete(context, m),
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
              Text('${m.typeLabel} · ${m.categoryLabel}', style: AppText.sub),
              const SizedBox(height: 10),
              const StatusChip('Active reminder'),
            ],
          ),
        ),
        QuickGrid(
          left: QuickCard(
            overline: 'DOSE',
            value: m.quantityLabel,
            caption: m.unitLabel,
          ),
          right: QuickCard(
            overline: 'FREQUENCY',
            value: m.frequencyLabel,
            caption: m.frequencyHint,
          ),
        ),
        const SectionHeader('Reminder time'),
        AppCard(
          child: MedRow(
            icon: AppIcons.clock,
            title: m.nextDoseLabel(DateTime.now()),
            subtitles: [m.instruction.isEmpty ? m.dose : m.instruction],
          ),
        ),
        const SectionHeader('Schedule'),
        AppCard(
          child: Column(
            children: rowsWithoutLastDivider([
              ListRow(
                title: 'Start date',
                subtitle: dateFmt.format(m.startDate),
              ),
              ListRow(
                title: 'End date',
                subtitle: m.endDate == null
                    ? 'No end date'
                    : dateFmt.format(m.endDate!),
              ),
              ListRow(
                title: 'Notes',
                subtitle: m.notes.isEmpty ? '—' : m.notes,
              ),
            ]),
          ),
        ),
        SecondaryButton(
          label: 'Mark as completed today',
          onPressed: () => _markTaken(context, m),
        ),
        SecondaryButton(
          label: 'Edit medicine',
          onPressed: () => context.push(AppRoutes.editMedicine(m.id)),
        ),
      ],
    );
  }
}