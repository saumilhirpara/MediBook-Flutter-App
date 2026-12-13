import 'dart:async';
import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'home.dart';

class Logo extends StatelessWidget {
  final double size;
  const Logo({super.key, this.size = 70});
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
        CustomPaint(size: Size(size, size), painter: _CrossPainter()),
        const SizedBox(height: 10),
        Text('MediBook', style: TextStyle(fontSize: size * .3, fontWeight: FontWeight.w700, color: AppColors.text)),
      ]);
}

class _CrossPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = AppColors.primary..style = PaintingStyle.stroke..strokeWidth = s.width * .07..strokeJoin = StrokeJoin.round;
    final u = s.width / 3;
    final path = Path()
      ..moveTo(u, 0)..lineTo(2 * u, 0)..lineTo(2 * u, u)..lineTo(3 * u, u)..lineTo(3 * u, 2 * u)..lineTo(2 * u, 2 * u)
      ..lineTo(2 * u, 3 * u)..lineTo(u, 3 * u)..lineTo(u, 2 * u)..lineTo(0, 2 * u)..lineTo(0, u)..lineTo(u, u)..close();
    c.drawPath(path, p);
    final inner = Path()
      ..moveTo(u + u * .35, u * .35)..lineTo(2 * u - u * .35, u * .35)..lineTo(2 * u - u * .35, u + u * .35)
      ..lineTo(3 * u - u * .35, u + u * .35)..lineTo(3 * u - u * .35, 2 * u - u * .35)..lineTo(2 * u - u * .35, 2 * u - u * .35)
      ..lineTo(2 * u - u * .35, 3 * u - u * .35)..lineTo(u + u * .35, 3 * u - u * .35)..lineTo(u + u * .35, 2 * u - u * .35)
      ..lineTo(u * .35, 2 * u - u * .35)..lineTo(u * .35, u + u * .35)..lineTo(u + u * .35, u + u * .35)..close();
    c.drawPath(inner, p..strokeWidth = s.width * .04);
  }
  @override
  bool shouldRepaint(_) => false;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _t;
  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) Navigator.pushReplacement(context, fade(const OnboardingScreen()));
    });
  }
  @override
  void dispose() { _t?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) => const Scaffold(body: GradientBg(child: Center(child: Logo(size: 80))));
}

Route fade(Widget w) => PageRouteBuilder(pageBuilder: (_, __, ___) => w, transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c));

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _i = 0;
  static const _pages = [
    ('Find Trusted Doctors', 'assets/img/d5.jpg', Icons.medical_services_outlined),
    ('Choose Best Doctors', 'assets/img/d2.jpg', Icons.verified_user_outlined),
    ('Easy Appointments', 'assets/img/d6.jpg', Icons.event_available_outlined),
  ];
  static const _body = 'Contrary to popular belief, Lorem Ipsum is not simply random text. It has roots in a piece of it over 2000 years old.';

  void _next() {
    if (_i < 2) {
      _pc.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    } else {
      _finish();
    }
  }
  void _finish() => Navigator.pushReplacement(context, fade(const SignUpScreen()));

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Scaffold(
      body: GradientBg(
        child: SafeArea(
          child: Column(children: [
            Expanded(
              child: PageView.builder(
                controller: _pc, itemCount: 3, onPageChanged: (v) => setState(() => _i = v),
                itemBuilder: (_, i) {
                  final p = _pages[i];
                  return LayoutBuilder(builder: (ctx, c) {
                    final d = (w * .78).clamp(200.0, c.maxHeight * .55);
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Column(children: [
                        const SizedBox(height: 20),
                        Stack(alignment: Alignment.center, children: [
                          Positioned(top: 0, right: 0, child: Container(width: d * .55, height: d * .55, decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.primary))),
                          Container(
                            width: d, height: d,
                            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 6), boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(.25), blurRadius: 30)]),
                            child: ClipOval(child: Stack(fit: StackFit.expand, children: [
                              Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFBFE8FF), Color(0xFFE6F8F1)], begin: Alignment.topLeft, end: Alignment.bottomRight))),
                              Image.asset(p.$2, fit: BoxFit.cover, filterQuality: FilterQuality.high),
                            ])),
                          ),
                          Positioned(bottom: 6, left: 10, child: CircleAvatar(radius: 24, backgroundColor: Colors.white, child: Icon(p.$3, color: AppColors.primary))),
                        ]),
                        const SizedBox(height: 36),
                        Text(p.$1, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 14),
                        const Text(_body, textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey, fontSize: 14, height: 1.5)),
                      ]),
                    );
                  });
                },
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250), margin: const EdgeInsets.all(3), height: 6, width: i == _i ? 20 : 6,
                  decoration: BoxDecoration(color: i == _i ? AppColors.primary : const Color(0xFFCDEFE2), borderRadius: BorderRadius.circular(3)),
                ))),
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 24, 40, 6),
              child: ElevatedButton(key: const Key('getStarted'), onPressed: _next, child: const Text('Get Started')),
            ),
            TextButton(onPressed: _finish, child: const Text('Skip', style: TextStyle(color: AppColors.grey))),
            const SizedBox(height: 10),
          ]),
        ),
      ),
    );
  }
}

class _SocialBtn extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback onTap;
  const _SocialBtn(this.label, this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => Expanded(
        child: InkWell(
          onTap: onTap, borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 54, decoration: cardDeco(r: 10),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [icon, const SizedBox(width: 10), Text(label, style: const TextStyle(color: AppColors.grey))]),
          ),
        ),
      );
}

Widget _socialRow(BuildContext context, VoidCallback onSocial) => Row(children: [
      _SocialBtn('Google', const Text('G', style: TextStyle(color: Color(0xFFEA4335), fontWeight: FontWeight.w700, fontSize: 20)), onSocial),
      const SizedBox(width: 16),
      _SocialBtn('Facebook', const Icon(Icons.facebook, color: Color(0xFF1877F2)), onSocial),
    ]);

String? validateEmail(String? v) {
  if (v == null || v.trim().isEmpty) return 'Email is required';
  if (!RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$').hasMatch(v.trim())) return 'Enter a valid email';
  return null;
}
String? validatePassword(String? v) => (v == null || v.length < 6) ? 'Password must be at least 6 characters' : null;

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _f = GlobalKey<FormState>();
  final _name = TextEditingController(), _email = TextEditingController(), _pass = TextEditingController();
  bool _obscure = true, _agree = false;

  void _submit() {
    if (!_f.currentState!.validate()) return;
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please agree to the Terms of Service and Privacy Policy')));
      return;
    }
    AppScope.of(context).login(_email.text.trim(), name: _name.text);
    Navigator.pushAndRemoveUntil(context, fade(MainShell(key: shellKey)), (_) => false);
  }

  void _social() {
    AppScope.of(context).login('abdullah.mamun@gmail.com');
    Navigator.pushAndRemoveUntil(context, fade(MainShell(key: shellKey)), (_) => false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: GradientBg(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _f,
                child: Column(children: [
                  const SizedBox(height: 50),
                  const Text('Join us to start searching', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  const Text('You can search c ourse, apply course and find scholarship for abroad studies', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey, height: 1.5)),
                  const SizedBox(height: 40),
                  _socialRow(context, _social),
                  const SizedBox(height: 26),
                  TextFormField(key: const Key('suName'), controller: _name, decoration: const InputDecoration(hintText: 'Name'), validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null),
                  const SizedBox(height: 16),
                  TextFormField(key: const Key('suEmail'), controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'Email'), validator: validateEmail),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('suPass'), controller: _pass, obscureText: _obscure, validator: validatePassword,
                    decoration: InputDecoration(hintText: 'Password', suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.grey), onPressed: () => setState(() => _obscure = !_obscure))),
                  ),
                  const SizedBox(height: 10),
                  Row(children: [
                    Checkbox(key: const Key('agree'), value: _agree, activeColor: AppColors.primary, shape: const CircleBorder(), onChanged: (v) => setState(() => _agree = v ?? false)),
                    const Expanded(child: Text('I agree with the Terms of Service & Privacy Policy', style: TextStyle(color: AppColors.grey, fontSize: 13))),
                  ]),
                  const SizedBox(height: 20),
                  ElevatedButton(key: const Key('signUpBtn'), onPressed: _submit, child: const Text('Sign up')),
                  const SizedBox(height: 18),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(context, fade(const LoginScreen())),
                    child: const Text('Have an account? Log in', style: TextStyle(color: AppColors.primary)),
                  ),
                  const SizedBox(height: 20),
                ]),
              ),
            ),
          ),
        ),
      );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _f = GlobalKey<FormState>();
  final _email = TextEditingController(), _pass = TextEditingController();
  bool _obscure = true;

  void _submit() {
    if (!_f.currentState!.validate()) return;
    AppScope.of(context).login(_email.text.trim());
    Navigator.pushAndRemoveUntil(context, fade(MainShell(key: shellKey)), (_) => false);
  }

  void _forgot() {
    final c = TextEditingController(text: _email.text);
    showModalBottomSheet(
      context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Forgot password', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Enter your email for the verification process, we will send a reset link to your email.', style: TextStyle(color: AppColors.grey, height: 1.5)),
          const SizedBox(height: 20),
          TextField(controller: c, decoration: const InputDecoration(hintText: 'Email')),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: () {
            final err = validateEmail(c.text);
            Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err ?? 'Password reset link sent to ${c.text.trim()}')));
          }, child: const Text('Continue')),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: GradientBg(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _f,
                child: Column(children: [
                  const SizedBox(height: 50),
                  const Text('Welcome back', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  const Text('You can search c ourse, apply course and find scholarship for abroad studies', textAlign: TextAlign.center, style: TextStyle(color: AppColors.grey, height: 1.5)),
                  const SizedBox(height: 40),
                  _socialRow(context, () {
                    AppScope.of(context).login('abdullah.mamun@gmail.com');
                    Navigator.pushAndRemoveUntil(context, fade(MainShell(key: shellKey)), (_) => false);
                  }),
                  const SizedBox(height: 26),
                  TextFormField(
                    key: const Key('liEmail'), controller: _email, keyboardType: TextInputType.emailAddress, validator: validateEmail,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(hintText: 'Email', suffixIcon: validateEmail(_email.text) == null ? const Icon(Icons.check, color: AppColors.primary) : null),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('liPass'), controller: _pass, obscureText: _obscure, validator: validatePassword,
                    decoration: InputDecoration(hintText: 'Password', suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.grey), onPressed: () => setState(() => _obscure = !_obscure))),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(key: const Key('loginBtn'), onPressed: _submit, child: const Text('Login')),
                  const SizedBox(height: 12),
                  TextButton(onPressed: _forgot, child: const Text('Forgot password', style: TextStyle(color: AppColors.primary))),
                  const SizedBox(height: 60),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(context, fade(const SignUpScreen())),
                    child: const Text("Don't have an account? Join us", style: TextStyle(color: AppColors.primary)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}
