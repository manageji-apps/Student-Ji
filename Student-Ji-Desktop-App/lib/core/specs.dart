import 'package:flutter/material.dart';

import 'app_state.dart';
import 'db.dart';
import 'perms.dart';
import 'store.dart';
import 'util.dart';
import '../widgets.dart';

// ====================================================================== record types
const tUnit = 'unit'; // branch / department: the scope a person is assigned to
const tStudent = 'student';
const tAcademic = 'academic';
const tAttsum = 'attsum';
const tIncident = 'incident';
const tCertificate = 'certificate';
const tAudit = 'audit';
const tSettings = 'settings';
const entityTypes = {tUnit, tStudent, tAcademic, tAttsum, tIncident, tCertificate, tAudit, tSettings};
/// Types where the newest write simply wins (no conflict dialog).
const lastWriterWinsTypes = {tAudit, tSettings};
/// Types that must reach a new device before the records that refer to them.
const syncFirstTypes = {tUnit, tStudent};

// ====================================================================== field model
enum FT { text, multiline, number, money, date, time, choice, ref, multiref, flag, phone, email }

class Fld {
  final String key, label;
  final FT t;
  final List<String> opts;
  final String? ref; // record type this field points to
  final bool req;
  final String? hint;
  final String? def;
  const Fld(this.key, this.label, this.t, {this.opts = const [], this.ref, this.req = false, this.hint, this.def});
}

/// A one-tap workflow button on a record (Approve, Resolve, Check out ...): sets fields and saves.
class RecAction {
  final String label;
  final IconData icon;
  final Set<String>? roles; // null = anyone who may edit the record
  final bool Function(Rec) visible;
  final Map<String, dynamic> Function(Rec) apply;
  final String? confirm;
  const RecAction(this.label, this.icon, this.visible, this.apply, {this.roles, this.confirm});
}

/// Records of another type that point to this one (replies of a ticket, movements of an item ...), shown on the detail screen.
class ChildDef {
  final String type, refKey, label;
  const ChildDef(this.type, this.refKey, this.label);
}

typedef SpecBefore = Future<Map<String, dynamic>?> Function(Map<String, dynamic> data, Rec? existing);
typedef SpecAfter = Future<void> Function(Rec rec);

/// 0 = none, 1 = fine (green), 2 = soon (orange), 3 = overdue / expired (light red).
Color? alertTint(int level) => switch (level) { 3 => const Color(0xFFFFDADA), 2 => const Color(0xFFFFE8CC), 1 => const Color(0xFFDDF3E1), _ => null };
Color alertColor(int level) => switch (level) { 3 => const Color(0xFFE5484D), 2 => const Color(0xFFF08A24), _ => const Color(0xFF2EA66B) };

class Spec {
  final String type, title, plural;
  final IconData icon;
  final Color color;
  final List<Fld> fields;
  final String Function(Rec) titleOf;
  final String Function(Rec) subtitleOf;
  final String? statusKey; // field shown as a coloured chip
  final String? numberPrefix; // e.g. 'TKT' -> TKT-2026-001 in field `no`
  final String? dateKey; // used to sort
  final bool descending;
  final int Function(Rec)? alert; // colour coding of a row (see alertTint)
  final List<RecAction> actions;
  final List<ChildDef> children;
  final SpecBefore? beforeSave;
  final SpecAfter? afterSave;
  final int? alertRecent; // the Alerts screen only lists records of the last N days (history types)
  final String? privType; // (not used by the generated apps)
  final List<Fld> privFields;
  const Spec({
    required this.type, required this.title, required this.plural, required this.icon, required this.color, required this.fields,
    required this.titleOf, required this.subtitleOf, this.statusKey, this.numberPrefix, this.dateKey, this.descending = false,
    this.alert, this.actions = const [], this.children = const [], this.beforeSave, this.afterSave, this.alertRecent, this.privType, this.privFields = const [],
  });

  Fld? field(String k) {
    for (final f in [...fields, ...privFields]) {
      if (f.key == k) return f;
    }
    return null;
  }
}

String _s(Rec r, String k) => r.s(k);

/// 1234567.5 -> "12,34,567.50" (Indian digit grouping).
String money(num v) {
  final neg = v < 0;
  final parts = v.abs().toStringAsFixed(2).split('.');
  var i = parts[0];
  if (i.length > 3) {
    final last3 = i.substring(i.length - 3);
    var rest = i.substring(0, i.length - 3);
    final g = <String>[];
    while (rest.length > 2) {
      g.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) g.insert(0, rest);
    i = '${g.join(',')},$last3';
  }
  return '${neg ? '-' : ''}$i.${parts[1]}';
}

/// Colour of a status chip.
Color statusColor(String s) {
  const green = {'Active', 'Approved', 'Completed', 'Resolved', 'Closed', 'Done', 'Present', 'Received', 'Valid', 'Delivered', 'Paid', 'Available', 'Verified', 'Passed', 'Fixed'};
  const orange = {'Pending', 'Planned', 'Requested', 'Submitted', 'New', 'Open', 'In progress', 'In Progress', 'On hold', 'On Hold', 'Assigned', 'Waiting', 'Late', 'Half day', 'Draft', 'Scheduled', 'Due soon', 'Low stock'};
  const red = {'Rejected', 'Cancelled', 'Inactive', 'Absent', 'Overdue', 'Expired', 'Breached', 'Urgent', 'Failed', 'Out of stock', 'Suspended'};
  if (green.contains(s)) return const Color(0xFF2E9E5B);
  if (orange.contains(s)) return const Color(0xFFE08A00);
  if (red.contains(s)) return const Color(0xFFD64545);
  return const Color(0xFF3F7FEA);
}

double num_(Rec r, String k) => double.tryParse(r.s(k)) ?? 0;
String _joinNonEmpty(Iterable<String> a, [String sep = ' · ']) => a.where((x) => x.trim().isNotEmpty).join(sep);
int daysTo(String? date) {
  final d = parseDate(date);
  return d == null ? 99999 : d.difference(today()).inDays;
}
/// Light red when the date has passed, orange when it is within [soon] days, green otherwise (0 when there is no date).
int dateAlert(String? date, [int soon = 10]) {
  if (date == null || date.isEmpty) return 0;
  final n = daysTo(date);
  return n < 0 ? 3 : (n <= soon ? 2 : 1);
}

// ====================================================================== choices
const genders = ['Male', 'Female', 'Other'];
const studentStatuses = ['Active', 'Promoted', 'Transferred', 'Left'];
const yesNo = ['Yes', 'No'];
const promotions = ['Pending', 'Promoted', 'Detained'];
const incidentKinds = ['Discipline', 'Health', 'Achievement', 'Other'];
const severities = ['Low', 'Medium', 'High'];
const certKinds = ['Bonafide certificate', 'Transfer certificate', 'Character certificate'];
const certStatuses = ['Requested', 'Verified', 'Issued', 'Rejected'];

final specUnit = Spec(
  type: tUnit, title: 'Campus', plural: 'Campuses', icon: Icons.apartment_rounded, color: const Color(0xFF8B6CF0),
  fields: const [
    Fld('name', 'Name', FT.text, req: true),
    Fld('code', 'Code', FT.text),
    Fld('address', 'Address / location', FT.multiline),
    Fld('head', 'Head / in-charge', FT.text),
  ],
  titleOf: (r) => _s(r, 'name'), subtitleOf: (r) => _joinNonEmpty([_s(r, 'code'), _s(r, 'head')]),
);

final specStudent = Spec(
  type: tStudent, title: 'Student', plural: 'Students', icon: Icons.badge_rounded, color: const Color(0xFF2F6AE0),
  fields: [
    Fld('name', 'Student name', FT.text, req: true),
    Fld('studentNo', 'Student ID', FT.text, hint: 'Filled for you'),
    Fld('photo', 'Photo link', FT.text),
    Fld('dob', 'Date of birth', FT.date),
    Fld('gender', 'Gender', FT.choice, opts: genders),
    Fld('className', 'Class / programme', FT.text),
    Fld('year', 'Academic year', FT.text),
    Fld('joined', 'Admission date', FT.date),
    Fld('guardian', 'Parent / guardian', FT.text),
    Fld('parentMobile', 'Parent mobile (parent logs in with this)', FT.phone),
    Fld('contact', 'Student mobile', FT.phone),
    Fld('address', 'Address', FT.multiline),
    Fld('bloodGroup', 'Blood group', FT.text),
    Fld('medical', 'Medical notes', FT.text),
    Fld('emergency', 'Emergency contact', FT.phone),
    Fld('documents', 'Documents received', FT.text),
    Fld('docsComplete', 'All documents verified', FT.choice, opts: yesNo, def: 'No'),
    Fld('consent', 'Guardian consent recorded', FT.choice, opts: yesNo, def: 'No'),
    Fld('status', 'Status', FT.choice, opts: studentStatuses, def: 'Active'),
    Fld('unitId', 'Campus', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('studentNo'), r.s('name')]),
  subtitleOf: (r) => _joinNonEmpty([r.s('className'), r.s('year'), r.s('guardian'), r.s('status')]),
  statusKey: 'status',
  alert: (r) => studentRecordAlert(r),
  beforeSave: studentBefore,
  children: [ChildDef(tAcademic, 'studentId', 'Academic record'), ChildDef(tAttsum, 'studentId', 'Attendance summary'), ChildDef(tIncident, 'studentId', 'Incidents'), ChildDef(tCertificate, 'studentId', 'Certificates')],
);

final specAcademic = Spec(
  type: tAcademic, title: 'Academic record', plural: 'Academic records', icon: Icons.school_rounded, color: const Color(0xFF8B6CF0),
  fields: [
    Fld('studentId', 'Student', FT.ref, ref: tStudent, req: true),
    Fld('year', 'Academic year', FT.text, req: true),
    Fld('className', 'Class / programme', FT.text),
    Fld('subjects', 'Subjects', FT.text),
    Fld('totalMarks', 'Marks obtained', FT.number),
    Fld('maxMarks', 'Maximum marks', FT.number),
    Fld('percentage', 'Percentage', FT.number, hint: 'Worked out for you'),
    Fld('grade', 'Grade', FT.text),
    Fld('promotion', 'Promotion', FT.choice, opts: promotions, def: 'Pending'),
    Fld('remarks', 'Teacher remarks', FT.text),
    Fld('unitId', 'Campus', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('studentName'), r.s('year')], ' - '),
  subtitleOf: (r) => _joinNonEmpty([r.s('className'), r.s('percentage').isEmpty ? '' : '${r.s('percentage')}%', r.s('grade'), r.s('promotion')]),
  statusKey: 'promotion',
  alert: (r) => r.s('promotion') == 'Detained' ? 3 : (r.s('promotion') == 'Pending' ? 2 : 1),
  beforeSave: academicBefore,
  actions: [
      RecAction('Promote', Icons.trending_up_rounded, (r) => r.s('promotion') == 'Pending', (r) => {'promotion': 'Promoted'}, roles: {'org_admin', 'registrar', 'principal'}, confirm: 'Promote this student?', ),
    ],
);

final specAttsum = Spec(
  type: tAttsum, title: 'Attendance summary', plural: 'Attendance summary', icon: Icons.fact_check_rounded, color: const Color(0xFF2EA66B),
  fields: [
    Fld('studentId', 'Student', FT.ref, ref: tStudent, req: true),
    Fld('period', 'Month / term', FT.text, req: true),
    Fld('daysTotal', 'Working days', FT.number, req: true),
    Fld('daysPresent', 'Days present', FT.number, req: true),
    Fld('daysAbsent', 'Days absent', FT.number, hint: 'Worked out for you'),
    Fld('pct', 'Attendance %', FT.number, hint: 'Worked out for you'),
    Fld('unitId', 'Campus', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('studentName'), r.s('period')], ' - '),
  subtitleOf: (r) => _joinNonEmpty(['present ${r.s('daysPresent')} of ${r.s('daysTotal')}', r.s('pct').isEmpty ? '' : '${r.s('pct')}%']),
  alert: (r) => attsumAlert(r),
  beforeSave: attsumBefore,
);

final specIncident = Spec(
  type: tIncident, title: 'Incident / note', plural: 'Discipline and health', icon: Icons.report_problem_rounded, color: const Color(0xFFF08A24),
  fields: [
    Fld('studentId', 'Student', FT.ref, ref: tStudent, req: true),
    Fld('date', 'Date', FT.date, req: true),
    Fld('kind', 'Type', FT.choice, opts: incidentKinds, def: 'Discipline'),
    Fld('severity', 'Severity', FT.choice, opts: severities, def: 'Low'),
    Fld('incident', 'What happened', FT.multiline, req: true),
    Fld('action', 'Action taken', FT.multiline),
    Fld('unitId', 'Campus', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('studentName'), r.s('kind')], ' - '),
  subtitleOf: (r) => _joinNonEmpty([fmtDate(r.s('date')), r.s('severity'), r.s('incident')]),
  dateKey: 'date',
  descending: true,
  alert: (r) => r.s('kind') == 'Achievement' ? 1 : (r.s('severity') == 'High' ? 3 : (r.s('severity') == 'Medium' ? 2 : 0)),
  beforeSave: incidentBefore,
  alertRecent: 30,
);

final specCertificate = Spec(
  type: tCertificate, title: 'Certificate request', plural: 'Certificates', icon: Icons.workspace_premium_rounded, color: const Color(0xFFF0668F),
  fields: [
    Fld('studentId', 'Student', FT.ref, ref: tStudent, req: true),
    Fld('kind', 'Type', FT.choice, opts: certKinds, def: 'Bonafide certificate'),
    Fld('requestedOn', 'Requested on', FT.date),
    Fld('purpose', 'Purpose', FT.text),
    Fld('status', 'Status', FT.choice, opts: certStatuses, def: 'Requested'),
    Fld('issueNo', 'Issue number', FT.text, hint: 'Filled when issued'),
    Fld('issuedOn', 'Issued on', FT.date),
    Fld('unitId', 'Campus / centre', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('studentName'), r.s('kind')], ' - '),
  subtitleOf: (r) => _joinNonEmpty([r.s('issueNo'), r.s('purpose'), r.s('status')]),
  statusKey: 'status',
  numberPrefix: 'CRT',
  dateKey: 'requestedOn',
  descending: true,
  alert: (r) => r.s('status') == 'Issued' ? 1 : (r.s('status') == 'Rejected' ? 0 : 2),
  beforeSave: certificateBefore,
  actions: [
      RecAction('Verify', Icons.verified_outlined, (r) => r.s('status') == 'Requested', (r) => {'status': 'Verified'}, roles: {'registrar'}, ),
      RecAction('Issue', Icons.workspace_premium_rounded, (r) => r.s('status') == 'Verified', (r) => {'status': 'Issued', 'issuedOn': dateStr(today())}, roles: {'principal'}, confirm: 'Issue this certificate? An issue number is given.', ),
      RecAction('Reject', Icons.cancel_outlined, (r) => r.s('status') == 'Requested' || r.s('status') == 'Verified', (r) => {'status': 'Rejected'}, roles: {'registrar'}, confirm: 'Reject this request?', ),
    ],
);

final Map<String, Spec> specs = {
  tUnit: specUnit,
  tStudent: specStudent,
  tAcademic: specAcademic,
  tAttsum: specAttsum,
  tIncident: specIncident,
  tCertificate: specCertificate,
};

/// Choices a person may pick (approvals can only be given by the right roles; the spreadsheet script refuses them from anyone else).
List<String> domainOptions(Spec spec, Fld f, Map<String, dynamic> v) {
  if (spec.type == tCertificate && f.key == 'status' && !Perms.hasAny({'org_admin', 'principal'})) return [for (final o in f.opts) if (o != 'Issued') o];
  if (spec.type == tAcademic && f.key == 'promotion' && !Perms.hasAny({'org_admin', 'registrar', 'principal'})) return [for (final o in f.opts) if (o != 'Promoted') o];
  return f.opts;
}

/// Called when a field changes in a form (dependent choices).
void domainOnChange(Spec spec, String key, Map<String, dynamic> v) {
}


// ====================================================================== student record rules
void _say(String m) {
  final c = navKey.currentContext;
  if (c != null) toast(c, m);
}

String _loginMobile(Rec? s) => s == null ? '' : (s.s('parentMobile').isNotEmpty ? s.s('parentMobile') : s.s('contact'));

/// Light red = documents still missing 30 days after admission, orange = documents pending, green = verified.
int studentRecordAlert(Rec r) {
  if (r.s('status') != 'Active') return 0;
  if (r.s('docsComplete') == 'Yes') return 1;
  final j = r.s('joined');
  if (j.isNotEmpty && daysTo(j) < -30) return 3;
  return 2;
}

int attsumAlert(Rec r) {
  final p = double.tryParse(r.s('pct'));
  if (p == null) return 0;
  return p < 75 ? 3 : (p < 80 ? 2 : 1);
}

Future<Map<String, dynamic>?> studentBefore(Map<String, dynamic> data, Rec? existing) async {
  data['parentMobile'] = normMobile('${data['parentMobile'] ?? ''}');
  data['contact'] = normMobile('${data['contact'] ?? ''}');
  data['mobile'] = data['parentMobile'].toString().isNotEmpty ? data['parentMobile'] : data['contact'];
  if ('${data['studentNo'] ?? ''}'.isEmpty) {
    final n = (await Store.list(tStudent)).length + 1;
    data['studentNo'] = 'S-${n.toString().padLeft(4, '0')}';
  }
  if ('${data['joined'] ?? ''}'.isEmpty) data['joined'] = dateStr(today());
  return data;
}

Future<Map<String, dynamic>?> academicBefore(Map<String, dynamic> data, Rec? existing) async {
  final s = await Store.get('${data['studentId'] ?? ''}');
  data['mobile'] = _loginMobile(s);
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = s?.s('unitId') ?? '';
  final got = double.tryParse('${data['totalMarks'] ?? ''}');
  final max = double.tryParse('${data['maxMarks'] ?? ''}');
  if (got != null && max != null && max > 0) {
    if (got > max) {
      _say('Marks obtained are more than the maximum marks.');
      return null;
    }
    data['percentage'] = double.parse((got * 100 / max).toStringAsFixed(1));
  }
  if (existing == null) {
    final dup = (await Store.list(tAcademic)).where((x) => x.s('studentId') == '${data['studentId']}' && x.s('year') == '${data['year']}');
    if (dup.isNotEmpty) {
      _say('This student already has a record for ${data['year']}. Edit that one.');
      return null;
    }
  }
  return data;
}

Future<Map<String, dynamic>?> attsumBefore(Map<String, dynamic> data, Rec? existing) async {
  final s = await Store.get('${data['studentId'] ?? ''}');
  data['mobile'] = _loginMobile(s);
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = s?.s('unitId') ?? '';
  final total = int.tryParse('${data['daysTotal'] ?? ''}') ?? 0;
  final pres = int.tryParse('${data['daysPresent'] ?? ''}') ?? 0;
  if (total <= 0 || pres < 0 || pres > total) {
    _say('Days present must be between 0 and the working days.');
    return null;
  }
  data['daysAbsent'] = total - pres;
  data['pct'] = double.parse((pres * 100 / total).toStringAsFixed(1));
  return data;
}

Future<Map<String, dynamic>?> incidentBefore(Map<String, dynamic> data, Rec? existing) async {
  final s = await Store.get('${data['studentId'] ?? ''}');
  data['mobile'] = _loginMobile(s);
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = s?.s('unitId') ?? '';
  if ('${data['date'] ?? ''}'.isEmpty) data['date'] = dateStr(today());
  return data;
}

Future<Map<String, dynamic>?> certificateBefore(Map<String, dynamic> data, Rec? existing) async {
  Rec? s = await Store.get('${data['studentId'] ?? ''}');
  if (s == null) {
    final me = normMobile(AppState.instance.mobile);
    for (final x in await Store.list(tStudent)) {
      if (normMobile(_loginMobile(x)) == me) s = x;
    }
  }
  if (s == null) {
    _say('Choose the student.');
    return null;
  }
  data['studentId'] = s.id;
  data['mobile'] = _loginMobile(s);
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = s.s('unitId');
  if ('${data['requestedOn'] ?? ''}'.isEmpty) data['requestedOn'] = dateStr(today());
  if ('${data['status']}' == 'Issued' && '${data['issueNo'] ?? ''}'.isEmpty) {
    final n = (await Store.list(tCertificate)).where((x) => x.s('issueNo').isNotEmpty).length + 1;
    data['issueNo'] = 'C-${today().year}-${n.toString().padLeft(4, '0')}';
    if ('${data['issuedOn'] ?? ''}'.isEmpty) data['issuedOn'] = dateStr(today());
  }
  return data;
}
