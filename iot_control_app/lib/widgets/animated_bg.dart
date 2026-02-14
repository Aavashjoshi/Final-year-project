import 'dart:async';
import 'package:flutter/material.dart';

class AnimatedBg extends StatefulWidget {
  final Widget child;
  const AnimatedBg({super.key, required this.child});

  @override
  State<AnimatedBg> createState() => _AnimatedBgState();
}

class _AnimatedBgState extends State<AnimatedBg> {
  int i = 0;
  Timer? _t;

  final List<List<Color>> gradients = const [
    [Color(0xFFEEF2FF), Color(0xFFFCE7F3), Color(0xFFE0F2FE)], // soft purple/pink/blue
    [Color(0xFFFFF7ED), Color(0xFFECFEFF), Color(0xFFEDE9FE)], // peach/cyan/lavender
    [Color(0xFFEFF6FF), Color(0xFFFDF2F8), Color(0xFFECFDF5)], // blue/pink/mint
  ];

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      setState(() => i = (i + 1) % gradients.length);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = gradients[i];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
      child: Stack(
        children: [
          // Soft floating blobs
          Positioned(
            top: -40,
            left: -30,
            child: _Blob(size: 170, color: Colors.purple.withOpacity(.10)),
          ),
          Positioned(
            bottom: -55,
            right: -35,
            child: _Blob(size: 210, color: Colors.blue.withOpacity(.10)),
          ),
          Positioned(
            top: 180,
            right: -30,
            child: _Blob(size: 140, color: Colors.pink.withOpacity(.10)),
          ),

          // page
          SafeArea(child: widget.child),
        ],
      ),
    );
  }
}

class _Blob extends StatefulWidget {
  final double size;
  final Color color;
  const _Blob({required this.size, required this.color});

  @override
  State<_Blob> createState() => _BlobState();
}

class _BlobState extends State<_Blob> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))
        ..repeat(reverse: true);

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: c,
      builder: (_, __) {
        final t = c.value; // 0..1
        return Transform.translate(
          offset: Offset(0, 16 * (t - 0.5)),
          child: Transform.rotate(
            angle: (t - 0.5) * 0.25,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: BorderRadius.circular(widget.size),
              ),
            ),
          ),
        );
      },
    );
  }
}
