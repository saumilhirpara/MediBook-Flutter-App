import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'doctors.dart';
import 'appointments.dart';
import 'records.dart';
import 'profile.dart';
import 'video.dart';
import 'auth.dart';

final shellKey = GlobalKey<MainShellState>();

/// Root shell: bottom navigation + animated side menu (Figma "Menu screen").
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> with SingleTickerProviderStateMixin {
  int tab = 0;
  late final AnimationController _menu = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
  void openMenu() => _menu.forward();
  void closeMenu() => _menu.reverse();
  void go(int i) => setState(() => tab = i);

  @override
  void dispose() { _menu.dispose(); super.dispose(); }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context, barrierColor: Colors.black54,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white, surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: const Text('Log Out', style: TextStyle(fontWeight: FontWeight.w600)),
        content: const Text('Are you sure you want to logout?', style: TextStyle(color: AppColors.grey)),
        actions: [
          TextButton(key: const Key('cancelLogout'), onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(key: const Key('okLogout'), onPressed: () => Navigator.pop(ctx, true), child: const Text('Ok')),
        ],
      ),
    );
    if (ok == true && mounted) {
      AppScope.of(context).logout();
      Navigator.pushAndRemoveUntil(context, fade(const LoginScreen()), (_) => false);
    }
  }

  void _menuTap(String item) {
    closeMenu();
    switch (item) {
      case 'My Doctors': go(1); break;
      case 'Medical Records': Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicalRecordsScreen())); break;
      case 'Settings': Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())); break;
      case 'Privacy & Policy': Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyScreen())); break;
      default: showSoon(context, item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final pages = [
      HomeTab(onMenu: openMenu, onSeeAll: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FindDoctorsScreen()))),
      const MyDoctorsScreen(embedded: true),
      const MyAppointmentsScreen(embedded: true),
      const ConsultTab(),
    ];
    final items = [
      (Icons.person_outline, 'My Doctors'), (Icons.receipt_long_outlined, 'Medical Records'), (Icons.payment_outlined, 'Payments'),
      (Icons.medication_outlined, 'Medicine Orders'), (Icons.science_outlined, 'Test Bookings'), (Icons.privacy_tip_outlined, 'Privacy & Policy'),
      (Icons.help_outline, 'Help Center'), (Icons.settings_outlined, 'Settings'),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_menu.value > 0) { closeMenu(); } else if (tab != 0) { go(0); } else { _logout(); }
      },
      child: Scaffold(
        backgroundColor: AppColors.menuBg,
        body: Stack(children: [
          // Menu layer
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  InkWell(
                    onTap: () { closeMenu(); Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())); },
                    child: const CircleAvatar(radius: 22, backgroundImage: AssetImage('assets/img/p9.jpg')),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.userName, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
                    Row(children: [const Icon(Icons.call, color: Colors.white70, size: 12), const SizedBox(width: 4), Text(s.phone, style: const TextStyle(color: Colors.white70, fontSize: 12))]),
                  ])),
                  InkWell(onTap: closeMenu, child: const CircleAvatar(radius: 13, backgroundColor: AppColors.red, child: Icon(Icons.close, size: 16, color: Colors.white))),
                ]),
                const SizedBox(height: 40),
                SizedBox(
                  width: MediaQuery.sizeOf(context).width * .52,
                  child: Column(children: [
                    for (final it in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Material(
                          color: it.$2 == 'My Doctors' ? Colors.white.withOpacity(.12) : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8), onTap: () => _menuTap(it.$2),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              child: Row(children: [
                                Icon(it.$1, color: Colors.white, size: 20), const SizedBox(width: 14),
                                Expanded(child: Text(it.$2, style: const TextStyle(color: Colors.white, fontSize: 14))),
                                const Icon(Icons.chevron_right, color: Colors.white70, size: 18),
                              ]),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
                const Spacer(),
                InkWell(
                  key: const Key('menuLogout'),
                  onTap: () { closeMenu(); _logout(); },
                  child: const Padding(padding: EdgeInsets.all(12), child: Row(children: [Icon(Icons.logout, color: Colors.white), SizedBox(width: 14), Text('Logout', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w500))])),
                ),
              ]),
            ),
          ),
          // Content layer (scales & slides right when menu opens)
          AnimatedBuilder(
            animation: _menu,
            builder: (ctx, child) {
              final t = Curves.easeOut.transform(_menu.value);
              final w = MediaQuery.sizeOf(ctx).width;
              return Transform(
                transform: Matrix4.identity()..translate(w * .62 * t, 0.0)..scale(1 - .3 * t),
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: t > 0 ? closeMenu : null,
                  child: AbsorbPointer(
                    absorbing: t > 0,
                    child: ClipRRect(borderRadius: BorderRadius.circular(28 * t), child: child),
                  ),
                ),
              );
            },
            child: Scaffold(
              body: IndexedStack(index: tab, children: pages),
              bottomNavigationBar: _BottomNav(index: tab, onTap: go),
            ),
          ),
        ]),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.index, required this.onTap});
  @override
  Widget build(BuildContext context) {
    const icons = [Icons.home_rounded, Icons.favorite_rounded, Icons.menu_book_rounded, Icons.chat_bubble_rounded];
    const labels = ['Home', 'My Doctors', 'Appointments', 'Consult'];
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 20)]),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: List.generate(4, (i) {
            final sel = i == index;
            return Semantics(
              label: labels[i], button: true, selected: sel,
              child: InkWell(
                key: Key('nav$i'), customBorder: const CircleBorder(), onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220), width: 46, height: 46,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: sel ? AppColors.primary : Colors.transparent),
                  child: Icon(icons[i], color: sel ? Colors.white : const Color(0xFF7C8AA8), size: 22),
                ),
              ),
            );
          })),
        ),
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  final VoidCallback onMenu, onSeeAll;
  const HomeTab({super.key, required this.onMenu, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final d = s.doctors;
    final first = s.userName.split(' ').first;
    final cats = [
      (AppColors.blueTile, Icons.health_and_safety_outlined, 'Dentist'),
      (AppColors.primary, Icons.favorite_outline, 'Cardiologist'),
      (AppColors.orangeTile, Icons.remove_red_eye_outlined, 'Eye Specialist'),
      (AppColors.redTile, Icons.medication_liquid_outlined, 'Medicine'),
    ];
    return GradientBg(
      child: ListView(padding: EdgeInsets.zero, children: [
        Stack(children: [
          Padding(padding: const EdgeInsets.only(bottom: 26), child: Container(
            height: 170 + MediaQuery.paddingOf(context).top,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 18, 20, 0),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [AppColors.primary, Color(0xFF34D399)]),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              IconButton(key: const Key('menuBtn'), padding: EdgeInsets.zero, alignment: Alignment.topLeft, onPressed: onMenu, icon: const Icon(Icons.menu, color: Colors.white)),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Hi $first!', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w300)),
                const SizedBox(height: 4),
                const FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('Find Your Doctor', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w700))),
              ])),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
                child: const CircleAvatar(radius: 28, backgroundColor: Colors.white, child: CircleAvatar(radius: 26, backgroundImage: AssetImage('assets/img/p9.jpg'))),
              ),
            ]),
          )),
          Positioned(
            left: 20, right: 20, bottom: 0,
            child: SearchField(hint: 'Search....', readOnly: true, onTap: onSeeAll),
          ),
        ]),
        const SizedBox(height: 22),
        _section(context, 'Live Doctors', null),
        SizedBox(
          height: 168,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20), scrollDirection: Axis.horizontal,
            itemCount: 4, separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final doc = [d[6], d[4], d[8], d[0]][i];
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoConsultScreen(doctor: doc))),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(width: 116, child: Stack(fit: StackFit.expand, children: [
                    Image.asset(doc.image, fit: BoxFit.cover),
                    Container(color: Colors.black.withOpacity(.15)),
                    Positioned(top: 8, right: 8, child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.red, borderRadius: BorderRadius.circular(3)),
                      child: const Row(children: [Icon(Icons.circle, size: 5, color: Colors.white), SizedBox(width: 3), Text('LIVE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w600))]),
                    )),
                    const Center(child: CircleAvatar(radius: 18, backgroundColor: Colors.white38, child: Icon(Icons.play_arrow_rounded, color: Colors.white))),
                  ])),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            for (final c in cats)
              Semantics(
                label: c.$3, button: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FindDoctorsScreen(initialQuery: c.$3 == 'Dentist' ? 'Dentist' : c.$3 == 'Cardiologist' ? 'Cardio' : c.$3 == 'Medicine' ? 'Medicine' : ''))),
                  child: Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), gradient: LinearGradient(colors: [c.$1, c.$1.withOpacity(.75)], begin: Alignment.topLeft, end: Alignment.bottomRight)),
                    child: Icon(c.$2, color: Colors.white, size: 34),
                  ),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 22),
        _section(context, 'Popular Doctor', onSeeAll),
        SizedBox(
          height: 250,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6), scrollDirection: Axis.horizontal,
            itemCount: 4, separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (_, i) {
              final doc = [d[4], d[5], d[7], d[9]][i];
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorDetailsScreen(doctor: doc))),
                child: Container(
                  width: 180, decoration: cardDeco(r: 12),
                  child: Column(children: [
                    ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(12)), child: Image.asset(doc.image, height: 150, width: 180, fit: BoxFit.cover)),
                    const SizedBox(height: 10),
                    Text(doc.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    const SizedBox(height: 3),
                    Text(doc.specialty, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.grey, fontSize: 12)),
                    const SizedBox(height: 5),
                    Stars(doc.rating),
                  ]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _section(context, 'Feature Doctor', onSeeAll),
        SizedBox(
          height: 150,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 16), scrollDirection: Axis.horizontal,
            itemCount: d.length, separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final doc = d[i];
              return GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorDetailsScreen(doctor: doc))),
                child: Container(
                  width: 100, decoration: cardDeco(r: 8), padding: const EdgeInsets.all(6),
                  child: Column(children: [
                    Row(children: [FavIcon(doc), const Spacer(), const Icon(Icons.star_rounded, size: 12, color: Color(0xFFFFC107)), Text(' ${doc.rating}', style: const TextStyle(fontSize: 10))]),
                    CircleAvatar(radius: 24, backgroundImage: AssetImage(doc.image)),
                    const SizedBox(height: 6),
                    Text(doc.name.replaceFirst('Dr. ', 'Dr. ').split(' ').take(2).join(' '), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                    Text(doc.fee.replaceAll(' ', ''), style: const TextStyle(fontSize: 10, color: AppColors.grey)),
                  ]),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }

  Widget _section(BuildContext context, String t, VoidCallback? onAll) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
        child: Row(children: [
          Expanded(child: Text(t, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500))),
          if (onAll != null) InkWell(onTap: onAll, child: const Text('See all  >', style: TextStyle(color: AppColors.grey, fontSize: 12))),
        ]),
      );
}

/// Bottom-nav "Consult" tab: list of live doctors to start a video consultation.
class ConsultTab extends StatelessWidget {
  const ConsultTab({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final live = [s.doctors[6], s.doctors[4], s.doctors[8], s.doctors[0]];
    return GradientBg(
      child: SafeArea(
        child: Column(children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(children: [Text('Video Consultation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500))]),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(20), itemCount: live.length, separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) {
                final d = live[i];
                return Container(
                  padding: const EdgeInsets.all(14), decoration: cardDeco(),
                  child: Row(children: [
                    Stack(children: [
                      DocAvatar(d.image, w: 64, h: 64),
                      Positioned(right: 2, top: 2, child: Container(width: 10, height: 10, decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))),
                    ]),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(d.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      Text(d.specialty, style: const TextStyle(color: AppColors.primary, fontSize: 12)),
                      const SizedBox(height: 4),
                      const Text('Online now', style: TextStyle(color: AppColors.grey, fontSize: 12)),
                    ])),
                    SmallBtn('Join', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VideoConsultScreen(doctor: d)))),
                  ]),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
