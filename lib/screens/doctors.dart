import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'booking.dart';
import 'home.dart';

class DoctorListCard extends StatelessWidget {
  final Doctor doctor;
  const DoctorListCard(this.doctor, {super.key});
  @override
  Widget build(BuildContext context) {
    final d = doctor;
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorDetailsScreen(doctor: d))),
      child: Container(
        padding: const EdgeInsets.all(14), decoration: cardDeco(),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DocAvatar(d.image, w: 76, h: 82),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
              const SizedBox(height: 3),
              Text(d.specialty, style: const TextStyle(color: AppColors.primary, fontSize: 13)),
              const SizedBox(height: 3),
              Text(d.experience, style: const TextStyle(color: AppColors.grey, fontSize: 12)),
              const SizedBox(height: 6),
              Wrap(spacing: 10, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.circle, size: 8, color: AppColors.primary), Text(' ${d.ratingPercent}%', style: const TextStyle(fontSize: 11, color: AppColors.grey))]),
                Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.circle, size: 8, color: AppColors.primary), Text(' ${d.stories} Patient Stories', style: const TextStyle(fontSize: 11, color: AppColors.grey))]),
              ]),
            ])),
            FavIcon(d),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Next Available', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w500)),
              Text(d.nextAvailable, style: const TextStyle(color: AppColors.grey, fontSize: 12)),
            ])),
            SmallBtn('Book Now', key: Key('book_${d.id}'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SelectTimeScreen(doctor: d)))),
          ]),
        ]),
      ),
    );
  }
}

class FindDoctorsScreen extends StatefulWidget {
  final String initialQuery;
  const FindDoctorsScreen({super.key, this.initialQuery = ''});
  @override
  State<FindDoctorsScreen> createState() => _FindDoctorsScreenState();
}

class _FindDoctorsScreenState extends State<FindDoctorsScreen> {
  late final _c = TextEditingController(text: widget.initialQuery);
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final q = _c.text.trim().toLowerCase();
    final list = s.doctors.where((d) => q.isEmpty || d.name.toLowerCase().contains(q) || d.specialty.toLowerCase().contains(q)).toList();
    return Scaffold(
      body: GradientBg(
        child: SafeArea(
          child: Column(children: [
            const TopBar(title: 'Find Doctors'),
            Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 8), child: SearchField(hint: 'Search doctor or specialty', controller: _c, onChanged: (_) => setState(() {}))),
            Expanded(
              child: list.isEmpty
                  ? const Center(child: Text('No doctors match your search', style: TextStyle(color: AppColors.grey)))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24), itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 14),
                      itemBuilder: (_, i) => DoctorListCard(list[i]),
                    ),
            ),
          ]),
        ),
      ),
    );
  }
}

class MyDoctorsScreen extends StatefulWidget {
  final bool embedded;
  const MyDoctorsScreen({super.key, this.embedded = false});
  @override
  State<MyDoctorsScreen> createState() => _MyDoctorsScreenState();
}

class _MyDoctorsScreenState extends State<MyDoctorsScreen> {
  final _c = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final q = _c.text.trim().toLowerCase();
    final list = s.favourites.where((d) => q.isEmpty || d.name.toLowerCase().contains(q) || d.specialty.toLowerCase().contains(q)).toList();
    return GradientBg(
      child: SafeArea(
        child: Column(children: [
          TopBar(title: 'My Doctors', onBack: widget.embedded ? () => context.findAncestorStateOfType<MainShellState>()?.go(0) : null),
          Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 8), child: SearchField(hint: 'search', controller: _c, onChanged: (_) => setState(() {}))),
          Expanded(
            child: list.isEmpty
                ? const Center(child: Padding(padding: EdgeInsets.all(30), child: Text('No favourite doctors yet.\nTap the heart on a doctor to save them here.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey, height: 1.5))))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 24), itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, i) => DoctorListCard(list[i]),
                  ),
          ),
        ]),
      ),
    );
  }
}

class DoctorDetailsScreen extends StatelessWidget {
  final Doctor doctor;
  const DoctorDetailsScreen({super.key, required this.doctor});
  @override
  Widget build(BuildContext context) {
    AppScope.of(context);
    final d = doctor;
    final services = [
      'Patient care should be the number one priority.',
      'If you run your practiceyou know how frustrating.',
      "That's why some of appointment reminder system.",
    ];
    return Scaffold(
      body: GradientBg(
        child: SafeArea(
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            TopBar(title: 'Doctor Details', trailing: IconButton(icon: const Icon(Icons.search, color: AppColors.grey), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FindDoctorsScreen())))),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20), padding: const EdgeInsets.all(16), decoration: cardDeco(),
              child: Column(children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  DocAvatar(d.image, w: 86, h: 90),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(d.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text(d.specialty, style: const TextStyle(color: AppColors.grey, fontSize: 13)),
                    const SizedBox(height: 10),
                    Row(children: [Stars(d.rating), const Spacer(), Text(d.fee, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w500))]),
                  ])),
                  FavIcon(d),
                ]),
                const SizedBox(height: 14),
                SizedBox(width: 170, child: ElevatedButton(
                  key: const Key('detailsBook'),
                  style: ElevatedButton.styleFrom(minimumSize: const Size(170, 40)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AppointmentFormScreen(doctor: d))),
                  child: const Text('Book Now'),
                )),
              ]),
            ),
            const SizedBox(height: 16),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20), padding: const EdgeInsets.all(12), decoration: cardDeco(),
              child: Row(children: [
                for (final st in [(d.ratingPercent + 13, 'Running'), (d.patients, 'Ongoing'), (d.followers, 'Patient')])
                  Expanded(child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4), padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(color: AppColors.lightGrey, borderRadius: BorderRadius.circular(8)),
                    child: Column(children: [Text('${st.$1}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)), const SizedBox(height: 4), Text(st.$2, style: const TextStyle(fontSize: 12, color: AppColors.grey))]),
                  )),
              ]),
            ),
            const Padding(padding: EdgeInsets.fromLTRB(20, 22, 20, 6), child: Text('Services', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500))),
            for (var i = 0; i < services.length; i++) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${i + 1}. ', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                  Expanded(child: Text(services[i], style: const TextStyle(color: AppColors.grey))),
                ]),
              ),
              const Divider(indent: 20, endIndent: 20, height: 1),
            ],
            const SizedBox(height: 18),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20), height: 190, decoration: cardDeco(r: 12),
              clipBehavior: Clip.antiAlias, child: const MapMock(),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Lightweight static map illustration showing the clinic route (no external API key needed).
class MapMock extends StatelessWidget {
  const MapMock({super.key});
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _MapPainter(), child: const SizedBox.expand());
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFEDEFF2));
    final park = Paint()..color = const Color(0xFFD5EFD9);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(s.width * .62, s.height * .08, s.width * .3, s.height * .3), const Radius.circular(8)), park);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(s.width * .05, s.height * .6, s.width * .25, s.height * .3), const Radius.circular(8)), park);
    final road = Paint()..color = Colors.white..strokeWidth = 7..style = PaintingStyle.stroke;
    for (var i = 1; i < 5; i++) { c.drawLine(Offset(0, s.height * i / 5), Offset(s.width, s.height * i / 5 + 12), road); }
    for (var i = 1; i < 6; i++) { c.drawLine(Offset(s.width * i / 6, 0), Offset(s.width * i / 6 - 14, s.height), road); }
    final major = Paint()..color = const Color(0xFFFFE8A3)..strokeWidth = 9..style = PaintingStyle.stroke;
    c.drawLine(Offset(0, s.height * .45), Offset(s.width, s.height * .3), major);
    final route = Paint()..color = AppColors.primary..strokeWidth = 3.5..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final a = Offset(s.width * .28, s.height * .75), b = Offset(s.width * .5, s.height * .5), e = Offset(s.width * .72, s.height * .28);
    c.drawPath(Path()..moveTo(a.dx, a.dy)..lineTo(b.dx, b.dy)..lineTo(b.dx + 30, b.dy)..lineTo(e.dx, e.dy), route);
    c.drawCircle(a, 18, Paint()..color = AppColors.primary.withOpacity(.2));
    c.drawCircle(a, 7, Paint()..color = AppColors.primary);
    c.drawCircle(e, 9, Paint()..color = Colors.white);
    c.drawCircle(e, 6, Paint()..color = AppColors.primary);
  }
  @override
  bool shouldRepaint(_) => false;
}
