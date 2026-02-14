import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/blynk_service.dart';

class AlertsScreen extends StatefulWidget {
  final String userName;
  final String userEmail;

  const AlertsScreen({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  static const String SMOKE_VPIN = "V11";
  static const String BACKEND_BASE = "http://10.165.85.85:8000";

  bool _loading = true;
  bool _connected = false;
  bool _smokeDetected = false;

  Timer? _timer;
  bool _emailSentForThisSmoke = false;

  @override
  void initState() {
    super.initState();
    _fetchSmoke();
    _timer = Timer.periodic(const Duration(seconds: 2), (_) => _fetchSmoke());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _fetchSmoke() async {
    try {
      final hwOnline = await BlynkService.isHardwareConnected();
      final v = await BlynkService.readPin(SMOKE_VPIN);
      final detected = (v == 1);

      if (!mounted) return;
      setState(() {
        _connected = hwOnline;
        _smokeDetected = detected;
        _loading = false;
      });

      if (detected && !_emailSentForThisSmoke) {
        _emailSentForThisSmoke = true;
        await _sendSmokeEmail();
      }

      if (!detected) _emailSentForThisSmoke = false;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _connected = false;
        _loading = false;
      });
    }
  }

  Future<void> _sendSmokeEmail() async {
    try {
      final url = Uri.parse("$BACKEND_BASE/api/alerts/smoke");

      final res = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "to": widget.userEmail,
          "userName": widget.userName,
          "statusText": "SMOKE DETECTED",
        }),
      );

      if (!mounted) return;

      if (res.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("✅ Alert email sent to ${widget.userEmail}")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("❌ Email failed (${res.statusCode})")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Email error: $e")),
      );
    }
  }

  // ---------------- GLASS HELPERS ----------------

  Widget _glassCard({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(14),
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: Colors.white.withOpacity(0.14),
            border: Border.all(color: Colors.white.withOpacity(0.22), width: 1),
            boxShadow: [
              BoxShadow(
                blurRadius: 24,
                offset: const Offset(0, 12),
                color: Colors.black.withOpacity(0.18),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _chip({
    required String text,
    required IconData icon,
    required Color fg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(color: fg, fontWeight: FontWeight.w900, fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = _smokeDetected ? Colors.redAccent : const Color(0xFF22C55E);

    return Container(
      // ✅ gradient background
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0EA5E9),
            Color(0xFF6366F1),
            Color(0xFF8B5CF6),
          ],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
        children: [
          // header
          _glassCard(
            child: Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: Colors.white.withOpacity(0.16),
                    border: Border.all(color: Colors.white.withOpacity(0.22)),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    size: 32,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Safety Alerts",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Colors.white.withOpacity(0.95),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _connected ? "Connected" : "Disconnected",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.75),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // ✅ FIX: Wrap => no overflow in phone
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (_loading)
                            _chip(
                              text: "Syncing...",
                              icon: Icons.sync_rounded,
                              fg: Colors.white.withOpacity(0.90),
                            )
                          else if (_connected)
                            _chip(
                              text: "Connected",
                              icon: Icons.wifi_rounded,
                              fg: const Color(0xFF22C55E),
                            )
                          else
                            _chip(
                              text: "Disconnected",
                              icon: Icons.wifi_off_rounded,
                              fg: Colors.redAccent,
                            ),
                          SizedBox(
                            height: 34,
                            child: TextButton.icon(
                              onPressed: _fetchSmoke,
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text("Refresh"),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                minimumSize: const Size(0, 34),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // smoke card (animated)
          AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: _glassCard(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: _smokeDetected
                        ? [Colors.redAccent.withOpacity(0.22), Colors.white.withOpacity(0.06)]
                        : [const Color(0xFF22C55E).withOpacity(0.18), Colors.white.withOpacity(0.06)],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white.withOpacity(0.14),
                          border: Border.all(color: Colors.white.withOpacity(0.20)),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 26,
                              spreadRadius: 1,
                              color: accent.withOpacity(0.55),
                            )
                          ],
                        ),
                        child: Icon(
                          Icons.local_fire_department_rounded,
                          color: accent,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _smokeDetected ? "Smoke Detected!" : "No Smoke Detected",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Colors.white.withOpacity(0.92),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _smokeDetected
                                  ? "Email will be sent to: ${widget.userEmail}"
                                  : "Environment is safe.",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.72),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: Colors.white.withOpacity(0.22)),
                        ),
                        child: Text(
                          _smokeDetected ? "CRITICAL" : "SAFE",
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
