import 'package:flutter/material.dart';

class NeoAnimatedPage extends StatefulWidget {
  final Widget child;
  const NeoAnimatedPage({super.key, required this.child});

  @override
  State<NeoAnimatedPage> createState() => _NeoAnimatedPageState();
}

class _NeoAnimatedPageState extends State<NeoAnimatedPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

class NeoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const NeoCard({super.key, required this.child, this.padding = const EdgeInsets.all(18)});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            blurRadius: 20,
            offset: const Offset(0, 10),
            color: Colors.black.withOpacity(0.08),
          )
        ],
      ),
      child: child,
    );
  }
}

class NeoHeaderIcon extends StatelessWidget {
  final IconData icon;
  final Color bg;
  final Color fg;
  const NeoHeaderIcon({
    super.key,
    required this.icon,
    this.bg = const Color(0xFFFFF3C7),
    this.fg = const Color(0xFFE0A800),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 86,
      height: 86,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Icon(icon, size: 46, color: fg),
    );
  }
}

class NeoPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  const NeoPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text(text),
      ),
    );
  }
}
