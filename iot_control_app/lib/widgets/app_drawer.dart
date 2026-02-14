import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  final String currentRoute;
  const AppDrawer({super.key, required this.currentRoute});

  Widget _item(BuildContext context, IconData icon, String title, String route) {
    final active = currentRoute == route;
    return ListTile(
      leading: Icon(icon, color: active ? Theme.of(context).colorScheme.primary : null),
      title: Text(title, style: TextStyle(fontWeight: active ? FontWeight.bold : FontWeight.w500)),
      onTap: () {
        Navigator.pop(context);
        if (!active) Navigator.pushReplacementNamed(context, route);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                child: Icon(Icons.home_rounded, color: Theme.of(context).colorScheme.primary),
              ),
              title: const Text("NeoHouse IoT", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              subtitle: const Text("Demo UI (Final Defense)"),
            ),
            const Divider(),
            _item(context, Icons.dashboard_rounded, "Dashboard", "/dashboard"),
            _item(context, Icons.sensors, "Sensors", "/sensors"),
            _item(context, Icons.local_parking_rounded, "Smart Parking", "/parking"),
            _item(context, Icons.palette_rounded, "RGB Lighting", "/rgb"),
            _item(context, Icons.notifications_active_rounded, "Alerts", "/alerts"),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_rounded),
              title: const Text("Logout"),
              onTap: () => Navigator.pushNamedAndRemoveUntil(context, "/login", (_) => false),
            ),
          ],
        ),
      ),
    );
  }
}
