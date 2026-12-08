import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/medicine.dart';
import '../models/sample_data.dart';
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
  late final DateTime _today;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _selected = _today;
  }

  /// Monday → Sunday of the current week.
  List<DateTime> get _week {
    final monday = _today.subtract(Duration(days: _today.weekday - 1));
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      topBar: AppTopBar(
        title: const BrandTitle('Dose ', 'History'),
        trailing: AppIconButton(icon: AppIcons.calendar, onTap: () {}),
      ),
      children: [
        const Text('Your progress', style: AppText.h1),
        const SizedBox(height: 7),
        const Text('Review your medicine-taking activity.', style: AppText.sub),
        const HeroCard(
          eyebrow: 'This week',
          eyebrowAbove: true,
          title: 'Great consistency!',
          subtitle: 'You took most of your doses.',
          stat: '86',
          statSuffix: '%',
          progress: 0.86,
        ),
        SectionHeader(
          DateFormat('MMMM y').format(_today),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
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
              final d = _week[i];
              return _DayChip(
                date: d,
                active: _isSameDay(d, _selected),
                onTap: () => setState(() => _selected = d),
              );
            },
          ),
        ),
        const SectionHeader("Today's activity"),
        for (final log in sampleDoseLogs) _DoseLogCard(log: log),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.date, required this.active, required this.onTap});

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

class _DoseLogCard extends StatelessWidget {
  const _DoseLogCard({required this.log});

  final DoseLog log;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: MedRow(
        icon: log.icon,
        title: log.medicine,
        subtitles: ['${log.timeLabel} · ${log.dose}'],
        trailing: log.taken
            ? const StatusChip('Taken', kind: StatusKind.done)
            : const StatusChip('Upcoming', kind: StatusKind.pending),
      ),
    );
  }
}
