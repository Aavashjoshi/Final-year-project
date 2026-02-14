import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  bool _hidePass = true;
  bool _hideConfirm = true;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  // ✅ email: proper format + block numeric-only domain like 123@123.com
  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return "Enter email";
    final email = v.trim().toLowerCase();

    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(email)) return "Enter valid email";

    final domain = email.split('@').last; // 123.com
    final domainName = domain.split('.').first; // 123
    if (RegExp(r'^[0-9]+$').hasMatch(domainName)) {
      return "Enter a genuine email";
    }

    return null;
  }

  // ✅ phone: only digits, 10 digits, starts with 9
  String? _validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return "Enter phone number";
    final s = v.trim();

    if (!RegExp(r'^[0-9]+$').hasMatch(s)) return "Only numbers allowed";
    if (s.length != 10) return "Phone must be 10 digits";
    if (!s.startsWith("9")) return "Phone must start with 9";
    return null;
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final (ok, msg) = await AuthService.register(
      name: _name.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(), // ✅ IMPORTANT: send phone
      password: _pass.text.trim(),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

    if (ok) {
      // ✅ go directly to OTP page
      Navigator.pushNamed(
        context,
        "/otp",
        arguments: _email.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 8,
              shadowColor: Colors.black12,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ✅ top icon (same style as login)
                    Container(
                      height: 80,
                      width: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5E9B9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.person_add_alt_1_rounded,
                        size: 40,
                        color: Color(0xFFB08900),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Create Account",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Signup to control your NeoHouse devices",
                      style: TextStyle(color: Colors.black54),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 24),

                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // ✅ name
                          TextFormField(
                            controller: _name,
                            decoration: const InputDecoration(
                              hintText: "Full Name",
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (v) {
                              final s = (v ?? "").trim();
                              if (s.isEmpty) return "Enter name";
                              if (s.length < 2) return "Enter full name";
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          // ✅ email
                          TextFormField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              hintText: "Email",
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: _validateEmail,
                          ),

                          const SizedBox(height: 16),

                          // ✅ phone
                          TextFormField(
                            controller: _phone,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: "Phone Number",
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            validator: _validatePhone,
                          ),

                          const SizedBox(height: 16),

                          // ✅ password
                          TextFormField(
                            controller: _pass,
                            obscureText: _hidePass,
                            decoration: InputDecoration(
                              hintText: "Password",
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _hidePass = !_hidePass),
                                icon: Icon(_hidePass
                                    ? Icons.visibility_off
                                    : Icons.visibility),
                              ),
                            ),
                            validator: (v) {
                              final s = (v ?? "");
                              if (s.isEmpty) return "Enter password";
                              if (s.length < 6) return "Min 6 characters";
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          // ✅ confirm password
                          TextFormField(
                            controller: _confirm,
                            obscureText: _hideConfirm,
                            decoration: InputDecoration(
                              hintText: "Confirm Password",
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                onPressed: () =>
                                    setState(() => _hideConfirm = !_hideConfirm),
                                icon: Icon(_hideConfirm
                                    ? Icons.visibility_off
                                    : Icons.visibility),
                              ),
                            ),
                            validator: (v) {
                              final s = (v ?? "");
                              if (s.isEmpty) return "Confirm your password";
                              if (s != _pass.text) return "Passwords do not match";
                              return null;
                            },
                          ),

                          const SizedBox(height: 22),

                          // ✅ button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _signup,
                              child: _loading
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text("Create account"),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Already have account? "),
                        GestureDetector(
                          onTap: _loading ? null : () => Navigator.pop(context),
                          child: const Text(
                            "Login",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF6D5AE6),
                            ),
                          ),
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
    );
  }
}
