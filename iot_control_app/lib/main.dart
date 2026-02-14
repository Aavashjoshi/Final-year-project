import 'package:flutter/material.dart';
import 'services/auth_service.dart';

import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_shell.dart';
import 'screens/otp_verify_page.dart';

// ✅ NEW: root navigator key for perfect top popup positioning
final GlobalKey<NavigatorState> rootNavKey = GlobalKey<NavigatorState>();

void main() {
  runApp(const NeoHouseApp());
}

class NeoHouseApp extends StatelessWidget {
  const NeoHouseApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: Colors.deepPurple,
      scaffoldBackgroundColor: const Color(0xFFF7F5FB),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NeoHouse IoT',
      theme: theme,

      // ✅ IMPORTANT: use navigatorKey (popup will respect SafeArea everywhere)
      navigatorKey: rootNavKey,

      home: const AuthGate(),
      routes: {
        "/login": (_) => const LoginScreen(),
        "/signup": (_) => const SignupScreen(),
      },
      onGenerateRoute: (settings) {
        if (settings.name == "/otp") {
          final email = settings.arguments as String;
          return MaterialPageRoute(
            builder: (_) => OtpVerifyPage(email: email),
          );
        }
        return null;
      },
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _loading = true;
  bool _loggedIn = false;

  String _userName = "";
  String _userEmail = "";

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    try {
      final ok = await AuthService.verifyToken();

      final name = await AuthService.getUserName();
      final email = await AuthService.getUserEmail();

      if (!mounted) return;
      setState(() {
        _loggedIn = ok;
        _userName = name;
        _userEmail = email;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loggedIn = false;
        _userName = "";
        _userEmail = "";
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const _NeoLoadingScreen();

    return _loggedIn
        ? HomeShell(
            userName: _userName,
            userEmail: _userEmail,
          )
        : const LoginScreen();
  }
}

/// ✅ Beautiful Animated Loading Screen (shows before login)
class _NeoLoadingScreen extends StatefulWidget {
  const _NeoLoadingScreen();

  @override
  State<_NeoLoadingScreen> createState() => _NeoLoadingScreenState();
}

class _NeoLoadingScreenState extends State<_NeoLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
        child: SafeArea(
          child: Center(
            child: FadeTransition(
              opacity: CurvedAnimation(parent: _c, curve: Curves.easeInOut),
              child: Container(
                width: 360,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 26,
                      offset: const Offset(0, 14),
                      color: Colors.black.withOpacity(0.16),
                    )
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3C6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.home_rounded,
                        size: 42,
                        color: Color(0xFFB58900),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      "NeoHouse IoT",
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Loading your smart controls…",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (i) {
                        return AnimatedBuilder(
                          animation: _c,
                          builder: (_, __) {
                            final v = (_c.value + i * 0.2) % 1.0;
                            final y = (v < 0.5) ? v * 10 : (1 - v) * 10;
                            return Transform.translate(
                              offset: Offset(0, -y),
                              child: Container(
                                width: 10,
                                height: 10,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            );
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
