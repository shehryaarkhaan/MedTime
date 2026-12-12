import 'medicine.dart';

/// One scheduled dose on a given day, with its log if the user acted on it.
class Dose {
  const Dose(this.medicine, this.at, this.log);

  final Medicine medicine;
  final DateTime at;
  final DoseLog? log;

  bool get taken => log?.status == DoseStatus.taken;
}

/// All doses due on [day], earliest first.
List<Dose> dosesFor(
  DateTime day,
  List<Medicine> medicines,
  List<DoseLog> logs,
) {
  return [
    for (final m in medicines)
      for (final at in m.dosesOn(day))
        Dose(
          m,
          at,
          logs
              .where((l) => l.medicineId == m.id && l.scheduledAt == at)
              .lastOrNull,
        ),
  ]..sort((a, b) => a.at.compareTo(b.at));
}