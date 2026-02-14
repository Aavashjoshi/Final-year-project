import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../ui/neo_ui.dart';
import 'reset_password_otp_page.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final (ok, msg) = await AuthService.forgotPassword(email: _email.text);

    if (!mounted) return;
    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

    if (ok) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResetPasswordOtpPage(email: _email.text.trim()),
        ),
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
                      const NeoHeaderIcon(icon: Icons.lock_reset_rounded),
                      const SizedBox(height: 14),
                      const Text(
                        "Forgot Password",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Enter your email to receive a reset OTP code.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 18),

                      Form(
                        key: _formKey,
                        child: TextFormField(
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
                      ),

                      const SizedBox(height: 14),

                      NeoPrimaryButton(
                        text: "Send OTP",
                        loading: _loading,
                        onPressed: _sendOtp,
                      ),

                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: _loading ? null : () => Navigator.pop(context),
                        child: const Text("Back to Login"),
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
