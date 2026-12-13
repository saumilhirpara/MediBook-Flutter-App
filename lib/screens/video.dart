import 'dart:async';
import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Figma "Video Consultation": full-screen doctor feed, live comments and comment box.
class VideoConsultScreen extends StatefulWidget {
  final Doctor doctor;
  const VideoConsultScreen({super.key, required this.doctor});
  @override
  State<VideoConsultScreen> createState() => _VideoConsultScreenState();
}

class _VideoConsultScreenState extends State<VideoConsultScreen> {
  final _c = TextEditingController();
  final _sc = ScrollController();
  bool _muted = false, _camOff = false;
  int _secs = 0;
  Timer? _t;

  @override
  void initState() { super.initState(); _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _secs++)); }
  @override
  void dispose() { _t?.cancel(); _c.dispose(); _sc.dispose(); super.dispose(); }

  void _send() {
    if (_c.text.trim().isEmpty) return;
    AppScope.of(context).addComment(_c.text.trim());
    _c.clear();
    FocusScope.of(context).unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) { if (_sc.hasClients) _sc.animateTo(_sc.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut); });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final mm = (_secs ~/ 60).toString().padLeft(2, '0'), ss = (_secs % 60).toString().padLeft(2, '0');
    return Scaffold(
      backgroundColor: Colors.black,
      resizeToAvoidBottomInset: true,
      body: Stack(fit: StackFit.expand, children: [
        Image.asset(widget.doctor.image, fit: BoxFit.cover, filterQuality: FilterQuality.high),
        const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black38, Colors.transparent, Colors.black87], stops: [0, .4, 1]))),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(children: [
                const BackBtn(),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.doctor.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                  Row(children: [const Icon(Icons.circle, size: 8, color: AppColors.red), Text('  LIVE  $mm:$ss', style: const TextStyle(color: Colors.white70, fontSize: 12))]),
                ])),
                Container(
                  width: 70, height: 92,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 2)),
                  child: ClipRRect(borderRadius: BorderRadius.circular(8), child: _camOff ? Container(color: AppColors.dark, child: const Icon(Icons.videocam_off, color: Colors.white54)) : Image.asset('assets/img/p9.jpg', fit: BoxFit.cover)),
                ),
              ]),
            ),
            const Spacer(),
            SizedBox(
              height: 220,
              child: ListView.builder(
                controller: _sc, padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: s.comments.length,
                itemBuilder: (_, i) {
                  final c = s.comments[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      CircleAvatar(radius: 16, backgroundImage: AssetImage(c.image)),
                      const SizedBox(width: 10),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13)),
                        Text(c.text, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ])),
                    ]),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _ctl(_muted ? Icons.mic_off : Icons.mic, Colors.white24, () => setState(() => _muted = !_muted), 'Mute'),
                _ctl(Icons.call_end, AppColors.red, () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Consultation ended ($mm:$ss)')));
                }, 'End call'),
                _ctl(_camOff ? Icons.videocam_off : Icons.videocam, Colors.white24, () => setState(() => _camOff = !_camOff), 'Camera'),
              ]),
            ),
            Container(
              margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              padding: const EdgeInsets.only(left: 6),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
              child: Row(children: [
                const CircleAvatar(radius: 18, backgroundColor: AppColors.primary, child: Icon(Icons.chat_bubble_outline, color: Colors.white, size: 18)),
                Expanded(child: TextField(
                  key: const Key('commentField'), controller: _c, onSubmitted: (_) => _send(),
                  decoration: const InputDecoration(hintText: 'Add a Comment...', filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none),
                )),
                IconButton(key: const Key('sendComment'), onPressed: _send, icon: const Icon(Icons.send_rounded, color: AppColors.primary)),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _ctl(IconData i, Color bg, VoidCallback f, String label) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Semantics(label: label, button: true, child: InkWell(customBorder: const CircleBorder(), onTap: f, child: CircleAvatar(radius: 26, backgroundColor: bg, child: Icon(i, color: Colors.white)))),
      );
}
