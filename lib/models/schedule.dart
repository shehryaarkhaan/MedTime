enum ScheduleKind { daily, weekdays, everyXDays, everyXHours, once }

/// When a medicine is due. Times are minutes after midnight (9:00 AM = 540).
class Schedule {
  Schedule({
    required this.kind,
    required List<int> times,
    Set<int> weekdays = const {},
    this.interval = 1,
  })  : times = List.unmodifiable(times.toList()..sort()),
        weekdays = Set.unmodifiable(weekdays) {
    if (this.times.isEmpty || this.times.any((t) => t < 0 || t >= 1440)) {
      throw ArgumentError.value(times, 'times');
    }
    if (interval < 1) throw ArgumentError.value(interval, 'interval');
    if (kind == ScheduleKind.weekdays &&
        (weekdays.isEmpty || weekdays.any((d) => d < 1 || d > 7))) {
      throw ArgumentError.value(weekdays, 'weekdays');
    }
  }

  final ScheduleKind kind;

  /// For [ScheduleKind.everyXHours] only the first time is used, as the anchor.
  final List<int> times;

  /// [DateTime.monday] (1) to [DateTime.sunday] (7).
  final Set<int> weekdays;

  /// Days for everyXDays, hours for everyXHours.
  final int interval;

  /// Every due moment on [day], for a course running [start] to [end] inclusive.
  List<DateTime> occurrencesOn(DateTime day, DateTime start, [DateTime? end]) {
    // UTC calendar arithmetic, so daylight saving cannot shift the day count.
    DateTime utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    final since = utc(day).difference(utc(start)).inDays;
    if (since < 0 || (end != null && utc(day).isAfter(utc(end)))) return [];

    DateTime at(int minutes) =>
        DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

    switch (kind) {
      case ScheduleKind.daily:
        return times.map(at).toList();
      case ScheduleKind.weekdays:
        return weekdays.contains(day.weekday) ? times.map(at).toList() : [];
      case ScheduleKind.everyXDays:
        return since % interval == 0 ? times.map(at).toList() : [];
      case ScheduleKind.once:
        return since == 0 ? [at(times.first)] : [];
      case ScheduleKind.everyXHours:
        final step = interval * 60;
        final from = since * 1440;
        var t = times.first;
        if (t < from) t += ((from - t + step - 1) ~/ step) * step;
        return [for (; t < from + 1440; t += step) at(t - from)];
    }
  }

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'times': times,
        'weekdays': weekdays.toList(),
        'interval': interval,
      };

  factory Schedule.fromJson(Map<String, dynamic> json) => Schedule(
        kind: ScheduleKind.values.byName(json['kind'] as String),
        times: (json['times'] as List).cast<int>(),
        weekdays: (json['weekdays'] as List).cast<int>().toSet(),
        interval: json['interval'] as int,
      );
}