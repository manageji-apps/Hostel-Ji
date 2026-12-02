import 'db.dart';
import 'store.dart';
import 'util.dart';

class ReportTable {
  final String title;
  final List<String> headers;
  final List<List<String>> rows;
  final List<String> notes;
  ReportTable(this.title, this.headers, this.rows, {this.notes = const []});
}

class DateRange {
  final DateTime from, to; // inclusive
  const DateRange(this.from, this.to);
  bool has(String? s) {
    final d = parseDate(s);
    return d != null && !d.isBefore(from) && !d.isAfter(to);
  }

  String get label => '${fmtDate(dateStr(from))} to ${fmtDate(dateStr(to))}';
}

String _n(num v) => v % 1 == 0 ? '${v.toInt()}' : v.toStringAsFixed(1);
String d(Rec x, String k) => x.s(k).isEmpty ? '' : fmtDate(x.s(k));

/// The reports of the requirements document. Every figure is calculated from the recorded data, not typed in.
const reportNames = ['Occupancy', 'Check-ins and check-outs', 'Rent and fee dues', 'Rent collected', 'Mess summary', 'Out-passes', 'Complaints status', 'Discipline'];

Future<ReportTable> buildReport(String name, DateRange r) async {
  switch (name) {
    case 'Occupancy':
      final rooms = await Store.list(tRoom);
      final rows = [for (final x in rooms) [x.s('block'), x.s('roomNo'), x.s('type'), x.s('beds'), x.s('occupied').isEmpty ? '0' : x.s('occupied'), '${(int.tryParse(x.s('beds')) ?? 0) - (int.tryParse(x.s('occupied')) ?? 0)}', x.s('status')]];
      rows.sort((a, b) => (a[0] + a[1]).compareTo(b[0] + b[1]));
      return ReportTable(name, ['Block', 'Room', 'Type', 'Beds', 'Occupied', 'Vacant', 'Status'], rows, notes: [r.label]);
    case 'Check-ins and check-outs':
      final rows = [for (final x in await Store.sorted(tResident)) if (r.has(x.s('checkIn')) && (x.s('checkIn').isNotEmpty)) [x.s('name'), x.s('roomName'), d(x, 'checkIn'), d(x, 'checkOut'), x.s('status')]];
      return ReportTable(name, ['Name', 'Room', 'Check-in', 'Check-out', 'Status'], rows, notes: []);
    case 'Rent and fee dues':
      final rows = [for (final x in await Store.sorted(tRent)) if (r.has(x.s('dueDate')) && (x.s('status') == 'Due')) [x.s('residentName'), x.s('kind'), x.s('month'), x.s('amount'), d(x, 'dueDate'), rentAlert(x) == 3 ? 'Yes' : '']];
      return ReportTable(name, ['Resident', 'Type', 'Month', 'Amount', 'Due', 'Overdue'], rows, notes: []);
    case 'Rent collected':
      final rows = [for (final x in await Store.sorted(tRent)) if (r.has(x.s('paidOn')) && (x.s('status') == 'Paid')) [x.s('no'), d(x, 'paidOn'), x.s('residentName'), x.s('kind'), x.s('mode'), x.s('amount')]];
      return ReportTable(name, ['Receipt', 'Paid on', 'Resident', 'Type', 'Mode', 'Amount'], rows, notes: []);
    case 'Mess summary':
      final rows = [for (final x in await Store.sorted(tMess)) if (true) [x.s('residentName'), x.s('month'), x.s('mealDays'), x.s('extras'), x.s('amount'), x.s('status')]];
      return ReportTable(name, ['Resident', 'Month', 'Meal days', 'Extras', 'Bill', 'Status'], rows, notes: []);
    case 'Out-passes':
      final rows = [for (final x in await Store.sorted(tOutpass)) if (r.has(x.s('outDate'))) [x.s('residentName'), d(x, 'outDate'), d(x, 'expectedBack'), d(x, 'returnedOn'), x.s('returnedOn').isNotEmpty && x.s('returnedOn').compareTo(x.s('expectedBack')) > 0 ? 'Late' : '', x.s('status')]];
      return ReportTable(name, ['Resident', 'Out', 'Expected back', 'Returned', 'Late', 'Status'], rows, notes: []);
    case 'Complaints status':
      final rows = [for (final x in await Store.sorted(tComplaint)) if (r.has(x.s('raisedOn'))) [d(x, 'raisedOn'), x.s('title'), x.s('roomName'), x.s('assignedTo'), x.s('status')]];
      return ReportTable(name, ['Raised', 'Complaint', 'Room', 'Assigned to', 'Status'], rows, notes: []);
    case 'Discipline':
      final rows = [for (final x in await Store.sorted(tDiscipline)) if (r.has(x.s('date'))) [d(x, 'date'), x.s('residentName'), x.s('kind'), x.s('incident'), x.s('action')]];
      return ReportTable(name, ['Date', 'Resident', 'Type', 'Incident', 'Action'], rows, notes: []);
  }
  return ReportTable(name, ['Report'], const [], notes: ['Unknown report']);
}
