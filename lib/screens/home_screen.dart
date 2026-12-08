import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../models/sample_data.dart';
import '../router/app_router.dart';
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
    final now = DateTime.now();
    final upcoming = sampleMedicines.take(2).toList();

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
        const HeroCard(
          eyebrow: "Today's progress",
          title: "You're doing great!",
          subtitle: 'Keep following your medicine plan.',
          stat: '2',
          statSuffix: '/5',
          progress: 0.4,
          pill: '2 doses completed',
        ),
        const QuickGrid(
          left: QuickCard(
            icon: AppIcons.pill,
            value: '5',
            caption: 'Active medicines',
          ),
          right: QuickCard(
            icon: AppIcons.clock,
            value: '3',
            caption: 'Upcoming reminders',
          ),
        ),
        SectionHeader(
          'Upcoming doses',
          actionLabel: 'See all',
          onAction: () => context.go(AppRoutes.medicines),
        ),
        for (final m in upcoming)
          AppCard(
            onTap: () => context.push(AppRoutes.medicineDetails(m.id)),
            child: MedRow(
              icon: m.icon,
              title: m.name,
              subtitles: ['${m.dose} · ${m.instruction}'],
              trailing: TimePill(m.timeLabel),
            ),
          ),
        const SectionHeader(
          'Quick overview',
          trailing: Text('Today', style: AppText.small),
        ),
        const AppCard(
          child: MedRow(
            icon: AppIcons.check,
            title: 'Morning dose completed',
            subtitles: ['Vitamin C · 08:00 AM'],
            trailing: StatusChip('Taken', kind: StatusKind.done),
          ),
        ),
      ],
    );
  }
}
