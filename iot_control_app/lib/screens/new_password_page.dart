import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../ui/neo_ui.dart';
import 'login_screen.dart';

class NewPasswordPage extends StatefulWidget {
  final String email;
  final String otp;

  const NewPasswordPage({
    super.key,
    required this.email,
    required this.otp,
  });

  @override
  State<NewPasswordPage> createState() => _NewPasswordPageState();
}

class _NewPasswordPageState extends State<NewPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _pass1 = TextEditingController();
  final _pass2 = TextEditingController();

  bool _hide1 = true;
  bool _hide2 = true;
  bool _loading = false;

  @override
  void dispose() {
    _pass1.dispose();
    _pass2.dispose();
    super.dispose();
  }

  void _show(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _reset() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final (ok, msg) = await AuthService.resetPassword(
      email: widget.email,
      otp: widget.otp,
      newPassword: _pass1.text,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    _show(msg);

    if (ok) {
      // ✅ Go to Login (remove all previous pages)
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (r) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: NeoAnimatedPage(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: NeoCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const NeoHeaderIcon(icon: Icons.lock_open_rounded),
                      const SizedBox(height: 14),
                      const Text(
                        "Set New Password",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Account: ${widget.email}",
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 18),

                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _pass1,
                              obscureText: _hide1,
                              decoration: InputDecoration(
                                labelText: "New Password",
                                prefixIcon: const Icon(Icons.lock_rounded),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _hide1 = !_hide1),
                                  icon: Icon(_hide1
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_rounded),
                                ),
                              ),
                              validator: (v) {
                                final s = (v ?? "");
                                if (s.isEmpty) return "Password is required";
                                if (s.length < 6) return "Min 6 characters";
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _pass2,
                              obscureText: _hide2,
                              decoration: InputDecoration(
                                labelText: "Confirm Password",
                                prefixIcon: const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _hide2 = !_hide2),
                                  icon: Icon(_hide2
                                      ? Icons.visibility_rounded
                                      : Icons.visibility_off_rounded),
                                ),
                              ),
                              validator: (v) {
                                final s = (v ?? "");
                                if (s.isEmpty) return "Confirm password required";
                                if (s != _pass1.text) return "Passwords do not match";
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                            NeoPrimaryButton(
                              text: "Reset Password",
                              loading: _loading,
                              onPressed: _reset,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: _loading ? null : () => Navigator.pop(context),
                        child: const Text("Back"),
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
