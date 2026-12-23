/// User preferences stored locally in SQLite.
class AppSettings {
  const AppSettings({
    this.remindersEnabled = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.timeFormat = '12-hour',
    this.firstDayOfWeek = 'Monday',
  });

  final bool remindersEnabled;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final String timeFormat; // '12-hour' or '24-hour'
  final String firstDayOfWeek; // 'Monday' or 'Sunday'

  bool get use24Hour => timeFormat == '24-hour';
  bool get startWeekOnSunday => firstDayOfWeek == 'Sunday';

  Map<String, Object?> toJson() => {
        'remindersEnabled': remindersEnabled ? 1 : 0,
        'soundEnabled': soundEnabled ? 1 : 0,
        'vibrationEnabled': vibrationEnabled ? 1 : 0,
        'timeFormat': timeFormat,
        'firstDayOfWeek': firstDayOfWeek,
      };

  factory AppSettings.fromJson(Map<String, Object?> json) => AppSettings(
        remindersEnabled: (json['remindersEnabled'] as int? ?? 1) != 0,
        soundEnabled: (json['soundEnabled'] as int? ?? 1) != 0,
        vibrationEnabled: (json['vibrationEnabled'] as int? ?? 1) != 0,
        timeFormat: json['timeFormat'] as String? ?? '12-hour',
        firstDayOfWeek: json['firstDayOfWeek'] as String? ?? 'Monday',
      );
}
