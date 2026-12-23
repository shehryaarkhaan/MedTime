import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/medicine_labels.dart';
import '../router/app_router.dart';
import '../services/medicine_store.dart';
import '../services/settings_store.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';
import '../widgets/app_card.dart';
import '../widgets/app_icon_button.dart';
import '../widgets/buttons.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/section_header.dart';

class MedicinesScreen extends StatefulWidget {
  const MedicinesScreen({super.key});

  @override
  State<MedicinesScreen> createState() => _MedicinesScreenState();
}

class _MedicinesScreenState extends State<MedicinesScreen> {
  String _query = '';
  bool _sortAscending = true;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        MedicineStore.instance,
        SettingsStore.instance,
      ]),
      builder: (context, _) {
        final now = DateTime.now();
        final items = MedicineStore.instance.medicines
            .where((m) => m.name.toLowerCase().contains(_query.toLowerCase()))
            .toList()
          ..sort((a, b) {
            final cmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
            return _sortAscending ? cmp : -cmp;
          });

        return PageScaffold(
          topBar: AppTopBar(
            title: const BrandTitle('My ', 'Medicines'),
            trailing: AppIconButton(
              icon: AppIcons.plus,
              tooltip: 'Add medicine',
              onTap: () => context.push(AppRoutes.addMedicine),
            ),
          ),
          floating: AddMedicineFab(
            onPressed: () => context.push(AppRoutes.addMedicine),
          ),
          children: [
            const Text('Your medicines', style: AppText.h1),
            const SizedBox(height: 7),
            const Text(
              'Manage your active medicine reminders.',
              style: AppText.sub,
            ),
            const SizedBox(height: 15),
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                hintText: 'Search medicines',
                prefixIcon: Icon(AppIcons.search, size: 20),
              ),
            ),
            SectionHeader(
              'Active · ${items.length}',
              actionLabel: _sortAscending ? 'Sort A–Z' : 'Sort Z–A',
              onAction: () => setState(() => _sortAscending = !_sortAscending),
            ),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 35),
                child: Center(
                  child: Text('No medicines found', style: AppText.sub),
                ),
              ),
            for (final m in items)
              AppCard(
                onTap: () => context.push(AppRoutes.medicineDetails(m.id)),
                child: MedRow(
                  icon: m.icon,
                  title: m.name,
                  subtitles: [
                    '${m.dose} · ${m.frequencyLabel}',
                    m.nextDoseLabel(now),
                  ],
                  trailing: const StatusChip('Active'),
                ),
              ),
          ],
        );
      },
    );
  }
}