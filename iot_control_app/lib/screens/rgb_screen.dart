import 'package:flutter/material.dart';
import '../ui/neo_ui.dart';

class RgbScreen extends StatelessWidget {
  final String userName;
  const RgbScreen({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
      children: [
        NeoAnimatedPage(
          child: NeoCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const NeoHeaderIcon(
                  icon: Icons.palette_rounded,
                  bg: Color(0xFFEDE9FE), // soft violet
                  fg: Color(0xFF7C3AED),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "RGB Lighting",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: 6),
                      Text(
                        "Choose colors and effects for your NeoHouse RGB strip.",
                        style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        NeoAnimatedPage(
          child: NeoCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF3F8),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(
                    Icons.color_lens_rounded,
                    size: 48,
                    color: Color(0xFF7C3AED),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  "RGB Controls Coming Soon",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Next update: Color picker, brightness slider, and effects (fade, blink, music mode).",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54, height: 1.3),
                ),
                const SizedBox(height: 14),

                // Preview card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F7F7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Planned Features",
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                      SizedBox(height: 8),
                      _Bullet(text: "Pick RGB color (R,G,B)"),
                      _Bullet(text: "Brightness control"),
                      _Bullet(text: "Effects: Fade / Blink / Rainbow"),
                      _Bullet(text: "Sync with Blynk or MQTT"),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
