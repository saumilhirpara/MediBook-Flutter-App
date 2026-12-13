import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'booking.dart';
import 'home.dart';
import 'video.dart';

class MyAppointmentsScreen extends StatefulWidget {
  final bool embedded;
  const MyAppointmentsScreen({super.key, this.embedded = false});
  @override
  State<MyAppointmentsScreen> createState() => _MyAppointmentsScreenState();
}

class _MyAppointmentsScreenState extends State<MyAppointmentsScreen> {
  final _c = TextEditingController();
  int _filter = 0; // 0 all,1 upcoming,2 completed,3 cancelled

  Future<void> _cancel(Appointment a) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white, surfaceTintColor: Colors.white,
      title: const Text('Cancel appointment'),
      content: Text('Cancel your appointment with ${a.doctor.name} on ${fmtDateTime(a.dateTime)}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
        TextButton(key: const Key('confirmCancel'), onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes, cancel', style: TextStyle(color: AppColors.red))),
      ],
    ));
    if (ok == true && mounted) {
      AppScope.of(context).cancel(a);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Appointment cancelled')));
    }
  }

  void _details(Appointment a) => showModalBottomSheet(
        context: context, backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (ctx) => SafeArea(child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [DocAvatar(a.doctor.image, w: 56, h: 56), const SizedBox(width: 12), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.doctor.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              Text(a.doctor.specialty, style: const TextStyle(color: AppColors.primary, fontSize: 12)),
            ])]),
            const SizedBox(height: 18),
            _row('Date & time', fmtDateTime(a.dateTime)),
            _row('Patient', '${a.patientName} (${a.patientType})'),
            _row('Payment', a.payment),
            _row('Fee', a.doctor.fee),
            _row('Status', _statusText(a.status)),
            if (a.status == ApptStatus.completed) ...[
              const SizedBox(height: 10),
              const Text('Doctor notes', style: TextStyle(fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              const Text('Routine check-up completed. Continue prescribed medication and follow up in 3 months.', style: TextStyle(color: AppColors.grey, height: 1.5)),
            ],
          ]),
        )),
      );

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [SizedBox(width: 110, child: Text(k, style: const TextStyle(color: AppColors.grey))), Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w500)))]),
      );

  String _statusText(ApptStatus s) => switch (s) { ApptStatus.upcoming => 'Upcoming', ApptStatus.completed => 'Completed', ApptStatus.cancelled => 'Cancelled' };

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final q = _c.text.trim().toLowerCase();
    final list = s.appointments.where((a) {
      if (q.isNotEmpty && !a.doctor.name.toLowerCase().contains(q) && !a.doctor.specialty.toLowerCase().contains(q)) return false;
      return _filter == 0 || a.status.index == _filter - 1;
    }).toList();
    final content = GradientBg(
      child: SafeArea(
        child: Column(children: [
          TopBar(title: 'My Appointments', onBack: widget.embedded ? () => shellKey.currentState?.go(0) : null),
          Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 10), child: SearchField(hint: 'Search Doctors', controller: _c, onChanged: (_) => setState(() {}))),
          SizedBox(
            height: 36,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
              for (final (i, t) in ['All', 'Upcoming', 'Completed', 'Cancelled'].indexed)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    key: Key('filter_$i'),
                    label: Text(t), selected: _filter == i, showCheckmark: false,
                    selectedColor: AppColors.primary, backgroundColor: Colors.white,
                    labelStyle: TextStyle(color: _filter == i ? Colors.white : AppColors.grey, fontSize: 12),
                    side: BorderSide(color: _filter == i ? AppColors.primary : const Color(0xFFE5E9F0)),
                    onSelected: (_) => setState(() => _filter = i),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Text('No appointments found', style: TextStyle(color: AppColors.grey)))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 24), itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, i) => _card(list[i]),
                  ),
          ),
        ]),
      ),
    );
    return widget.embedded ? content : Scaffold(body: content);
  }

  Widget _card(Appointment a) {
    final (color, label) = switch (a.status) {
      ApptStatus.upcoming => (AppColors.text, 'Upcoming'),
      ApptStatus.completed => (AppColors.grey, 'Completed'),
      ApptStatus.cancelled => (AppColors.red, 'Cancelled'),
    };
    final dateLabel = switch (a.status) { ApptStatus.upcoming => 'Appointment Date', ApptStatus.completed => 'Consulted on', ApptStatus.cancelled => 'Was Schedule For' };
    return Container(
      padding: const EdgeInsets.all(14), decoration: cardDeco(),
      child: Column(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          DocAvatar(a.doctor.image, w: 72, h: 76),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(a.doctor.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
            const SizedBox(height: 3),
            Text(a.doctor.specialty, style: const TextStyle(color: AppColors.primary, fontSize: 12)),
            const SizedBox(height: 14),
            Align(alignment: Alignment.centerRight, child: Text(label, style: TextStyle(color: color, fontSize: 13))),
          ])),
        ]),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(dateLabel, style: const TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 2),
            Text(fmtDateTime(a.dateTime), style: const TextStyle(color: AppColors.grey, fontSize: 12)),
          ])),
          ...switch (a.status) {
            ApptStatus.upcoming => [
                PopupMenuButton<String>(
                  key: Key('more_${a.id}'),
                  icon: const Icon(Icons.more_vert, color: AppColors.grey),
                  onSelected: (v) {
                    if (v == 'cancel') _cancel(a);
                    if (v == 'video') Navigator.push(context, MaterialPageRoute(builder: (_) => VideoConsultScreen(doctor: a.doctor)));
                    if (v == 'details') _details(a);
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'video', child: Text('Join video consultation')),
                    PopupMenuItem(value: 'details', child: Text('View details')),
                    PopupMenuItem(value: 'cancel', child: Text('Cancel appointment', style: TextStyle(color: AppColors.red))),
                  ],
                ),
                SmallBtn('Reschedule', key: Key('resched_${a.id}'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SelectTimeScreen(doctor: a.doctor, reschedule: a)))),
              ],
            ApptStatus.completed => [SmallBtn('View Details', onTap: () => _details(a))],
            ApptStatus.cancelled => [SmallBtn('Book Again', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SelectTimeScreen(doctor: a.doctor))))],
          },
        ]),
      ]),
    );
  }
}
