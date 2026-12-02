import 'package:flutter/material.dart';

import 'app_state.dart';
import 'db.dart';
import 'perms.dart';
import 'store.dart';
import 'util.dart';
import '../widgets.dart';

// ====================================================================== record types
const tUnit = 'unit'; // branch / department: the scope a person is assigned to
const tRoom = 'room';
const tResident = 'resident';
const tRent = 'rent';
const tMess = 'mess';
const tOutpass = 'outpass';
const tVisitor = 'visitor';
const tComplaint = 'complaint';
const tDiscipline = 'discipline';
const tAudit = 'audit';
const tSettings = 'settings';
const entityTypes = {tUnit, tRoom, tResident, tRent, tMess, tOutpass, tVisitor, tComplaint, tDiscipline, tAudit, tSettings};
/// Types where the newest write simply wins (no conflict dialog).
const lastWriterWinsTypes = {tAudit, tSettings};
/// Types that must reach a new device before the records that refer to them.
const syncFirstTypes = {tUnit, tRoom, tResident};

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
const roomTypes = ['Single', 'Double', 'Triple', 'Dormitory'];
const roomStatuses = ['Available', 'Full', 'Maintenance'];
const resStatuses = ['Booked', 'Resident', 'Checked out', 'Cancelled'];
const rentStatuses = ['Due', 'Paid', 'Waived'];
const rentKinds = ['Monthly rent', 'Deposit', 'Admission fee', 'Other'];
const modes = ['Cash', 'UPI', 'Bank transfer', 'Card', 'Other'];
const passStatuses = ['Requested', 'Approved', 'Out', 'Returned', 'Rejected'];
const complaintStatuses = ['Open', 'Assigned', 'Resolved', 'Closed'];
const incidentKinds = ['Rule violation', 'Damage', 'Noise', 'Other'];

final specUnit = Spec(
  type: tUnit, title: 'Hostel', plural: 'Hostels', icon: Icons.apartment_rounded, color: const Color(0xFF8B6CF0),
  fields: const [
    Fld('name', 'Name', FT.text, req: true),
    Fld('code', 'Code', FT.text),
    Fld('address', 'Address / location', FT.multiline),
    Fld('head', 'Head / in-charge', FT.text),
  ],
  titleOf: (r) => _s(r, 'name'), subtitleOf: (r) => _joinNonEmpty([_s(r, 'code'), _s(r, 'head')]),
);

final specRoom = Spec(
  type: tRoom, title: 'Room', plural: 'Rooms and beds', icon: Icons.bed_rounded, color: const Color(0xFF2F6AE0),
  fields: [
    Fld('block', 'Block', FT.text, req: true),
    Fld('floor', 'Floor', FT.text),
    Fld('roomNo', 'Room number', FT.text, req: true),
    Fld('type', 'Type', FT.choice, opts: roomTypes, def: 'Double'),
    Fld('beds', 'Beds', FT.number, req: true, def: '2'),
    Fld('rent', 'Monthly rent per bed', FT.money),
    Fld('status', 'Status', FT.choice, opts: roomStatuses, def: 'Available'),
    Fld('unitId', 'Hostel', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('block'), r.s('roomNo')], ' - '),
  subtitleOf: (r) => _joinNonEmpty([r.s('type'), '${r.s('occupied').isEmpty ? '0' : r.s('occupied')} of ${r.s('beds')} beds', money(num_(r, 'rent')), r.s('status')]),
  statusKey: 'status',
  alert: (r) => r.s('status') == 'Maintenance' ? 2 : (r.s('status') == 'Full' ? 0 : 1),
  beforeSave: roomBefore,
  children: [ChildDef(tResident, 'roomId', 'Residents'), ChildDef(tComplaint, 'roomId', 'Complaints')],
);

final specResident = Spec(
  type: tResident, title: 'Resident', plural: 'Residents and bookings', icon: Icons.badge_rounded, color: const Color(0xFF2EA66B),
  fields: [
    Fld('name', 'Name', FT.text, req: true),
    Fld('mobile', 'Resident mobile (logs in with this)', FT.phone, req: true),
    Fld('guardian', 'Guardian', FT.text),
    Fld('guardianMobile', 'Guardian mobile', FT.phone),
    Fld('idProof', 'ID proof', FT.text),
    Fld('roomId', 'Room', FT.ref, ref: tRoom),
    Fld('checkIn', 'Check-in date', FT.date),
    Fld('checkOut', 'Check-out date', FT.date),
    Fld('deposit', 'Deposit', FT.money),
    Fld('status', 'Status', FT.choice, opts: resStatuses, def: 'Booked'),
    Fld('unitId', 'Hostel', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => r.s('name'),
  subtitleOf: (r) => _joinNonEmpty([r.s('roomName'), r.s('mobile'), r.s('checkOut').isEmpty ? '' : 'leaves ' + fmtDate(r.s('checkOut')), r.s('status')]),
  statusKey: 'status',
  alert: (r) => residentAlert(r),
  beforeSave: residentBefore,
  afterSave: residentAfter,
  actions: [
      RecAction('Check in', Icons.login_rounded, (r) => r.s('status') == 'Booked', (r) => {'status': 'Resident', 'checkIn': dateStr(today())}, roles: {'org_admin', 'warden'}, confirm: 'Check this person in today?', ),
      RecAction('Check out', Icons.logout_rounded, (r) => r.s('status') == 'Resident', (r) => {'status': 'Checked out', 'checkOut': dateStr(today())}, roles: {'org_admin', 'warden'}, confirm: 'Check this resident out today? The bed becomes free.', ),
    ],
  children: [ChildDef(tRent, 'residentId', 'Rent and fees'), ChildDef(tOutpass, 'residentId', 'Out-passes'), ChildDef(tDiscipline, 'residentId', 'Discipline'), ChildDef(tMess, 'residentId', 'Mess bills')],
);

final specRent = Spec(
  type: tRent, title: 'Rent / fee', plural: 'Rent and deposits', icon: Icons.payments_rounded, color: const Color(0xFFE5484D),
  fields: [
    Fld('residentId', 'Resident', FT.ref, ref: tResident, req: true),
    Fld('kind', 'Type', FT.choice, opts: rentKinds, def: 'Monthly rent'),
    Fld('month', 'For month', FT.text),
    Fld('amount', 'Amount', FT.money, req: true),
    Fld('dueDate', 'Due date', FT.date, req: true),
    Fld('paidOn', 'Paid on', FT.date),
    Fld('mode', 'Payment mode', FT.choice, opts: modes),
    Fld('status', 'Status', FT.choice, opts: rentStatuses, def: 'Due'),
    Fld('notes', 'Notes', FT.text),
    Fld('unitId', 'Hostel', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('no'), r.s('residentName')], ' - '),
  subtitleOf: (r) => _joinNonEmpty([r.s('kind'), r.s('month'), money(num_(r, 'amount')), r.s('status') == 'Paid' ? 'paid ${fmtDate(r.s('paidOn'))}' : 'due ${fmtDate(r.s('dueDate'))}']),
  statusKey: 'status',
  numberPrefix: 'HST',
  dateKey: 'dueDate',
  descending: true,
  alert: (r) => rentAlert(r),
  beforeSave: rentBefore,
  actions: [
      RecAction('Collect', Icons.paid_rounded, (r) => r.s('status') == 'Due', (r) => {'status': 'Paid', 'paidOn': dateStr(today())}, roles: {'org_admin', 'warden', 'accountant'}, confirm: 'Record this amount as received today?', ),
      RecAction('Waive', Icons.money_off_rounded, (r) => r.s('status') == 'Due', (r) => {'status': 'Waived'}, roles: {'org_admin', 'warden'}, confirm: 'Waive this amount?', ),
    ],
);

final specMess = Spec(
  type: tMess, title: 'Mess bill', plural: 'Mess bills', icon: Icons.restaurant_rounded, color: const Color(0xFFF08A24),
  fields: [
    Fld('residentId', 'Resident', FT.ref, ref: tResident, req: true),
    Fld('month', 'Month', FT.text, req: true),
    Fld('mealDays', 'Meal days', FT.number, req: true),
    Fld('ratePerDay', 'Rate per day', FT.money, req: true),
    Fld('extras', 'Extras', FT.money),
    Fld('amount', 'Bill amount', FT.money, hint: 'Worked out for you'),
    Fld('status', 'Status', FT.choice, opts: rentStatuses, def: 'Due'),
    Fld('paidOn', 'Paid on', FT.date),
    Fld('unitId', 'Hostel', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('residentName'), r.s('month')], ' - '),
  subtitleOf: (r) => _joinNonEmpty(['${r.s('mealDays')} days', money(num_(r, 'amount')), r.s('status')]),
  statusKey: 'status',
  alert: (r) => r.s('status') == 'Paid' ? 1 : (r.s('status') == 'Due' ? 2 : 0),
  beforeSave: messBefore,
  actions: [
      RecAction('Collect', Icons.paid_rounded, (r) => r.s('status') == 'Due', (r) => {'status': 'Paid', 'paidOn': dateStr(today())}, roles: {'org_admin', 'warden', 'accountant'}, confirm: 'Record this bill as paid today?', ),
    ],
);

final specOutpass = Spec(
  type: tOutpass, title: 'Out-pass', plural: 'Out-passes and leave', icon: Icons.directions_walk_rounded, color: const Color(0xFF8B6CF0),
  fields: [
    Fld('residentId', 'Resident', FT.ref, ref: tResident, hint: 'Residents: leave empty, it is filled for you'),
    Fld('reason', 'Reason / destination', FT.text, req: true),
    Fld('outDate', 'Going out on', FT.date, req: true),
    Fld('outTime', 'Out time', FT.text),
    Fld('expectedBack', 'Expected back (date)', FT.date, req: true),
    Fld('backTime', 'Returned at', FT.text),
    Fld('returnedOn', 'Returned on', FT.date),
    Fld('status', 'Status', FT.choice, opts: passStatuses, def: 'Requested'),
    Fld('unitId', 'Hostel', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => r.s('residentName'),
  subtitleOf: (r) => _joinNonEmpty([r.s('reason'), 'back ' + fmtDate(r.s('expectedBack')), r.s('status')]),
  statusKey: 'status',
  dateKey: 'outDate',
  descending: true,
  alert: (r) => passAlert(r),
  beforeSave: passBefore,
  actions: [
      RecAction('Approve', Icons.thumb_up_alt_outlined, (r) => r.s('status') == 'Requested', (r) => {'status': 'Approved'}, roles: {'org_admin', 'warden'}, ),
      RecAction('Reject', Icons.thumb_down_alt_outlined, (r) => r.s('status') == 'Requested', (r) => {'status': 'Rejected'}, roles: {'org_admin', 'warden'}, confirm: 'Reject this out-pass?', ),
      RecAction('Went out', Icons.logout_rounded, (r) => r.s('status') == 'Approved', (r) => {'status': 'Out'}, roles: {'org_admin', 'warden', 'security'}, ),
      RecAction('Returned', Icons.login_rounded, (r) => r.s('status') == 'Out', (r) => {'status': 'Returned', 'returnedOn': dateStr(today())}, roles: {'org_admin', 'warden', 'security'}, ),
    ],
);

final specVisitor = Spec(
  type: tVisitor, title: 'Visitor', plural: 'Visitor log', icon: Icons.groups_rounded, color: const Color(0xFF2EA66B),
  fields: [
    Fld('name', 'Visitor name', FT.text, req: true),
    Fld('residentId', 'Visiting', FT.ref, ref: tResident),
    Fld('relation', 'Relation', FT.text),
    Fld('inTime', 'In (filled for you)', FT.text),
    Fld('outTime', 'Out (filled when checked out)', FT.text),
    Fld('idShown', 'ID checked', FT.text),
    Fld('unitId', 'Hostel', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => r.s('name'),
  subtitleOf: (r) => _joinNonEmpty([r.s('residentName') .isEmpty ? '' : 'for ' + r.s('residentName'), r.s('relation'), r.s('outTime').isEmpty ? 'inside' : 'left']),
  dateKey: 'inTime',
  descending: true,
  alert: (r) => r.s('outTime').isEmpty ? 2 : 1,
  beforeSave: visitorBefore,
  alertRecent: 2,
  actions: [
      RecAction('Check out', Icons.logout_rounded, (r) => r.s('outTime').isEmpty, (r) => {'outTime': nowIso()}, roles: {'org_admin', 'warden', 'security'}, ),
    ],
);

final specComplaint = Spec(
  type: tComplaint, title: 'Complaint', plural: 'Complaints and maintenance', icon: Icons.build_circle_rounded, color: const Color(0xFFF0668F),
  fields: [
    Fld('title', 'Complaint', FT.text, req: true),
    Fld('roomId', 'Room', FT.ref, ref: tRoom),
    Fld('residentId', 'Resident', FT.ref, ref: tResident, hint: 'Residents: leave empty, it is filled for you'),
    Fld('details', 'Details', FT.multiline),
    Fld('raisedOn', 'Raised on', FT.date),
    Fld('assignedTo', 'Assigned to', FT.text),
    Fld('status', 'Status', FT.choice, opts: complaintStatuses, def: 'Open'),
    Fld('resolvedOn', 'Resolved on', FT.date),
    Fld('unitId', 'Hostel', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => r.s('title'),
  subtitleOf: (r) => _joinNonEmpty([r.s('roomName'), r.s('assignedTo'), r.s('status')]),
  statusKey: 'status',
  dateKey: 'raisedOn',
  descending: true,
  alert: (r) => r.s('status') == 'Resolved' || r.s('status') == 'Closed' ? 1 : (r.s('raisedOn').isNotEmpty && daysTo(r.s('raisedOn')) < -3 ? 3 : 2),
  beforeSave: complaintBefore,
  actions: [
      RecAction('Assign', Icons.person_add_alt_1_rounded, (r) => r.s('status') == 'Open', (r) => {'status': 'Assigned'}, roles: {'org_admin', 'warden'}, ),
      RecAction('Resolve', Icons.task_alt, (r) => r.s('status') == 'Open' || r.s('status') == 'Assigned', (r) => {'status': 'Resolved', 'resolvedOn': dateStr(today())}, roles: {'org_admin', 'warden'}, confirm: 'Mark as resolved?', ),
    ],
);

final specDiscipline = Spec(
  type: tDiscipline, title: 'Discipline record', plural: 'Discipline', icon: Icons.gavel_rounded, color: const Color(0xFFE5484D),
  fields: [
    Fld('residentId', 'Resident', FT.ref, ref: tResident, req: true),
    Fld('date', 'Date', FT.date, req: true),
    Fld('kind', 'Type', FT.choice, opts: incidentKinds, def: 'Rule violation'),
    Fld('incident', 'Incident', FT.multiline, req: true),
    Fld('action', 'Action taken', FT.multiline),
    Fld('unitId', 'Hostel', FT.ref, ref: tUnit),
  ],
  titleOf: (r) => _joinNonEmpty([r.s('residentName'), r.s('kind')], ' - '),
  subtitleOf: (r) => _joinNonEmpty([fmtDate(r.s('date')), r.s('incident')]),
  dateKey: 'date',
  descending: true,
  alert: (r) => 0,
  beforeSave: disciplineBefore,
);

final Map<String, Spec> specs = {
  tUnit: specUnit,
  tRoom: specRoom,
  tResident: specResident,
  tRent: specRent,
  tMess: specMess,
  tOutpass: specOutpass,
  tVisitor: specVisitor,
  tComplaint: specComplaint,
  tDiscipline: specDiscipline,
};

/// Choices a person may pick (approvals can only be given by the right roles; the spreadsheet script refuses them from anyone else).
List<String> domainOptions(Spec spec, Fld f, Map<String, dynamic> v) {
  if (spec.type == tRent && f.key == 'status' && !Perms.hasAny({'org_admin', 'warden'})) return [for (final o in f.opts) if (o != 'Waived') o];
  if (spec.type == tRent && f.key == 'status' && !Perms.hasAny({'org_admin', 'warden', 'accountant'})) return [for (final o in f.opts) if (o != 'Paid') o];
  if (spec.type == tOutpass && f.key == 'status' && !Perms.hasAny({'org_admin', 'warden'})) return [for (final o in f.opts) if (o != 'Approved') o];
  if (spec.type == tOutpass && f.key == 'status' && !Perms.hasAny({'org_admin', 'warden', 'security'})) return [for (final o in f.opts) if (o != 'Out') o];
  if (spec.type == tOutpass && f.key == 'status' && !Perms.hasAny({'org_admin', 'warden', 'security'})) return [for (final o in f.opts) if (o != 'Returned') o];
  if (spec.type == tComplaint && f.key == 'status' && !Perms.hasAny({'org_admin', 'warden'})) return [for (final o in f.opts) if (o != 'Resolved') o];
  return f.opts;
}

/// Called when a field changes in a form (dependent choices).
void domainOnChange(Spec spec, String key, Map<String, dynamic> v) {
}


// ====================================================================== hostel rules
void _say(String m) {
  final c = navKey.currentContext;
  if (c != null) toast(c, m);
}

String _resMobile(Rec? r) => r == null ? '' : (r.s('mobile').isNotEmpty ? r.s('mobile') : r.s('guardianMobile'));

Future<Rec?> _me() async {
  final me = normMobile(AppState.instance.mobile);
  for (final x in await Store.list(tResident)) {
    if (normMobile(x.s('mobile')) == me) return x;
  }
  return null;
}

/// Light red = booking or stay ended and not checked out / leaving date passed, orange = leaving within 7 days.
int residentAlert(Rec r) {
  if (r.s('status') == 'Resident' && r.s('checkOut').isNotEmpty) return dateAlert(r.s('checkOut'), 7);
  if (r.s('status') == 'Booked' && r.s('checkIn').isNotEmpty && daysTo(r.s('checkIn')) < 0) return 3;
  return r.s('status') == 'Resident' ? 1 : 0;
}

int rentAlert(Rec r) {
  final s = r.s('status');
  if (s == 'Paid') return 1;
  if (s == 'Waived') return 0;
  return dateAlert(r.s('dueDate'), 7);
}

/// Light red = not back by the expected date, orange = out and due back within 1 day.
int passAlert(Rec r) {
  final s = r.s('status');
  if (s == 'Out') return r.s('expectedBack').isNotEmpty && daysTo(r.s('expectedBack')) < 0 ? 3 : (daysTo(r.s('expectedBack')) <= 1 ? 2 : 1);
  if (s == 'Requested') return 2;
  if (s == 'Approved') return 1;
  return 0;
}

Future<Map<String, dynamic>?> roomBefore(Map<String, dynamic> data, Rec? existing) async {
  final beds = int.tryParse('${data['beds'] ?? ''}') ?? 0;
  if (beds < 1) {
    _say('A room needs at least 1 bed.');
    return null;
  }
  final occ = existing == null ? 0 : (await Store.list(tResident)).where((x) => x.s('roomId') == existing.id && (x.s('status') == 'Booked' || x.s('status') == 'Resident')).length;
  if (beds < occ) {
    _say('$occ people are in this room. Beds cannot be fewer than that.');
    return null;
  }
  data['occupied'] = occ;
  if ('${data['status']}' != 'Maintenance') data['status'] = occ >= beds ? 'Full' : 'Available';
  return data;
}

Future<Map<String, dynamic>?> residentBefore(Map<String, dynamic> data, Rec? existing) async {
  data['mobile'] = normMobile('${data['mobile'] ?? ''}');
  data['guardianMobile'] = normMobile('${data['guardianMobile'] ?? ''}');
  final room = await Store.get('${data['roomId'] ?? ''}');
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = room?.s('unitId') ?? '';
  final active = '${data['status']}' == 'Booked' || '${data['status']}' == 'Resident';
  if (room != null && active) {
    if (room.s('status') == 'Maintenance') {
      _say('Room ${room.s('roomNo')} is under maintenance.');
      return null;
    }
    final beds = int.tryParse(room.s('beds')) ?? 0;
    final others = (await Store.list(tResident)).where((x) => x.s('roomId') == room.id && x.id != existing?.id && (x.s('status') == 'Booked' || x.s('status') == 'Resident')).length;
    if (others >= beds) {
      _say('Room ${room.s('roomNo')} has no free bed.');
      return null;
    }
  }
  final ci = '${data['checkIn'] ?? ''}', co = '${data['checkOut'] ?? ''}';
  if (ci.isNotEmpty && co.isNotEmpty && co.compareTo(ci) < 0) {
    _say('Check-out is before check-in.');
    return null;
  }
  if ('${data['status']}' == 'Resident' && ci.isEmpty) data['checkIn'] = dateStr(today());
  return data;
}

/// Keeps beds occupied / room status in step with the residents.
Future<void> residentAfter(Rec r) async {
  final rooms = <String>{r.s('roomId')};
  for (final id in rooms) {
    final room = await Store.get(id);
    if (room == null) continue;
    final occ = (await Store.list(tResident)).where((x) => x.s('roomId') == room.id && (x.s('status') == 'Booked' || x.s('status') == 'Resident')).length;
    final beds = int.tryParse(room.s('beds')) ?? 0;
    final st = room.s('status') == 'Maintenance' ? 'Maintenance' : (occ >= beds ? 'Full' : 'Available');
    if (room.s('occupied') != '$occ' || room.s('status') != st) await Store.save(tRoom, id: room.id, data: {...room.data, 'occupied': occ, 'status': st}, audit: false);
  }
}

Future<Map<String, dynamic>?> rentBefore(Map<String, dynamic> data, Rec? existing) async {
  final s = await Store.get('${data['residentId'] ?? ''}');
  data['mobile'] = _resMobile(s);
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = s?.s('unitId') ?? '';
  if ((double.tryParse('${data['amount'] ?? ''}') ?? 0) <= 0) {
    _say('Enter the amount.');
    return null;
  }
  if ('${data['status']}' == 'Paid' && '${data['paidOn'] ?? ''}'.isEmpty) data['paidOn'] = dateStr(today());
  return data;
}

Future<Map<String, dynamic>?> messBefore(Map<String, dynamic> data, Rec? existing) async {
  final s = await Store.get('${data['residentId'] ?? ''}');
  data['mobile'] = _resMobile(s);
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = s?.s('unitId') ?? '';
  final days = double.tryParse('${data['mealDays'] ?? ''}') ?? 0;
  final rate = double.tryParse('${data['ratePerDay'] ?? ''}') ?? 0;
  final extra = double.tryParse('${data['extras'] ?? ''}') ?? 0;
  data['amount'] = double.parse((days * rate + extra).toStringAsFixed(2));
  if ('${data['status']}' == 'Paid' && '${data['paidOn'] ?? ''}'.isEmpty) data['paidOn'] = dateStr(today());
  return data;
}

Future<Map<String, dynamic>?> passBefore(Map<String, dynamic> data, Rec? existing) async {
  Rec? s = await Store.get('${data['residentId'] ?? ''}');
  s ??= await _me();
  if (s == null) {
    _say('Choose the resident.');
    return null;
  }
  data['residentId'] = s.id;
  data['mobile'] = _resMobile(s);
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = s.s('unitId');
  if ('${data['expectedBack']}'.compareTo('${data['outDate']}') < 0) {
    _say('Expected return is before the going-out date.');
    return null;
  }
  return data;
}

Future<Map<String, dynamic>?> visitorBefore(Map<String, dynamic> data, Rec? existing) async {
  if ('${data['inTime'] ?? ''}'.isEmpty) data['inTime'] = nowIso();
  final s = await Store.get('${data['residentId'] ?? ''}');
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = s?.s('unitId') ?? '';
  return data;
}

Future<Map<String, dynamic>?> complaintBefore(Map<String, dynamic> data, Rec? existing) async {
  Rec? s = await Store.get('${data['residentId'] ?? ''}');
  s ??= await _me();
  data['residentId'] = s?.id ?? '';
  data['mobile'] = existing?.s('mobile').isNotEmpty == true ? existing!.s('mobile') : (s == null ? normMobile(AppState.instance.mobile) : _resMobile(s));
  final room = await Store.get('${data['roomId'] ?? ''}');
  if ('${data['roomId'] ?? ''}'.isEmpty && s != null && s.s('roomId').isNotEmpty) data['roomId'] = s.s('roomId');
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = room?.s('unitId') ?? s?.s('unitId') ?? '';
  if ('${data['raisedOn'] ?? ''}'.isEmpty) data['raisedOn'] = dateStr(today());
  if ('${data['status']}' == 'Resolved' && '${data['resolvedOn'] ?? ''}'.isEmpty) data['resolvedOn'] = dateStr(today());
  return data;
}

Future<Map<String, dynamic>?> disciplineBefore(Map<String, dynamic> data, Rec? existing) async {
  final s = await Store.get('${data['residentId'] ?? ''}');
  if ('${data['unitId'] ?? ''}'.isEmpty) data['unitId'] = s?.s('unitId') ?? '';
  return data;
}
