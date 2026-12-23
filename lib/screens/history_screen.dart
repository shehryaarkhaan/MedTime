import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/dose.dart';
import '../models/medicine.dart';
import '../models/medicine_labels.dart';
import '../services/medicine_store.dart';
import '../services/settings_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';
import '../widgets/app_card.dart';
import '../widgets/app_icon_button.dart';
import '../widgets/hero_card.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/section_header.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime? _selected;

  DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Current week starting Monday or Sunday based on Settings.
  List<DateTime> _weekFor(DateTime today, {required bool startOnSunday}) {
    final offset = startOnSunday ? today.weekday % 7 : today.weekday - 1;
    return List.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day - offset + i),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        MedicineStore.instance,
        SettingsStore.instance,
      ]),
      builder: (context, _) => _content(),
    );
  }

  Widget _content() {
    final store = MedicineStore.instance;
    final now = DateTime.now();
    final today = _today;
    final week = _weekFor(
      today,
      startOnSunday: SettingsStore.instance.settings.startWeekOnSunday,
    );
    final selected = (_selected != null && week.any((d) => _isSameDay(d, _selected!)))
        ? _selected!
        : today;

    // Doses that have come due this week, plus any taken early.
    final due = [
      for (final day in week)
        ...store.dosesOn(day).where((d) => d.taken || !d.at.isAfter(now)),
    ];
    final taken = due.where((d) => d.taken).length;
    final progress = due.isEmpty ? 0.0 : taken / due.length;
    final selectedDoses = store.dosesOn(selected);

    return PageScaffold(
      topBar: AppTopBar(
        title: const BrandTitle('Dose ', 'History'),
        trailing: AppIconButton(icon: AppIcons.calendar, onTap: () {}),
      ),
      children: [
        const Text('Your progress', style: AppText.h1),
        const SizedBox(height: 7),
        const Text('Review your medicine-taking activity.', style: AppText.sub),
        HeroCard(
          eyebrow: 'This week',
          eyebrowAbove: true,
          title: 'Your week so far',
          subtitle: '$taken of ${due.length} doses taken.',
          stat: '${(progress * 100).round()}',
          statSuffix: '%',
          progress: progress,
        ),
        SectionHeader(
          DateFormat('MMMM y').format(today),
          trailing: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('This month', style: AppText.link),
              Icon(AppIcons.expandMore, size: 18, color: AppColors.primary),
            ],
          ),
        ),
        SizedBox(
          height: 70,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final d = week[i];
              return _DayChip(
                date: d,
                active: _isSameDay(d, selected),
                onTap: () => setState(() => _selected = d),
              );
            },
          ),
        ),
        SectionHeader(
          _isSameDay(selected, today)
              ? "Today's activity"
              : DateFormat('EEEE, d MMMM').format(selected),
        ),
        if (selectedDoses.isEmpty)
          const Text('No doses on this day', style: AppText.sub),
        for (final dose in selectedDoses) _DoseCard(dose: dose),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.date,
    required this.active,
    required this.onTap,
  });

  final DateTime date;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 43,
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 5),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: active ? AppColors.primary : AppColors.line),
        ),
        child: Column(
          children: [
            Text(
              DateFormat('E').format(date).toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                color: active ? const Color(0xFFD9F0EC) : AppColors.muted,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              '${date.day}',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: active ? Colors.white : AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoseCard extends StatelessWidget {
  const _DoseCard({required this.dose});

  final Dose dose;

  @override
  Widget build(BuildContext context) {
    final (label, kind) = switch (dose.log?.status) {
      DoseStatus.taken => ('Taken', StatusKind.done),
      DoseStatus.skipped => ('Skipped', StatusKind.pending),
      null when dose.at.isBefore(DateTime.now()) => (
          'Not logged',
          StatusKind.pending,
        ),
      null => ('Upcoming', StatusKind.pending),
    };

    return AppCard(
      child: MedRow(
        icon: dose.medicine.icon,
        title: dose.medicine.name,
        subtitles: ['${timeLabel(dose.at)} · ${dose.medicine.dose}'],
        trailing: StatusChip(label, kind: kind),
      ),
    );
  }
}