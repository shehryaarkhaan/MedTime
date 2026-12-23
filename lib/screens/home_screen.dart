import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../models/medicine_labels.dart';
import '../router/app_router.dart';
import '../services/medicine_store.dart';
import '../services/settings_store.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';
import '../widgets/app_card.dart';
import '../widgets/app_icon_button.dart';
import '../widgets/buttons.dart';
import '../widgets/hero_card.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/quick_card.dart';
import '../widgets/section_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        MedicineStore.instance,
        SettingsStore.instance,
      ]),
      builder: (context, _) => _content(context),
    );
  }

  Widget _content(BuildContext context) {
    final store = MedicineStore.instance;
    final now = DateTime.now();
    final doses = store.dosesOn(now);
    final taken = doses.where((d) => d.taken).toList();
    final pending =
        doses.where((d) => d.log == null && !d.at.isBefore(now)).toList();

    return PageScaffold(
      topBar: AppTopBar(
        title: const BrandTitle('Med', 'Time'),
        trailing: AppIconButton(
          icon: AppIcons.bell,
          showDot: true,
          tooltip: 'Notifications',
          onTap: () {},
        ),
      ),
      floating: AddMedicineFab(
        onPressed: () => context.push(AppRoutes.addMedicine),
      ),
      children: [
        Text(
          DateFormat('EEEE, d MMMM').format(now).toUpperCase(),
          style: AppText.eyebrow,
        ),
        const SizedBox(height: 5),
        Text(_greeting(now.hour), style: AppText.h1),
        const SizedBox(height: 7),
        const Text('Stay on track with your health today.', style: AppText.sub),
        HeroCard(
          eyebrow: "Today's progress",
          title: 'Your doses today',
          subtitle: 'Keep following your medicine plan.',
          stat: '${taken.length}',
          statSuffix: '/${doses.length}',
          progress: doses.isEmpty ? 0 : taken.length / doses.length,
          pill: '${taken.length} of ${doses.length} taken',
        ),
        QuickGrid(
          left: QuickCard(
            icon: AppIcons.pill,
            value: '${store.medicines.length}',
            caption: 'Active medicines',
          ),
          right: QuickCard(
            icon: AppIcons.clock,
            value: '${pending.length}',
            caption: 'Upcoming today',
          ),
        ),
        SectionHeader(
          'Upcoming doses',
          actionLabel: 'See all',
          onAction: () => context.go(AppRoutes.medicines),
        ),
        if (pending.isEmpty)
          const Text('No more doses today', style: AppText.sub),
        for (final d in pending.take(2))
          AppCard(
            onTap: () =>
                context.push(AppRoutes.medicineDetails(d.medicine.id)),
            child: MedRow(
              icon: d.medicine.icon,
              title: d.medicine.name,
              subtitles: [
                [d.medicine.dose, d.medicine.instruction]
                    .where((s) => s.isNotEmpty)
                    .join(' · '),
              ],
              trailing: TimePill(timeLabel(d.at)),
            ),
          ),
        if (taken.isNotEmpty) ...[
          const SectionHeader(
            'Quick overview',
            trailing: Text('Today', style: AppText.small),
          ),
          AppCard(
            child: MedRow(
              icon: AppIcons.check,
              title: 'Latest dose taken',
              subtitles: [
                '${taken.last.medicine.name} · ${timeLabel(taken.last.at)}',
              ],
              trailing: const StatusChip('Taken', kind: StatusKind.done),
            ),
          ),
        ],
      ],
    );
  }
}