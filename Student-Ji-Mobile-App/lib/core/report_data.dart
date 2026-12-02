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
const reportNames = ['Student list', 'Incomplete records', 'Academic records', 'Attendance summary', 'Low attendance', 'Discipline and health notes', 'Certificates issued'];

Future<ReportTable> buildReport(String name, DateRange r) async {
  switch (name) {
    case 'Student list':
      final rows = [for (final x in await Store.sorted(tStudent)) if (true) [x.s('studentNo'), x.s('name'), x.s('className'), x.s('year'), x.s('guardian'), x.s('mobile'), x.s('status')]];
      return ReportTable(name, ['ID', 'Name', 'Class', 'Year', 'Guardian', 'Mobile', 'Status'], rows, notes: []);
    case 'Incomplete records':
      final rows = [for (final x in await Store.sorted(tStudent)) if ((x.s('status') == 'Active' && x.s('docsComplete') != 'Yes')) [x.s('studentNo'), x.s('name'), d(x, 'joined'), x.s('documents'), studentRecordAlert(x) == 3 ? 'Yes' : '']];
      return ReportTable(name, ['ID', 'Name', 'Admitted', 'Documents received', 'Overdue'], rows, notes: []);
    case 'Academic records':
      final rows = [for (final x in await Store.sorted(tAcademic)) if (true) [x.s('studentName'), x.s('year'), x.s('className'), x.s('percentage'), x.s('grade'), x.s('promotion')]];
      return ReportTable(name, ['Student', 'Year', 'Class', '%', 'Grade', 'Promotion'], rows, notes: []);
    case 'Attendance summary':
      final rows = [for (final x in await Store.sorted(tAttsum)) if (true) [x.s('studentName'), x.s('period'), x.s('daysPresent'), x.s('daysTotal'), x.s('pct')]];
      return ReportTable(name, ['Student', 'Period', 'Present', 'Working days', '%'], rows, notes: []);
    case 'Low attendance':
      final rows = [for (final x in await Store.sorted(tAttsum)) if ((attsumAlert(x) == 3)) [x.s('studentName'), x.s('period'), x.s('pct'), x.s('mobile')]];
      return ReportTable(name, ['Student', 'Period', '%', 'Parent mobile'], rows, notes: []);
    case 'Discipline and health notes':
      final rows = [for (final x in await Store.sorted(tIncident)) if (r.has(x.s('date'))) [d(x, 'date'), x.s('studentName'), x.s('kind'), x.s('severity'), x.s('incident'), x.s('action')]];
      return ReportTable(name, ['Date', 'Student', 'Type', 'Severity', 'Incident', 'Action'], rows, notes: []);
    case 'Certificates issued':
      final rows = [for (final x in await Store.sorted(tCertificate)) if (r.has(x.s('issuedOn')) && (x.s('status') == 'Issued')) [x.s('issueNo'), d(x, 'issuedOn'), x.s('studentName'), x.s('kind')]];
      return ReportTable(name, ['Issue no', 'Issued', 'Student', 'Type'], rows, notes: []);
  }
  return ReportTable(name, ['Report'], const [], notes: ['Unknown report']);
}
