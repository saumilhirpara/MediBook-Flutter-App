import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home.dart';

class _DocHeader extends StatelessWidget {
  final Doctor d;
  const _DocHeader(this.d);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14), decoration: cardDeco(),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          DocAvatar(d.image, w: 70, h: 72),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(d.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
            const SizedBox(height: 3),
            Text(d.specialty, style: const TextStyle(color: AppColors.grey, fontSize: 12)),
            const SizedBox(height: 10),
            Row(children: [Stars(d.rating), const Spacer(), Text(d.fee, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500, fontSize: 13))]),
          ])),
          FavIcon(d),
        ]),
      );
}

/// Figma "Doctor appointment" (step 1): who the appointment is for.
class AppointmentFormScreen extends StatefulWidget {
  final Doctor doctor;
  const AppointmentFormScreen({super.key, required this.doctor});
  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final _f = GlobalKey<FormState>();
  final _name = TextEditingController(), _phone = TextEditingController();
  final _patients = <(String, String)>[('My Self', 'assets/img/p9.jpg'), ('My child', 'assets/img/p10.jpg')];
  int _sel = 0;

  void _add() {
    final c = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white, surfaceTintColor: Colors.white,
      title: const Text('Add patient'),
      content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: 'Relation (e.g. My Mother)')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () {
          if (c.text.trim().isNotEmpty) setState(() { _patients.add((c.text.trim(), 'assets/img/p3.jpg')); _sel = _patients.length - 1; });
          Navigator.pop(ctx);
        }, child: const Text('Add')),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: GradientBg(
          child: SafeArea(
            child: Form(
              key: _f,
              child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
                const TopBar(title: 'Appointment'),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _DocHeader(widget.doctor)),
                const Padding(padding: EdgeInsets.fromLTRB(20, 24, 20, 12), child: Text('Appointment For', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500))),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(children: [
                    TextFormField(key: const Key('patientName'), controller: _name, decoration: const InputDecoration(hintText: 'Patient name'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter patient name' : null),
                    const SizedBox(height: 14),
                    TextFormField(key: const Key('patientPhone'), controller: _phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(hintText: 'Contact Number'),
                        validator: (v) => (v == null || v.replaceAll(RegExp(r'\D'), '').length < 8) ? 'Enter a valid contact number' : null),
                  ]),
                ),
                const Padding(padding: EdgeInsets.fromLTRB(20, 24, 20, 12), child: Text('Who is this patient?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500))),
                SizedBox(
                  height: 124,
                  child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
                    GestureDetector(
                      onTap: _add,
                      child: Container(
                        width: 90, height: 100, margin: const EdgeInsets.only(right: 12, bottom: 24),
                        decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
                        child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.add, color: AppColors.primary, size: 32), Text('Add', style: TextStyle(color: AppColors.primary))]),
                      ),
                    ),
                    for (var i = 0; i < _patients.length; i++)
                      GestureDetector(
                        onTap: () => setState(() => _sel = i),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Column(children: [
                            Container(
                              width: 90, height: 100,
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: _sel == i ? AppColors.primary : Colors.transparent, width: 3)),
                              child: ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.asset(_patients[i].$2, fit: BoxFit.cover)),
                            ),
                            const SizedBox(height: 4),
                            Text(_patients[i].$1, style: TextStyle(fontSize: 12, color: _sel == i ? AppColors.primary : AppColors.grey)),
                          ]),
                        ),
                      ),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
                  child: ElevatedButton(
                    key: const Key('formNext'),
                    onPressed: () {
                      if (!_f.currentState!.validate()) return;
                      Navigator.push(context, MaterialPageRoute(builder: (_) => CalendarScreen(
                        doctor: widget.doctor, patient: _name.text.trim(), contact: _phone.text.trim(), patientType: _patients[_sel].$1)));
                    },
                    child: const Text('Next'),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
}

const morningSlots = ['10:00 AM', '12:00 AM', '01:00 PM', '02:00 PM', '03:00 PM', '04:00 PM'];
DateTime _combine(DateTime day, String slot) {
  final p = slot.split(RegExp(r'[: ]'));
  var h = int.parse(p[0]) % 12;
  if (p[2] == 'PM') h += 12;
  return DateTime(day.year, day.month, day.day, h, int.parse(p[1]));
}

/// Figma "Doctor appointment" (step 2): calendar, available time and reminder.
class CalendarScreen extends StatefulWidget {
  final Doctor doctor;
  final String patient, contact, patientType;
  final Appointment? reschedule;
  const CalendarScreen({super.key, required this.doctor, this.patient = '', this.contact = '', this.patientType = 'My Self', this.reschedule});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _month, _day;
  String? _slot;
  int _reminder = 25;
  final _today = DateTime.now();

  @override
  void initState() {
    super.initState();
    final start = DateTime(_today.year, _today.month, _today.day).add(const Duration(days: 1));
    _day = start;
    _month = DateTime(start.year, start.month);
  }

  @override
  Widget build(BuildContext context) {
    final first = DateTime(_month.year, _month.month, 1);
    final daysIn = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = first.weekday - 1;
    final todayD = DateTime(_today.year, _today.month, _today.day);
    final canPrev = _month.isAfter(DateTime(_today.year, _today.month));
    return Scaffold(
      body: GradientBg(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            const TopBar(title: 'Appointment'),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20), decoration: cardDeco(r: 10), clipBehavior: Clip.antiAlias,
              child: Column(children: [
                Container(
                  color: AppColors.primary, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(children: [
                    Text('${monthsFull[_month.month - 1]} ${_month.year}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                    const Spacer(),
                    IconButton(visualDensity: VisualDensity.compact, onPressed: canPrev ? () => setState(() => _month = DateTime(_month.year, _month.month - 1)) : null, icon: Icon(Icons.chevron_left, color: canPrev ? Colors.white : Colors.white38)),
                    IconButton(key: const Key('nextMonth'), visualDensity: VisualDensity.compact, onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)), icon: const Icon(Icons.chevron_right, color: Colors.white)),
                  ]),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(children: [
                    Row(children: [for (final w in weekdays) Expanded(child: Center(child: Text(w.substring(0, 2), style: const TextStyle(fontSize: 12, color: AppColors.grey))))]),
                    const SizedBox(height: 6),
                    GridView.count(
                      crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.25,
                      children: [
                        for (var i = 0; i < lead; i++) const SizedBox(),
                        for (var dd = 1; dd <= daysIn; dd++) Builder(builder: (_) {
                          final date = DateTime(_month.year, _month.month, dd);
                          final past = !date.isAfter(todayD);
                          final sel = date == _day;
                          return InkWell(
                            key: Key('day_$dd'),
                            customBorder: const CircleBorder(),
                            onTap: past ? null : () => setState(() { _day = date; _slot = null; }),
                            child: Center(child: Container(
                              width: 30, height: 30, alignment: Alignment.center,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: sel ? AppColors.primary : null),
                              child: Text('$dd', style: TextStyle(fontSize: 13, color: sel ? Colors.white : past ? const Color(0xFFCCCCCC) : AppColors.text)),
                            )),
                          );
                        }),
                      ],
                    ),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Available Time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 60,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final s in morningSlots) _circle(s.replaceFirst(' ', '\n'), _slot == s, () => setState(() => _slot = s), Key('slot_$s')),
                  ]),
                ),
                const SizedBox(height: 20),
                const Text('Reminder Me Before', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 60,
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    for (final m in [30, 40, 25, 10, 35]) _circle('$m\nMint', _reminder == m, () => setState(() => _reminder = m), Key('rem_$m')),
                  ]),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  key: const Key('calConfirm'),
                  onPressed: () async {
                    if (_slot == null) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an available time')));
                      return;
                    }
                    final when = _combine(_day, _slot!);
                    if (widget.reschedule != null) {
                      AppScope.of(context).reschedule(widget.reschedule!, when);
                      await showBookingSuccess(context, widget.doctor, when, rescheduled: true);
                      return;
                    }
                    final pay = await showPaymentSheet(context, widget.doctor);
                    if (pay == null || !context.mounted) return;
                    AppScope.of(context).book(doctor: widget.doctor, when: when, patient: widget.patient, contact: widget.contact, patientType: widget.patientType, payment: pay, reminder: _reminder);
                    await showBookingSuccess(context, widget.doctor, when);
                  },
                  child: Text(widget.reschedule != null ? 'Confirm Reschedule' : 'Confirm'),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _circle(String t, bool sel, VoidCallback onTap, Key key) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: InkWell(
          key: key, customBorder: const CircleBorder(), onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200), width: 58, height: 58, alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: sel ? AppColors.primary : AppColors.primaryLight),
            child: Text(t, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, height: 1.2, color: sel ? Colors.white : AppColors.primary, fontWeight: FontWeight.w500)),
          ),
        ),
      );
}

/// Figma "Doctor Select Time": date tabs + afternoon/evening slots + Payment Method (A3 improvement).
class SelectTimeScreen extends StatefulWidget {
  final Doctor doctor;
  final Appointment? reschedule;
  const SelectTimeScreen({super.key, required this.doctor, this.reschedule});
  @override
  State<SelectTimeScreen> createState() => _SelectTimeScreenState();
}

class _SelectTimeScreenState extends State<SelectTimeScreen> {
  int _dayIdx = 0;
  String? _slot;
  String _pay = 'UPI';
  static const afternoon = ['1:00 PM', '1:30 PM', '2:00 PM', '2:30 PM', '3:00 PM', '3:30 PM', '4:00 PM'];
  static const evening = ['5:00 PM', '5:30 PM', '6:00 PM', '6:30 PM', '7:00 PM'];
  final _base = DateTime.now();

  DateTime _date(int i) => DateTime(_base.year, _base.month, _base.day).add(Duration(days: i));
  String _label(int i) => i == 0 ? 'Today, ${fmtDateShort(_date(0))}' : i == 1 ? 'Tomorrow, ${fmtDateShort(_date(1))}' : '${weekdays[_date(i).weekday - 1]}, ${fmtDateShort(_date(i))}';
  bool _hasSlots(int i) => i != 0; // Today is fully booked (matches Figma "No slots available" state)

  List<String> _avail(List<String> l) {
    if (_dayIdx != 1) return l;
    return l; // all slots shown
  }

  Future<void> _confirm() async {
    if (_slot == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a time slot')));
      return;
    }
    final p = _slot!.split(RegExp(r'[: ]'));
    var h = int.parse(p[0]) % 12;
    if (p[2] == 'PM') h += 12;
    final d = _date(_dayIdx);
    final when = DateTime(d.year, d.month, d.day, h, int.parse(p[1]));
    final s = AppScope.of(context);
    if (widget.reschedule != null) {
      s.reschedule(widget.reschedule!, when);
    } else {
      s.book(doctor: widget.doctor, when: when, payment: _pay);
    }
    await showBookingSuccess(context, widget.doctor, when, rescheduled: widget.reschedule != null);
  }

  @override
  Widget build(BuildContext context) {
    final has = _hasSlots(_dayIdx);
    return Scaffold(
      body: GradientBg(
        child: SafeArea(
          child: Column(children: [
            const TopBar(title: 'Select Time'),
            Expanded(
              child: ListView(padding: const EdgeInsets.only(bottom: 20), children: [
                Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _DocHeader(widget.doctor)),
                const SizedBox(height: 18),
                SizedBox(
                  height: 62,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20), scrollDirection: Axis.horizontal, itemCount: 5,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) {
                      final sel = i == _dayIdx;
                      return InkWell(
                        key: Key('dtab_$i'),
                        onTap: () => setState(() { _dayIdx = i; _slot = null; }),
                        child: Container(
                          width: 130, alignment: Alignment.center,
                          decoration: BoxDecoration(color: sel ? AppColors.primary : Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: sel ? AppColors.primary : const Color(0xFFE5E9F0))),
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Text(_label(i), style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13, color: sel ? Colors.white : AppColors.text)),
                            const SizedBox(height: 3),
                            Text(_hasSlots(i) ? '${afternoon.length + evening.length} slots available' : 'No slots available', style: TextStyle(fontSize: 10, color: sel ? Colors.white70 : AppColors.grey)),
                          ]),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                Center(child: Text(_label(_dayIdx), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
                const SizedBox(height: 12),
                if (!has) ...[
                  const Center(child: Text('No slots available', style: TextStyle(color: AppColors.grey))),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(40, 20, 40, 10),
                    child: ElevatedButton(
                      key: const Key('nextAvail'),
                      onPressed: () => setState(() { _dayIdx = 1; _slot = null; }),
                      child: Text('Next availability on ${weekdays[_date(1).weekday - 1]}, ${fmtDateShort(_date(1))}'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 50), side: const BorderSide(color: AppColors.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Calling clinic reception: +61 2 9000 0000'))),
                      child: const Text('Contact Clinic', style: TextStyle(color: AppColors.primary)),
                    ),
                  ),
                ] else ...[
                  _slotGroup('Afternoon ${afternoon.length} slots', _avail(afternoon)),
                  _slotGroup('Evening ${evening.length} slots', _avail(evening)),
                  const Padding(padding: EdgeInsets.fromLTRB(20, 18, 20, 8), child: Text('Payment Method', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
                  for (final m in paymentMethods) _payTile(m),
                ],
              ]),
            ),
            if (has)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
                child: ElevatedButton(key: const Key('payConfirm'), onPressed: _confirm, child: Text(widget.reschedule != null ? 'Confirm Reschedule' : 'Pay & Confirm')),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _payTile((String, IconData, String) m) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        child: InkWell(
          key: Key('pay_${m.$1}'),
          onTap: () => setState(() => _pay = m.$1),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: _pay == m.$1 ? AppColors.primary : const Color(0xFFE5E9F0))),
            child: Row(children: [
              Icon(m.$2, color: AppColors.primary), const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m.$1, style: const TextStyle(fontWeight: FontWeight.w500)), Text(m.$3, style: const TextStyle(fontSize: 11, color: AppColors.grey))])),
              Icon(_pay == m.$1 ? Icons.radio_button_checked : Icons.radio_button_off, color: AppColors.primary),
            ]),
          ),
        ),
      );

  Widget _slotGroup(String title, List<String> slots) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
          const SizedBox(height: 10),
          Wrap(spacing: 10, runSpacing: 10, children: [
            for (final s in slots)
              InkWell(
                key: Key('ts_$s'),
                onTap: () => setState(() => _slot = s),
                child: Container(
                  width: 74, padding: const EdgeInsets.symmetric(vertical: 10), alignment: Alignment.center,
                  decoration: BoxDecoration(color: _slot == s ? AppColors.primary : AppColors.primaryLight, borderRadius: BorderRadius.circular(5)),
                  child: Text(s, style: TextStyle(fontSize: 12, color: _slot == s ? Colors.white : AppColors.primary, fontWeight: FontWeight.w500)),
                ),
              ),
          ]),
        ]),
      );
}

const paymentMethods = [
  ('UPI', Icons.qr_code_2, 'Pay instantly with any UPI app'),
  ('Card', Icons.credit_card, 'Visa, Mastercard, Amex'),
  ('Insurance Coverage', Icons.health_and_safety_outlined, 'Claim through your health insurer'),
];

Future<String?> showPaymentSheet(BuildContext context, Doctor d) {
  String sel = 'UPI';
  return showModalBottomSheet<String>(
    context: context, backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => StatefulBuilder(builder: (ctx, set) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Text('Payment Method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)), const Spacer(), Text(d.fee, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600))]),
          const SizedBox(height: 14),
          for (final m in paymentMethods)
            RadioListTile<String>(
              key: Key('sheet_${m.$1}'),
              contentPadding: EdgeInsets.zero, value: m.$1, groupValue: sel, activeColor: AppColors.primary,
              onChanged: (v) => set(() => sel = v!),
              title: Text(m.$1), subtitle: Text(m.$3, style: const TextStyle(fontSize: 12)), secondary: Icon(m.$2, color: AppColors.primary),
            ),
          const SizedBox(height: 10),
          ElevatedButton(key: const Key('sheetPay'), onPressed: () => Navigator.pop(ctx, sel), child: const Text('Pay & Confirm')),
        ]),
      ),
    )),
  );
}

/// Figma "Booking Confirmation" – Thank You dialog.
Future<void> showBookingSuccess(BuildContext context, Doctor d, DateTime when, {bool rescheduled = false}) async {
  final edit = await showDialog<bool>(
    context: context, barrierDismissible: false, barrierColor: Colors.black.withOpacity(.6),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white, surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircleAvatar(radius: 56, backgroundColor: AppColors.primaryLight, child: Icon(Icons.thumb_up_alt_rounded, size: 56, color: AppColors.primary)),
          const SizedBox(height: 22),
          const Text('Thank You !', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(rescheduled ? 'Your Appointment Rescheduled' : 'Your Appointment Successful', style: const TextStyle(color: AppColors.grey, fontSize: 16)),
          const SizedBox(height: 20),
          Text('You booked an appointment with ${d.name} on ${fmtDate(when)}, at ${fmtTime(when)}',
              textAlign: TextAlign.center, style: const TextStyle(color: AppColors.grey, fontSize: 13, height: 1.6)),
          const SizedBox(height: 24),
          ElevatedButton(key: const Key('doneBtn'), onPressed: () => Navigator.pop(ctx, false), child: const Text('Done')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Edit your appointment', style: TextStyle(color: AppColors.grey))),
        ]),
      ),
    ),
  );
  if (!context.mounted) return;
  if (edit == true) {
    final s = AppScope.of(context);
    final appt = s.appointments.firstWhere((a) => a.doctor == d && a.dateTime == when, orElse: () => s.appointments.first);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SelectTimeScreen(doctor: d, reschedule: appt)));
    return;
  }
  // Done -> go to My Appointments tab in the main shell.
  shellKey.currentState?.go(2);
  Navigator.popUntil(context, (r) => r.isFirst);
}
