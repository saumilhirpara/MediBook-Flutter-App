import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final s = AppScope.of(context);
  late final _name = TextEditingController(text: s.userName);
  late final _phone = TextEditingController(text: s.phone);
  late final _dob = TextEditingController(text: s.dob);
  late final _loc = TextEditingController(text: s.location);

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListView(padding: EdgeInsets.zero, children: [
          Container(
            padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 12, 20, 28),
            decoration: const BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
            child: Column(children: [
              const Row(children: [BackBtn(), SizedBox(width: 16), Text('Profile', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500))]),
              const SizedBox(height: 22),
              const Text('Set up your profile', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              const Text('Update your profile to connect your doctor with better impression.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, height: 1.5)),
              const SizedBox(height: 20),
              Stack(children: [
                const CircleAvatar(radius: 62, backgroundColor: Colors.white, child: CircleAvatar(radius: 58, backgroundImage: AssetImage('assets/img/p9.jpg'))),
                Positioned(right: 4, bottom: 4, child: InkWell(
                  onTap: () => showSoon(context, 'Changing profile photo'),
                  child: const CircleAvatar(radius: 16, backgroundColor: AppColors.grey, child: Icon(Icons.camera_alt, size: 16, color: Colors.white)),
                )),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Personal information', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
              const SizedBox(height: 14),
              _f('Name', _name),
              _f('Contact Number', _phone, kb: TextInputType.phone),
              _f('Date of birth', _dob, onTap: () async {
                final d = await showDatePicker(context: context, initialDate: DateTime(1995), firstDate: DateTime(1920), lastDate: DateTime.now());
                if (d != null) _dob.text = '${d.day.toString().padLeft(2, '0')} ${d.month.toString().padLeft(2, '0')} ${d.year}';
              }),
              _f('Location', _loc, hint: 'Add Details'),
              const SizedBox(height: 16),
              ElevatedButton(
                key: const Key('profileContinue'),
                onPressed: () {
                  if (_name.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Name cannot be empty')));
                    return;
                  }
                  s.updateProfile(name: _name.text.trim(), phone: _phone.text.trim(), dob: _dob.text.trim(), location: _loc.text.trim());
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated')));
                },
                child: const Text('Continue'),
              ),
            ]),
          ),
        ]),
      );

  Widget _f(String label, TextEditingController c, {TextInputType? kb, VoidCallback? onTap, String? hint}) => Container(
        margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.fromLTRB(16, 8, 8, 2), decoration: cardDeco(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: AppColors.primary, fontSize: 11)),
          TextField(
            controller: c, keyboardType: kb, readOnly: onTap != null, onTap: onTap,
            decoration: InputDecoration(
              hintText: hint, isDense: true, filled: false, contentPadding: const EdgeInsets.symmetric(vertical: 8),
              border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
              suffixIcon: const Icon(Icons.edit, size: 16, color: AppColors.grey), suffixIconConstraints: const BoxConstraints(minWidth: 30),
            ),
          ),
        ]),
      );
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    Widget tile(Color c, IconData i, String t, VoidCallback f) => ListTile(
          contentPadding: EdgeInsets.zero, onTap: f,
          leading: CircleAvatar(radius: 16, backgroundColor: c, child: Icon(i, color: Colors.white, size: 16)),
          title: Text(t, style: const TextStyle(color: AppColors.grey)),
          trailing: const Icon(Icons.chevron_right, color: AppColors.grey),
        );
    Future<void> pick(String title, List<String> opts, String cur, ValueChanged<String> set) async {
      final v = await showModalBottomSheet<String>(context: context, backgroundColor: Colors.white, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(padding: const EdgeInsets.all(16), child: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600))),
        for (final o in opts) ListTile(title: Text(o), trailing: o == cur ? const Icon(Icons.check, color: AppColors.primary) : null, onTap: () => Navigator.pop(ctx, o)),
      ])));
      if (v != null) s.setPref(() => set(v));
    }
    return Scaffold(
      body: GradientBg(
        child: SafeArea(
          child: ListView(children: [
            const TopBar(title: 'Settings'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SizedBox(height: 8),
                const Text('Account settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                tile(AppColors.red, Icons.lock_outline, 'Change Password', () => showSoon(context, 'Change Password')),
                tile(const Color(0xFF1E8E3E), Icons.notifications_none, 'Notifications', () => showSoon(context, 'Notification preferences')),
                tile(const Color(0xFF2BB5F5), Icons.bar_chart, 'Statistics', () => showSoon(context, 'Statistics')),
                tile(AppColors.orangeTile, Icons.person_outline, 'About us', () => showAboutDialog(context: context, applicationName: 'MediBook', applicationVersion: '1.0.0', children: const [Text('Doctor appointment and healthcare management app.')])),
                const SizedBox(height: 16),
                const Text('More options', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                SwitchListTile(key: const Key('swText'), contentPadding: EdgeInsets.zero, activeColor: AppColors.primary, title: const Text('Text messages', style: TextStyle(color: AppColors.grey)), value: s.textMessages, onChanged: (v) => s.setPref(() => s.textMessages = v)),
                SwitchListTile(contentPadding: EdgeInsets.zero, activeColor: AppColors.primary, title: const Text('Phone calls', style: TextStyle(color: AppColors.grey)), value: s.phoneCalls, onChanged: (v) => s.setPref(() => s.phoneCalls = v)),
                ListTile(contentPadding: EdgeInsets.zero, title: const Text('Languages', style: TextStyle(color: AppColors.grey)), trailing: Text('${s.language}  >', style: const TextStyle(color: AppColors.grey)),
                    onTap: () => pick('Language', ['English', 'Urdu', 'Hindi', 'Arabic'], s.language, (v) => s.language = v)),
                ListTile(contentPadding: EdgeInsets.zero, title: const Text('Currency', style: TextStyle(color: AppColors.grey)), trailing: Text('${s.currency}  >', style: const TextStyle(color: AppColors.grey)),
                    onTap: () => pick('Currency', [r'$-USD', r'A$-AUD', '₹-INR', 'Rs-PKR'], s.currency, (v) => s.currency = v)),
                ListTile(contentPadding: EdgeInsets.zero, title: const Text('Linked accounts', style: TextStyle(color: AppColors.grey)), trailing: const Text('Facebook, Google  >', style: TextStyle(color: AppColors.grey)), onTap: () => showSoon(context, 'Linked accounts')),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: GradientBg(child: SafeArea(child: Column(children: [
          TopBar(title: 'Privacy & Policy'),
          Expanded(child: SingleChildScrollView(padding: EdgeInsets.all(20), child: Text(
            'MediBook respects your privacy.\n\n'
            '1. Medical information you add (records, prescriptions, appointment notes) is only shared with the doctors you book.\n\n'
            '2. Payment details are processed by certified payment providers and are never stored on the device in plain text.\n\n'
            '3. You may edit or delete your personal information at any time from the Profile screen.\n\n'
            '4. Notifications and reminders can be switched off in Settings.',
            style: TextStyle(color: AppColors.grey, height: 1.6),
          ))),
        ]))),
      );
}
