import 'package:flutter/material.dart';
import '../main.dart'; // uses rootNavKey

class AppPopup {
  static OverlayEntry? _entry;
  static bool _showing = false;

  static void success(String msg) => _show(msg, _Type.success);
  static void error(String msg) => _show(msg, _Type.error);
  static void info(String msg) => _show(msg, _Type.info);

  static void _show(String msg, _Type type) {
    if (_showing) {
      _remove();
    }

    final nav = rootNavKey.currentState;
    if (nav == null) return;

    final overlay = nav.overlay;
    if (overlay == null) return;

    _showing = true;

    _entry = OverlayEntry(
      builder: (context) {
        final topPad = MediaQuery.of(context).padding.top; // ✅ status bar safe area

        final bg = switch (type) {
          _Type.success => const Color(0xFF16A34A),
          _Type.error => const Color(0xFFDC2626),
          _Type.info => const Color(0xFF2563EB),
        };

        final icon = switch (type) {
          _Type.success => Icons.check_circle_rounded,
          _Type.error => Icons.error_rounded,
          _Type.info => Icons.info_rounded,
        };

        return Positioned(
          left: 12,
          right: 12,
          top: topPad + 10, // ✅ always below status bar
          child: Material(
            color: Colors.transparent,
            child: _PopupCard(
              bg: bg,
              icon: icon,
              message: msg,
              onClose: _remove,
            ),
          ),
        );
      },
    );

    overlay.insert(_entry!);

    Future.delayed(const Duration(milliseconds: 2200), () {
      _remove();
    });
  }

  static void _remove() {
    if (!_showing) return;
    _showing = false;
    _entry?.remove();
    _entry = null;
  }

  static void show(String msg, {required bool success}) {}
}

enum _Type { success, error, info }

class _PopupCard extends StatefulWidget {
  final Color bg;
  final IconData icon;
  final String message;
  final VoidCallback onClose;

  const _PopupCard({
    required this.bg,
    required this.icon,
    required this.message,
    required this.onClose,
  });

  @override
  State<_PopupCard> createState() => _PopupCardState();
}

class _PopupCardState extends State<_PopupCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, -0.12),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: widget.bg,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                blurRadius: 20,
                offset: const Offset(0, 10),
                color: Colors.black.withOpacity(0.25),
              )
            ],
          ),
          child: Row(
            children: [
              Icon(widget.icon, color: Colors.white, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: widget.onClose,
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              )
            ],
          ),
        ),
      ),
    );
  }
}
