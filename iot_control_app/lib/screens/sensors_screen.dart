import 'dart:async';
import 'package:flutter/material.dart';
import '../services/blynk_service.dart';
import '../ui/neo_ui.dart';

class SensorsScreen extends StatefulWidget {
  final String userName;
  const SensorsScreen({super.key, required this.userName});

  @override
  State<SensorsScreen> createState() => _SensorsScreenState();
}

class _SensorsScreenState extends State<SensorsScreen> {
  double temperature = 0; // V7
  double humidity = 0; // V8
  String smokeStatus = "Loading..."; // V11

  Timer? _timer;

  static const LinearGradient _bgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0EA5E9),
      Color(0xFF6366F1),
      Color(0xFF8B5CF6),
    ],
  );

  @override
  void initState() {
    super.initState();
    _loadSensors();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _loadSensors());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadSensors() async {
    try {
      final t = await BlynkService.readPin("V7");
      final h = await BlynkService.readPin("V8");
      final smoke = await BlynkService.readStringPin("V11");

      if (!mounted) return;

      setState(() {
        temperature = t.toDouble();
        humidity = h.toDouble();
        smokeStatus = smoke;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        smokeStatus = "Sensor error";
      });
    }
  }

  // ✅ glass card helper
  Widget _glassCard({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.86),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.40)),
        boxShadow: [
          BoxShadow(
            blurRadius: 24,
            offset: const Offset(0, 12),
            color: Colors.black.withOpacity(0.14),
          ),
        ],
      ),
      child: child,
    );
  }

  // ✅ same premium card style + optional glow when "alert"/bad
  Widget _sensorTile({
    required IconData icon,
    required String title,
    required String value,
    required Color accent,
    bool glow = false,
  }) {
    return NeoAnimatedPage(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: accent.withOpacity(0.10), // subtle tinted background
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: accent.withOpacity(0.35)),
          boxShadow: [
            BoxShadow(
              blurRadius: 24,
              offset: const Offset(0, 12),
              color: Colors.black.withOpacity(0.14),
            ),
            if (glow)
              BoxShadow(
                blurRadius: 34,
                spreadRadius: 1,
                offset: const Offset(0, 10),
                color: accent.withOpacity(0.35),
              ),
          ],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(18),
                boxShadow: glow
                    ? [
                        BoxShadow(
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                          color: accent.withOpacity(0.35),
                        ),
                      ]
                    : [],
              ),
              child: Icon(icon, size: 30, color: accent),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
            ),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final smokeLower = smokeStatus.toLowerCase();
    final isSmokeAlert = smokeLower.contains("smoke") ||
        smokeLower.contains("detected") ||
        smokeLower.contains("high") ||
        smokeLower.contains("danger");

    final smokeAccent = isSmokeAlert ? Colors.redAccent : const Color(0xFF22C55E);

    return Container(
      decoration: const BoxDecoration(gradient: _bgGradient),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ✅ optional header card (matches your dashboard feel)
            _glassCard(
              child: Row(
                children: [
                  const NeoHeaderIcon(
                    icon: Icons.sensors_rounded,
                    bg: Color(0xFFE6F7FF),
                    fg: Color(0xFF0EA5E9),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Sensors",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "Live readings • ${widget.userName}",
                          style: const TextStyle(
                            color: Colors.black54,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: "Refresh",
                    onPressed: _loadSensors,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ✅ full-width tiles (1 per row)
            _sensorTile(
              icon: Icons.thermostat_rounded,
              title: "Temperature",
              value: "${temperature.toStringAsFixed(1)} °C",
              accent: Colors.orange,
              glow: temperature >= 35, // optional glow when hot
            ),
            const SizedBox(height: 14),

            _sensorTile(
              icon: Icons.water_drop_rounded,
              title: "Humidity",
              value: "${humidity.toStringAsFixed(1)} %",
              accent: Colors.blue,
              glow: humidity >= 80, // optional glow when high
            ),
            const SizedBox(height: 14),

            _sensorTile(
              icon: Icons.warning_rounded,
              title: "Smoke Status",
              value: smokeStatus,
              accent: smokeAccent,
              glow: isSmokeAlert,
            ),
          ],
        ),
      ),
    );
  }
}
