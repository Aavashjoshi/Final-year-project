import 'dart:async';
import 'package:flutter/material.dart';
import '../services/blynk_service.dart';
import '../ui/neo_ui.dart';

class DashboardScreen extends StatefulWidget {
  final String userName;
  const DashboardScreen({super.key, required this.userName});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // ✅ Switches (real pins from your Blynk dashboard)
  bool lightBulb1 = false; // V16
  bool lightBulb2 = false; // V17
  bool kitchenLight = false; // V15
  bool rgbMode = false; // V13
  bool fan = false; // V6
  bool living = false; // V14

  // ✅ Fan Speed (V12) range 0..100
  double fanSpeed = 0;

  bool _loadingState = true;

  // ✅ ESP32 online/offline
  bool _connected = false;

  Timer? _timer;
  Timer? _speedDebounce;

  @override
  void initState() {
    super.initState();
    _loadInitialStates();

    // auto-refresh every 3 seconds
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      _loadInitialStates(silent: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _speedDebounce?.cancel();
    super.dispose();
  }

  Future<void> _loadInitialStates({bool silent = false}) async {
    if (!silent) setState(() => _loadingState = true);

    try {
      final hwOnline = await BlynkService.isHardwareConnected();

      final v16 = await BlynkService.readPin("V16");
      final v17 = await BlynkService.readPin("V17");
      final v15 = await BlynkService.readPin("V15");
      final v13 = await BlynkService.readPin("V13");
      final v6 = await BlynkService.readPin("V6");
      final v14 = await BlynkService.readPin("V14");
      final v12 = await BlynkService.readPin("V12");

      if (!mounted) return;

      setState(() {
        _connected = hwOnline;

        lightBulb1 = v16 == 1;
        lightBulb2 = v17 == 1;
        kitchenLight = v15 == 1;
        rgbMode = v13 == 1;
        fan = v6 == 1;
        living = v14 == 1;
        fanSpeed = v12.toDouble().clamp(0, 100);

        _loadingState = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _connected = false;
        _loadingState = false;
      });
    }
  }

  void _writeSwitch(String pin, bool value) {
    BlynkService.writePin(pin, value ? 1 : 0).catchError((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Blynk write failed ($pin)")),
      );
    });
  }

  void _writeFanSpeed(int value) {
    _speedDebounce?.cancel();
    _speedDebounce = Timer(const Duration(milliseconds: 250), () {
      BlynkService.writePin("V12", value).catchError((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Fan speed update failed")),
        );
      });
    });
  }

  // ✅ Status chip (Online/Offline)
  Widget _statusChip() {
    if (_loadingState) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF3F8),
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sync_rounded, size: 16, color: Colors.black54),
            SizedBox(width: 6),
            Text(
              "Checking...",
              style: TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    if (_connected) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFEAFBF0),
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_rounded, size: 16, color: Color(0xFF22C55E)),
            SizedBox(width: 6),
            Text(
              "ESP32 Online",
              style: TextStyle(
                color: Color(0xFF22C55E),
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFECEC),
        borderRadius: BorderRadius.circular(999),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded, size: 16, color: Colors.redAccent),
          SizedBox(width: 6),
          Text(
            "ESP32 Offline",
            style: TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// ✅ FIX: Whole tile is tappable + Switch still works
  /// ✅ NEW: Icon glow when ON + animated background
  Widget _deviceTile({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color accent,
  }) {
    final bgOn = accent.withOpacity(0.10);
    final bgOff = const Color(0xFFFFFFFF);

    return NeoAnimatedPage(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: NeoCard(
          padding: const EdgeInsets.all(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => onChanged(!value), // ✅ tap anywhere
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(vertical: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: value ? bgOn : bgOff,
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF3F8),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: value
                          ? [
                              BoxShadow(
                                color: accent.withOpacity(0.55),
                                blurRadius: 18,
                                spreadRadius: 1,
                              )
                            ]
                          : [],
                    ),
                    child: Icon(icon, size: 28, color: accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),

                  // ✅ Switch still works normally
                  IgnorePointer(
                    ignoring: false,
                    child: Switch(
                      value: value,
                      onChanged: onChanged,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fanSpeedCard() {
    return NeoAnimatedPage(
      child: NeoCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    "Fan Speed",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
                Text(
                  "${fanSpeed.round()}%",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.remove, color: Colors.black54),
                Expanded(
                  child: Slider(
                    value: fanSpeed,
                    min: 0,
                    max: 100,
                    divisions: 100,
                    onChanged: (v) {
                      setState(() => fanSpeed = v);
                      _writeFanSpeed(v.round());
                    },
                  ),
                ),
                const Icon(Icons.add, color: Colors.black54),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
      children: [
        // ✅ Top Dashboard Card (same UI like your screenshot)
        NeoAnimatedPage(
          child: NeoCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const NeoHeaderIcon(
                  icon: Icons.home_rounded,
                  bg: Color(0xFFE6F7FF),
                  fg: Color(0xFF0EA5E9),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "NeoHouse Dashboard",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Welcome, ${widget.userName}",
                        style: const TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // ✅ FIX: no overflow on phone (Wrap)
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _statusChip(),
                          TextButton.icon(
                            onPressed: _loadingState
                                ? null
                                : () => _loadInitialStates(silent: false),
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text("Refresh"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // ✅ device tiles (tap anywhere + glow)
        _deviceTile(
          icon: Icons.lightbulb_rounded,
          title: "Light Bulb 1",
          value: lightBulb1,
          onChanged: (v) {
            setState(() => lightBulb1 = v);
            _writeSwitch("V16", v);
          },
          accent: const Color(0xFFE0A800),
        ),
        const SizedBox(height: 12),

        _deviceTile(
          icon: Icons.lightbulb_outline_rounded,
          title: "Light Bulb 2",
          value: lightBulb2,
          onChanged: (v) {
            setState(() => lightBulb2 = v);
            _writeSwitch("V17", v);
          },
          accent: const Color(0xFFFB7185),
        ),
        const SizedBox(height: 12),

        _deviceTile(
          icon: Icons.kitchen_rounded,
          title: "Kitchen Light",
          value: kitchenLight,
          onChanged: (v) {
            setState(() => kitchenLight = v);
            _writeSwitch("V15", v);
          },
          accent: const Color(0xFF0EA5E9),
        ),
        const SizedBox(height: 12),

        _deviceTile(
          icon: Icons.palette_rounded,
          title: "RGB Mode",
          value: rgbMode,
          onChanged: (v) {
            setState(() => rgbMode = v);
            _writeSwitch("V13", v);
          },
          accent: const Color(0xFF8B5CF6),
        ),
        const SizedBox(height: 12),

        _deviceTile(
          icon: Icons.toys_rounded,
          title: "Fan",
          value: fan,
          onChanged: (v) {
            setState(() => fan = v);
            _writeSwitch("V6", v);
          },
          accent: const Color(0xFF6366F1),
        ),
        const SizedBox(height: 12),

        _fanSpeedCard(),
        const SizedBox(height: 12),

        _deviceTile(
          icon: Icons.weekend_rounded,
          title: "Living",
          value: living,
          onChanged: (v) {
            setState(() => living = v);
            _writeSwitch("V14", v);
          },
          accent: const Color(0xFF22C55E),
        ),
      ],
    );
  }
}
