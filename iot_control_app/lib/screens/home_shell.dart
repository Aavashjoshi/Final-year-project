import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../ui/neo_ui.dart';

// ✅ global popup
import '../utils/app_popup.dart';

import 'dashboard_screen.dart';
import 'sensors_screen.dart';
import 'alerts_screen.dart';
import 'energy_predict_page.dart';

class HomeShell extends StatefulWidget {
  final String userName;
  final String userEmail;

  const HomeShell({
    super.key,
    required this.userName,
    required this.userEmail,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with TickerProviderStateMixin {
  int _index = 0;

  String get _safeName =>
      widget.userName.trim().isEmpty ? "User" : widget.userName.trim();

  // ✅ Removed RGB + Parking pages
  List<Widget> get _pages => [
        DashboardScreen(userName: _safeName),
        SensorsScreen(userName: _safeName),
        AlertsScreen(userName: _safeName, userEmail: widget.userEmail),
        const EnergyPredictPage(),
      ];

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return "Good Morning";
    if (h < 17) return "Good Afternoon";
    if (h < 20) return "Good Evening";
    return "Good Night";
  }

  IconData _headerIcon() {
    switch (_index) {
      case 0:
        return Icons.home_rounded;
      case 1:
        return Icons.sensors_rounded;
      case 2:
        return Icons.notifications_rounded;
      default:
        return Icons.bolt_rounded;
    }
  }

  String _headerTitle() {
    switch (_index) {
      case 0:
        return "Dashboard";
      case 1:
        return "Sensors";
      case 2:
        return "Alerts";
      default:
        return "Energy Prediction";
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();

    // ✅ show top popup
    AppPopup.success("Logged out ✅");

    // ✅ small delay to show popup
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, "/login", (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: NeoAnimatedPage(
                child: NeoCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF3F8),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          _headerIcon(),
                          color: const Color(0xFF22C55E),
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Hello $_safeName • ${_greeting()}",
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _headerTitle(),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: "Logout",
                        onPressed: _logout,
                        icon: const Icon(Icons.logout_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, anim) {
                    final fade =
                        CurvedAnimation(parent: anim, curve: Curves.easeOut);
                    final slide = Tween<Offset>(
                      begin: const Offset(0.04, 0),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                    );
                    return FadeTransition(
                      opacity: fade,
                      child: SlideTransition(position: slide, child: child),
                    );
                  },
                  child: Container(
                    key: ValueKey(_index),
                    child: _pages[_index],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        height: 72,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: "Home"),
          NavigationDestination(icon: Icon(Icons.sensors_rounded), label: "Sensors"),
          NavigationDestination(
              icon: Icon(Icons.notifications_rounded), label: "Alerts"),
          NavigationDestination(icon: Icon(Icons.bolt_rounded), label: "Energy"),
        ],
      ),
    );
  }
}
