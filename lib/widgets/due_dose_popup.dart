import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path/path.dart' show join;
import 'package:sqflite/sqflite.dart';

import '../models/dose.dart';
import '../models/medicine.dart';
import '../models/medicine_labels.dart';
import '../router/app_router.dart';
import '../services/database_service.dart';
import '../services/medicine_store.dart';
import '../services/notification_service.dart';

String _key(Dose d) => '${d.medicine.id}|${d.at.toIso8601String()}';

/// Due, unanswered, and not from before the medicine was added.
List<Dose> _missed() => MedicineStore.instance.dueDoses().where((d) {
      // Ids of medicines you add are the time they were created.
      final created = int.tryParse(d.medicine.id);
      if (created == null) return true;
      final added = DateTime.fromMicrosecondsSinceEpoch(created);
      // One minute of grace for a dose set to the current time.
      return d.at.isAfter(added.subtract(const Duration(minutes: 1)));
    }).toList();

/// Shows each missed dose in a popup, once.
class DueDosePopup extends StatefulWidget {
  const DueDosePopup({super.key, required this.child});

  final Widget child;

  @override
  State<DueDosePopup> createState() => _DueDosePopupState();
}

class _DueDosePopupState extends State<DueDosePopup>
    with WidgetsBindingObserver {
  Timer? _startTimer;
  Timer? _timer;
  bool _busy = false;

  /// Remembers which doses have already popped up.
  late final Future<Database> _shown = _openShown();

  Future<Database> _openShown() async => openDatabase(
        join(await getDatabasesPath(), 'medtime_popups.db'),
        version: 1,
        onCreate: (db, _) =>
            db.execute('CREATE TABLE shown (dose TEXT PRIMARY KEY)'),
      );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    NotificationService.instance.tapped.addListener(_check);
    // The first check waits for the splash screen to finish.
    _startTimer = Timer(const Duration(milliseconds: 2500), _check);
    _timer = Timer.periodic(const Duration(seconds: 10), (_) => _check());
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _timer?.cancel();
    NotificationService.instance.tapped.removeListener(_check);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check(reload: true);
  }

  Future<void> _check({bool reload = false}) async {
    if (!mounted || _busy) return;
    _busy = true;
    try {
      // Picks up doses marked from a notification.
      if (reload) await MedicineStore.instance.load();

      final db = await _shown;
      final rows = await db.query('shown');
      final shown = rows.map((r) => r['dose'] as String).toSet();
      final fresh = _missed()
          .map(_key)
          .where((k) => !shown.contains(k))
          .toSet();
      if (!mounted || fresh.isEmpty) return;

      final path = appRouter.routerDelegate.currentConfiguration.uri.path;
      final navigator = appRouter.routerDelegate.navigatorKey.currentContext;
      if (path == AppRoutes.splash ||
          navigator == null ||
          !navigator.mounted) {
        return;
      }

      for (final key in fresh) {
        await db.insert(
          'shown',
          {'dose': key},
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      if (!navigator.mounted) return;
      await showDialog<void>(
        context: navigator,
        barrierDismissible: false,
        builder: (_) => _MissedDoseDialog(keys: fresh),
      );
    } catch (e) {
      debugPrint('Missed dose check failed: $e');
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _MissedDoseDialog extends StatefulWidget {
  const _MissedDoseDialog({required this.keys});

  final Set<String> keys;

  @override
  State<_MissedDoseDialog> createState() => _MissedDoseDialogState();
}

class _MissedDoseDialogState extends State<_MissedDoseDialog> {
  bool _saving = false;
  String? _error;

  List<Dose> get _doses =>
      _missed().where((d) => widget.keys.contains(_key(d))).toList();

  @override
  void initState() {
    super.initState();
    MedicineStore.instance.addListener(_refresh);
  }

  @override
  void dispose() {
    MedicineStore.instance.removeListener(_refresh);
    super.dispose();
  }

  /// Closes the popup once nothing is left to answer.
  void _refresh() {
    if (!mounted) return;
    if (_doses.isNotEmpty) {
      setState(() {});
    } else if (ModalRoute.of(context)?.isCurrent ?? false) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _mark(Dose dose, DoseStatus status) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await DatabaseService.instance.saveDoseLog(
        DoseLog(
          medicineId: dose.medicine.id,
          scheduledAt: dose.at,
          status: status,
          loggedAt: DateTime.now(),
        ),
      );
      await MedicineStore.instance.load();
    } catch (e) {
      debugPrint('Could not save dose: $e');
      if (mounted) _error = 'Could not save. Please try again.';
    }
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Missed medicine'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 13,
                    ),
                  ),
                ),
              for (final d in _doses) ...[
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(d.medicine.name),
                  subtitle: Text(
                    '${d.medicine.dose} · due ${timeLabel(d.at)}',
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => _mark(d, DoseStatus.skipped),
                      child: const Text('Skip'),
                    ),
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => _mark(d, DoseStatus.taken),
                      child: const Text('Taken'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}