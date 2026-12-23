
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../models/app_settings.dart';
import '../router/app_router.dart';
import '../services/settings_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_icons.dart';
import '../theme/app_text.dart';
import '../widgets/app_card.dart';
import '../widgets/buttons.dart';
import '../widgets/list_row.dart';
import '../widgets/page_scaffold.dart';
import '../widgets/section_header.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _reminders;
  late bool _sound;
  late bool _vibration;
  late String _timeFormat;
  late String _firstDay;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final s = SettingsStore.instance.settings;
    _reminders = s.remindersEnabled;
    _sound = s.soundEnabled;
    _vibration = s.vibrationEnabled;
    _timeFormat = s.timeFormat;
    _firstDay = s.firstDayOfWeek;
  }

  Future<void> _save() async {
    if (_saving) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await SettingsStore.instance.save(
        AppSettings(
          remindersEnabled: _reminders,
          soundEnabled: _sound,
          vibrationEnabled: _vibration,
          timeFormat: _timeFormat,
          firstDayOfWeek: _firstDay,
        ),
      );
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Settings saved')));
    } catch (e) {
      debugPrint('Settings save failed: $e');
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not save settings. Try again.')),
        );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      topBar: AppTopBar.back(
        context: context,
        title: 'Settings',
        onBack: () => goBack(context, AppRoutes.profile),
      ),
      children: [
        const Text('App settings', style: AppText.h1),
        const SizedBox(height: 7),
        const Text(
          'Customize your reminder experience.',
          style: AppText.sub,
        ),

        // Notifications
        const SectionHeader('Notifications'),
        AppCard(
          child: Column(
            children: rowsWithoutLastDivider([
              ListRow(
                icon: AppIcons.bell,
                title: 'Medicine reminders',
                subtitle: 'Receive dose alerts',
                trailing: Switch(
                  value: _reminders,
                  onChanged: (v) => setState(() => _reminders = v),
                ),
              ),
              ListRow(
                icon: AppIcons.volume,
                title: 'Reminder sound',
                subtitle: 'Play sound with alerts',
                trailing: Switch(
                  value: _sound,
                  onChanged: (v) => setState(() => _sound = v),
                ),
              ),
              ListRow(
                icon: AppIcons.vibrate,
                title: 'Vibration',
                subtitle: 'Vibrate when reminder arrives',
                trailing: Switch(
                  value: _vibration,
                  onChanged: (v) => setState(() => _vibration = v),
                ),
              ),
            ]),
          ),
        ),

        // General settings
        const SectionHeader('General'),
        AppCard(
          child: Column(
            children: rowsWithoutLastDivider([
              ListRow(
                title: 'Time format',
                subtitle: 'Choose how times are displayed',
                trailing: _InlineDropdown(
                  value: _timeFormat,
                  items: const ['12-hour', '24-hour'],
                  onChanged: (v) => setState(() => _timeFormat = v),
                ),
              ),
              ListRow(
                title: 'First day of week',
                subtitle: 'Calendar preference',
                trailing: _InlineDropdown(
                  value: _firstDay,
                  items: const ['Monday', 'Sunday'],
                  onChanged: (v) => setState(() => _firstDay = v),
                ),
              ),
            ]),
          ),
        ),

        // Save settings button
        PrimaryButton(
          label: _saving ? 'Saving...' : 'Save Settings',
          onPressed: _saving ? null : _save,
        ),

        // API practice section
        const SectionHeader('Developer Practice'),
        AppCard(
          child: ListRow(
            icon: AppIcons.settings,
            title: 'GET / POST API Practice',
            subtitle: 'Test API requests and responses',
            trailing: const Icon(
              AppIcons.expandMore,
              color: AppColors.primary,
            ),
            onTap: () {
              context.push(AppRoutes.apiPractice);
            },
          ),
        ),
      ],
    );
  }
}

/// Borderless dropdown with primary-coloured bold text.
class _InlineDropdown extends StatelessWidget {
  const _InlineDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isDense: true,
        borderRadius: BorderRadius.circular(13),
        dropdownColor: Colors.white,
        icon: const Icon(
          AppIcons.expandMore,
          color: AppColors.primary,
        ),
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
        items: [
          for (final i in items)
            DropdownMenuItem(
              value: i,
              child: Text(i),
            ),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}
