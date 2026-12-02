import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:student_ji/core/app_state.dart';
import 'package:student_ji/core/db.dart';
import 'package:student_ji/core/report_data.dart';
import 'package:student_ji/core/store.dart';
import 'package:student_ji/core/util.dart';
import 'package:student_ji/screens/dashboard.dart';
import 'package:student_ji/screens/forms.dart';
import 'package:student_ji/screens/notifications_screen.dart';
import 'package:student_ji/screens/reports_screen.dart';
import 'package:student_ji/ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final ids = <String, String>{};
final samples = <String, Map<String, dynamic>>{
    tStudent: {"name": "Arjun Menon", "studentNo": "S-0001", "className": "Class 8", "year": "2026-27", "guardian": "Mr Menon", "parentMobile": "9666666661", "docsComplete": "Yes", "status": "Active"},
    tAcademic: {"studentName": "Arjun Menon", "year": "2026-27", "className": "Class 8", "totalMarks": 450, "maxMarks": 600, "percentage": 75, "grade": "B+", "promotion": "Pending"},
    tAttsum: {"studentName": "Arjun Menon", "period": "Oct 2026", "daysTotal": 24, "daysPresent": 22, "daysAbsent": 2, "pct": 92},
    tIncident: {"studentName": "Arjun Menon", "date": "2026-11-12", "kind": "Discipline", "severity": "Low", "incident": "Late to class twice", "action": "Spoke to parent"},
    tCertificate: {"no": "CRT-2026-0001", "studentName": "Arjun Menon", "kind": "Bonafide", "requestedOn": "2026-11-20", "status": "Requested"},
};

Future<void> show(WidgetTester t, Widget w, {Size size = const Size(420, 900)}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  await t.runAsync(() async {
    await t.pumpWidget(MaterialApp(theme: buildTheme(Brightness.light), builder: (c, child) => SkyBackground(child: child!), home: KeyedSubtree(key: UniqueKey(), child: w)));
    for (var i = 0; i < 3; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await t.pump(const Duration(milliseconds: 100));
    }
  });
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    final dir = await Directory.systemTemp.createTemp('ji_test');
    await databaseFactory.setDatabasesPath(dir.path);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (call) async => dir.path);
    final a = AppState.instance;
    a.session = {'mobile': '9000000001', 'name': 'Admin One', 'role': 'admin', 'status': 'approved', 'orgId': 'org1', 'local': true};
    a.org = {'id': 'org1', 'name': 'Grace Org', 'code': 'ABCDEFGH'};
    final u = await Store.save(tUnit, data: {'name': 'Main branch'});
    ids[tUnit] = u.id;
    for (final e in samples.entries) {
      final d = {...e.value};
      if (specs[e.key]!.field('unitId') != null) d['unitId'] = u.id;
      ids[e.key] = (await Store.save(e.key, data: d)).id;
    }
  });

  testWidgets('dashboard on a phone and on a wide window', (t) async {
    await show(t, Scaffold(body: DashboardBody(open: (_) {})));
    expect(find.text('At a Glance'), findsOneWidget);
    await show(t, Scaffold(body: DashboardBody(open: (_) {}, showTools: false)), size: const Size(1280, 800));
    expect(find.text('At a Glance'), findsOneWidget);
  });

  testWidgets('every list, detail and form renders', (t) async {
    for (final spec in specs.values) {
      await show(t, EntityListScreen(spec: spec));
      expect(find.byType(RecordRow), findsWidgets, reason: spec.plural);
      await show(t, EntityDetailScreen(id: ids[spec.type]!, spec: spec));
      expect(find.text(spec.title), findsWidgets, reason: spec.title);
      await show(t, EntityEditScreen(spec: spec, id: ids[spec.type]));
      expect(find.byType(TextFormField), findsWidgets, reason: spec.title);
    }
  });

  testWidgets('alerts and reports', (t) async {
    await show(t, const NotificationsScreen());
    await show(t, const ReportsScreen());
    for (final n in reportNames) {
      final r = await t.runAsync(() => buildReport(n, DateRange(DateTime(2000), DateTime(2100))));
      expect(r!.headers, isNotEmpty, reason: n);
    }
  });

  test('student: percentage, attendance summary and record alert', () async {
    final a = await academicBefore({'studentId': 'none-1', 'year': '2031-32', 'totalMarks': 450, 'maxMarks': 600}, null);
    expect(a!['percentage'], 75);
    expect(await academicBefore({'studentId': 'none-1', 'year': '2031-32', 'totalMarks': 700, 'maxMarks': 600}, null), isNull);
    final s = await attsumBefore({'studentId': '', 'daysTotal': 20, 'daysPresent': 15}, null);
    expect(s!['pct'], 75);
    expect(s['daysAbsent'], 5);
    expect(await attsumBefore({'studentId': '', 'daysTotal': 20, 'daysPresent': 25}, null), isNull);
    final old = Rec(id: 'x', orgId: '', type: tStudent, data: {'status': 'Active', 'docsComplete': 'No', 'joined': dateStr(today().subtract(const Duration(days: 45)))}, updatedAt: '');
    expect(studentRecordAlert(old), 3);
    final fresh = Rec(id: 'y', orgId: '', type: tStudent, data: {'status': 'Active', 'docsComplete': 'No', 'joined': dateStr(today())}, updatedAt: '');
    expect(studentRecordAlert(fresh), 2);
  });
}
