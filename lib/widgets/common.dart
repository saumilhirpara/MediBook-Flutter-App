import 'package:flutter/material.dart';
import '../data.dart';
import '../theme.dart';

/// Soft gradient background used across Figma screens (light blue top-left, green bottom-right).
class GradientBg extends StatelessWidget {
  final Widget child;
  final bool dark;
  const GradientBg({super.key, required this.child, this.dark = false});
  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Positioned.fill(child: Container(color: Colors.white)),
      Positioned(top: -120, left: -100, child: _blob(const Color(0xFFD9F1FF), 320)),
      Positioned(bottom: -140, right: -120, child: _blob(const Color(0xFFC9F2E1), 340)),
      Positioned.fill(child: child),
    ]);
  }
  Widget _blob(Color c, double s) => Container(
        width: s, height: s,
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [c, c.withOpacity(0)])),
      );
}

class BackBtn extends StatelessWidget {
  final VoidCallback? onTap;
  final Color bg;
  const BackBtn({super.key, this.onTap, this.bg = Colors.white});
  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap ?? () => Navigator.maybePop(context),
        child: Container(
          width: 32, height: 32,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 8)]),
          child: const Icon(Icons.arrow_back_ios_new, size: 14, color: AppColors.grey),
        ),
      );
}

class TopBar extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;
  const TopBar({super.key, required this.title, this.trailing, this.onBack});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(children: [
          BackBtn(onTap: onBack),
          const SizedBox(width: 16),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500))),
          if (trailing != null) trailing!,
        ]),
      );
}

class SearchField extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final VoidCallback? onTap;
  final bool readOnly;
  const SearchField({super.key, this.hint = 'Search...', this.onChanged, this.controller, this.onTap, this.readOnly = false});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 14, offset: const Offset(0, 4))]),
        child: TextField(
          key: const Key('search'),
          controller: controller, onChanged: onChanged, onTap: onTap, readOnly: readOnly,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: const Icon(Icons.search, color: Color(0xFFA0A7B8), size: 20),
            suffixIcon: controller == null
                ? const Icon(Icons.close, color: Color(0xFFA0A7B8), size: 18)
                : IconButton(icon: const Icon(Icons.close, color: Color(0xFFA0A7B8), size: 18), onPressed: () { controller!.clear(); onChanged?.call(''); }),
            border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      );
}

class Stars extends StatelessWidget {
  final double rating;
  final double size;
  const Stars(this.rating, {super.key, this.size = 13});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (i) {
        final filled = i < rating.floor();
        return Icon(Icons.star_rounded, size: size, color: filled ? const Color(0xFFFFC107) : const Color(0xFFE0E0E0));
      }));
}

class DocAvatar extends StatelessWidget {
  final String image;
  final double w, h, radius;
  const DocAvatar(this.image, {super.key, this.w = 70, this.h = 80, this.radius = 6});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(color: const Color(0xFFD8EEF8), child: Image.asset(image, width: w, height: h, fit: BoxFit.cover)),
      );
}

class FavIcon extends StatelessWidget {
  final Doctor doctor;
  const FavIcon(this.doctor, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return InkWell(
      onTap: () => s.toggleFavourite(doctor),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(doctor.favourite ? Icons.favorite : Icons.favorite_border, color: doctor.favourite ? AppColors.red : const Color(0xFFBBC3CE), size: 20),
      ),
    );
  }
}

class SmallBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color color;
  const SmallBtn(this.label, {super.key, required this.onTap, this.color = AppColors.primary});
  @override
  Widget build(BuildContext context) => Material(
        color: color, borderRadius: BorderRadius.circular(4),
        child: InkWell(
          borderRadius: BorderRadius.circular(4), onTap: onTap,
          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9), child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500))),
        ),
      );
}

BoxDecoration cardDeco({double r = 8}) => BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(r),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 16, offset: const Offset(0, 4))],
    );

void showSoon(BuildContext context, String feature) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('$feature will be available in the next release.')));
}
