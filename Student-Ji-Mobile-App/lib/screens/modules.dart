import 'package:flutter/material.dart';

import '../core/app_state.dart';
import '../core/perms.dart';
import '../core/store.dart';
import '../core/util.dart';
import '../ui.dart';
import 'forms.dart';
import 'notifications_screen.dart';
import 'reports_screen.dart';
import 'users_screen.dart';
import 'backup_screen.dart';


/// One module of the app (a tile on the phone dashboard, an entry in the Windows sidebar).
class Module {
  final IconData icon;
  final String label;
  final Color color;
  final bool Function() visible;
  final Widget Function() build;
  final bool badge; // pending-approval badge
  const Module(this.icon, this.label, this.color, this.visible, this.build, {this.badge = false});
}

List<Module> allModules() => [
      Module(Icons.badge_rounded, 'Students', const Color(0xFF2F6AE0), () => Perms.canRead(tStudent), () => EntityListScreen(spec: specStudent)),
      Module(Icons.school_rounded, 'Academic records', const Color(0xFF8B6CF0), () => Perms.canRead(tAcademic), () => EntityListScreen(spec: specAcademic)),
      Module(Icons.fact_check_rounded, 'Attendance summary', const Color(0xFF2EA66B), () => Perms.canRead(tAttsum), () => EntityListScreen(spec: specAttsum)),
      Module(Icons.report_problem_rounded, 'Discipline and health', const Color(0xFFF08A24), () => Perms.canRead(tIncident), () => EntityListScreen(spec: specIncident, prefill: {'date': dateStr(today())})),
      Module(Icons.workspace_premium_rounded, 'Certificates', const Color(0xFFF0668F), () => Perms.canRead(tCertificate), () => EntityListScreen(spec: specCertificate, prefill: {'requestedOn': dateStr(today()), 'status': 'Requested'})),

      Module(Icons.apartment_rounded, 'Campuses', const Color(0xFF8B6CF0), () => Perms.canRead(tUnit), () => EntityListScreen(spec: specUnit)),
      Module(Icons.notifications_active_rounded, 'Alerts', accentViolet, () => true, () => const NotificationsScreen()),
      Module(Icons.insights_rounded, 'Reports', accentSky, () => Perms.reports, () => const ReportsScreen()),
      Module(Icons.manage_accounts_rounded, 'Users', accentViolet, () => AppState.instance.isAdmin, () => const UsersScreen()),
      Module(Icons.how_to_reg_rounded, 'Approvals', accentPink, () => AppState.instance.isAdmin, () => const UsersScreen(), badge: true),
      Module(Icons.backup_rounded, 'Backup', accentGreen, () => true, () => const BackupScreen()),
    ];

List<Module> visibleModules() => [for (final m in allModules()) if (m.visible()) m];

/// "+" shortcuts. Only what this person's roles may add.
List<(IconData, String, Color, Widget Function())> quickAddItems() => [
      if (Perms.canWrite(tStudent)) (Icons.badge_rounded, 'Add a student', const Color(0xFF2F6AE0), () => EntityEditScreen(spec: specStudent)),
      if (Perms.canWrite(tAcademic)) (Icons.school_rounded, 'Add academic record', const Color(0xFF8B6CF0), () => EntityEditScreen(spec: specAcademic)),
      if (Perms.canWrite(tAttsum)) (Icons.fact_check_rounded, 'Add attendance summary', const Color(0xFF2EA66B), () => EntityEditScreen(spec: specAttsum)),
      if (Perms.canWrite(tIncident)) (Icons.report_problem_rounded, 'Record an incident', const Color(0xFFF08A24), () => EntityEditScreen(spec: specIncident, prefill: {'date': dateStr(today())})),
      if (Perms.canWrite(tCertificate)) (Icons.workspace_premium_rounded, 'Certificate request', const Color(0xFFF0668F), () => EntityEditScreen(spec: specCertificate, prefill: {'requestedOn': dateStr(today()), 'status': 'Requested'})),

    ];
