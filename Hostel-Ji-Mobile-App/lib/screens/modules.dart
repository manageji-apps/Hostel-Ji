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
      Module(Icons.badge_rounded, 'Residents', const Color(0xFF2EA66B), () => Perms.canRead(tResident), () => EntityListScreen(spec: specResident, prefill: {'status': 'Booked'})),
      Module(Icons.bed_rounded, 'Rooms and beds', const Color(0xFF2F6AE0), () => Perms.canRead(tRoom), () => EntityListScreen(spec: specRoom)),
      Module(Icons.payments_rounded, 'Rent and deposits', const Color(0xFFE5484D), () => Perms.canRead(tRent), () => EntityListScreen(spec: specRent, prefill: {'status': 'Due'})),
      Module(Icons.restaurant_rounded, 'Mess bills', const Color(0xFFF08A24), () => Perms.canRead(tMess), () => EntityListScreen(spec: specMess, prefill: {'status': 'Due'})),
      Module(Icons.directions_walk_rounded, 'Out-passes', const Color(0xFF8B6CF0), () => Perms.canRead(tOutpass), () => EntityListScreen(spec: specOutpass, prefill: {'outDate': dateStr(today()), 'status': 'Requested'})),
      Module(Icons.groups_rounded, 'Visitor log', const Color(0xFF2EA66B), () => Perms.canRead(tVisitor), () => EntityListScreen(spec: specVisitor)),
      Module(Icons.build_circle_rounded, 'Complaints', const Color(0xFFF0668F), () => Perms.canRead(tComplaint), () => EntityListScreen(spec: specComplaint, prefill: {'raisedOn': dateStr(today()), 'status': 'Open'})),
      Module(Icons.gavel_rounded, 'Discipline', const Color(0xFFE5484D), () => Perms.canRead(tDiscipline), () => EntityListScreen(spec: specDiscipline, prefill: {'date': dateStr(today())})),

      Module(Icons.apartment_rounded, 'Hostels', const Color(0xFF8B6CF0), () => Perms.canRead(tUnit), () => EntityListScreen(spec: specUnit)),
      Module(Icons.notifications_active_rounded, 'Alerts', accentViolet, () => true, () => const NotificationsScreen()),
      Module(Icons.insights_rounded, 'Reports', accentSky, () => Perms.reports, () => const ReportsScreen()),
      Module(Icons.manage_accounts_rounded, 'Users', accentViolet, () => AppState.instance.isAdmin, () => const UsersScreen()),
      Module(Icons.how_to_reg_rounded, 'Approvals', accentPink, () => AppState.instance.isAdmin, () => const UsersScreen(), badge: true),
      Module(Icons.backup_rounded, 'Backup', accentGreen, () => true, () => const BackupScreen()),
    ];

List<Module> visibleModules() => [for (final m in allModules()) if (m.visible()) m];

/// "+" shortcuts. Only what this person's roles may add.
List<(IconData, String, Color, Widget Function())> quickAddItems() => [
      if (Perms.canWrite(tResident)) (Icons.badge_rounded, 'New booking', const Color(0xFF2EA66B), () => EntityEditScreen(spec: specResident, prefill: {'status': 'Booked'})),
      if (Perms.canWrite(tRent)) (Icons.payments_rounded, 'Add rent / fee', const Color(0xFFE5484D), () => EntityEditScreen(spec: specRent, prefill: {'status': 'Due'})),
      if (Perms.canWrite(tOutpass)) (Icons.directions_walk_rounded, 'Out-pass', const Color(0xFF8B6CF0), () => EntityEditScreen(spec: specOutpass, prefill: {'outDate': dateStr(today()), 'status': 'Requested'})),
      if (Perms.canWrite(tComplaint)) (Icons.build_circle_rounded, 'Log a complaint', const Color(0xFFF0668F), () => EntityEditScreen(spec: specComplaint, prefill: {'raisedOn': dateStr(today()), 'status': 'Open'})),
      if (Perms.canWrite(tVisitor)) (Icons.groups_rounded, 'Visitor in', const Color(0xFF2EA66B), () => EntityEditScreen(spec: specVisitor)),

    ];
