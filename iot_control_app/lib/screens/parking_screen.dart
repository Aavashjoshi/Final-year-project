import 'package:flutter/material.dart';
import '../ui/neo_ui.dart';

class ParkingScreen extends StatelessWidget {
  final String userName;
  const ParkingScreen({super.key, required this.userName});

  Widget _slotCard({
    required String name,
    required bool free,
  }) {
    final Color accent = free ? const Color(0xFF22C55E) : Colors.redAccent;

    return NeoAnimatedPage(
      child: NeoCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF3F8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  "P",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: accent,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    free ? "Available for parking" : "Currently occupied",
                    style: const TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: free
                    ? const Color(0xFFEAFBF0)
                    : const Color(0xFFFFECEC),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                free ? "FREE" : "BUSY",
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: accent,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Only 2 slots now
    const bool p1Free = true;
    const bool p2Free = false;

    final int total = 2;
    final int freeCount = [p1Free, p2Free].where((e) => e).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
      children: [
        // Header Card
        NeoAnimatedPage(
          child: NeoCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const NeoHeaderIcon(
                  icon: Icons.local_parking_rounded,
                  bg: Color(0xFFEDE9FE),
                  fg: Color(0xFF6366F1),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Smart Parking System",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "$freeCount of $total slots available",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        _slotCard(name: "Slot P1", free: p1Free),
        const SizedBox(height: 12),
        _slotCard(name: "Slot P2", free: p2Free),
      ],
    );
  }
}
