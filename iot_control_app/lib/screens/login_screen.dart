import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../ui/neo_ui.dart';
import '../main.dart'; // ✅ for AuthGate
import 'forgot_password_page.dart';

// ✅ global popup
import '../utils/app_popup.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  bool _hide = true;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final (ok, msg) = await AuthService.login(
      email: _email.text.trim(),
      password: _pass.text.trim(),
    );

    if (!mounted) return;

    setState(() => _loading = false);

    FocusScope.of(context).unfocus(); // ✅ prevents UI jump

    // ✅ TOP popup message (global)
    AppPopup.show(msg, success: ok);

    // ✅ if not verified, go to otp screen
    if (!ok && msg.toLowerCase().contains("not verified")) {
      Navigator.pushNamed(context, "/otp", arguments: _email.text.trim());
      return;
    }

    // ✅ success: wait little so user can see popup, then navigate
    if (ok) {
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AuthGate()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, // ✅ important
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(context).viewInsets.bottom + 18, // ✅ keyboard space
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: NeoAnimatedPage(
                child: NeoCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const NeoHeaderIcon(icon: Icons.lock_rounded),
                      const SizedBox(height: 14),
                      const Text(
                        "Welcome Back",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Login to control your NeoHouse devices",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 18),

                      Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: "Email",
                                prefixIcon: Icon(Icons.email_rounded),
                              ),
                              validator: (v) {
                                final s = (v ?? "").trim();
                                if (s.isEmpty) return "Email is required";
                                if (!s.contains("@")) return "Enter valid email";
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              controller: _pass,
                              obscureText: _hide,
                              decoration: InputDecoration(
                                labelText: "Password",
                                prefixIcon: const Icon(Icons.lock_rounded),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _hide = !_hide),
                                  icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                                ),
                              ),
                              validator: (v) {
                                final s = (v ?? "");
                                if (s.isEmpty) return "Password is required";
                                if (s.length < 6) return "Min 6 characters";
                                return null;
                              },
                            ),

                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _loading
                                    ? null
                                    : () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const ForgotPasswordPage(),
                                          ),
                                        );
                                      },
                                child: const Text(
                                  "Forgot password?",
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),

                            const SizedBox(height: 6),
                            NeoPrimaryButton(
                              text: "Login",
                              loading: _loading,
                              onPressed: _login,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("New user? "),
                          TextButton(
                            onPressed: _loading ? null : () => Navigator.pushNamed(context, "/signup"),
                            child: const Text("Create account"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
