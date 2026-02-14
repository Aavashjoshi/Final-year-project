import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../utils/app_popup.dart';
import 'new_password_page.dart';
import 'login_screen.dart';

class ResetPasswordOtpPage extends StatefulWidget {
  final String email;
  const ResetPasswordOtpPage({super.key, required this.email});

  @override
  State<ResetPasswordOtpPage> createState() => _ResetPasswordOtpPageState();
}

class _ResetPasswordOtpPageState extends State<ResetPasswordOtpPage> {
  final _otpCtrl = TextEditingController();
  final FocusNode _otpFocus = FocusNode();

  bool _loading = false;

  Timer? _timer;
  int _seconds = 60;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 60);

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_seconds <= 1) {
        t.cancel();
        setState(() => _seconds = 0);
      } else {
        setState(() => _seconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpCtrl.dispose();
    _otpFocus.dispose();
    super.dispose();
  }

  // ✅ POPUP instead of snackbar
  void _showInfo(String msg) {
    FocusScope.of(context).unfocus();
    AppPopup.info(msg);
  }

  void _showSuccess(String msg) {
    FocusScope.of(context).unfocus();
    AppPopup.success(msg);
  }

  void _showError(String msg) {
    FocusScope.of(context).unfocus();
    AppPopup.error(msg);
  }

  String get _timeText => "0:${_seconds.toString().padLeft(2, '0')}";

  Future<void> _verifyOtp() async {
    final otp = _otpCtrl.text.trim();
    if (otp.length != 6) {
      _showInfo("Enter 6-digit OTP");
      return;
    }

    setState(() => _loading = true);

    final (ok, message) = await AuthService.verifyResetOtp(
      email: widget.email,
      otp: otp,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (ok) {
      _showSuccess(message);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => NewPasswordPage(email: widget.email, otp: otp),
        ),
      );
    } else {
      _showError(message);
    }
  }

  Future<void> _resendOtp() async {
    if (_seconds > 0) return;

    setState(() => _loading = true);

    final (ok, message) = await AuthService.resendResetOtp(email: widget.email);

    if (!mounted) return;
    setState(() => _loading = false);

    if (ok) {
      _showSuccess(message);
      _startTimer();
    } else {
      _showError(message);
    }
  }

  // ✅ OTP boxes (kept your design)
  Widget _otpBoxes() {
    final otp = _otpCtrl.text.trim();

    return GestureDetector(
      onTap: () => FocusScope.of(context).requestFocus(_otpFocus),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: List.generate(6, (i) {
              final char = (i < otp.length) ? otp[i] : "";
              final bool isActive = i == otp.length && otp.length < 6;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: 44,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isActive
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFFE5E7EB),
                    width: 1.4,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  char.isEmpty ? "" : "•",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),
              );
            }),
          ),

          // hidden input captures typing
          Opacity(
            opacity: 0.01,
            child: SizedBox(
              width: 320,
              child: TextField(
                focusNode: _otpFocus,
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                autofocus: true,
                maxLength: 6,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _loading ? null : _verifyOtp(),
                decoration: const InputDecoration(
                  counterText: "",
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canResend = _seconds == 0 && !_loading;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: MediaQuery.of(context).viewInsets.bottom + 18,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                      color: Colors.black.withOpacity(0.08),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3C6),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.lock_rounded,
                        size: 34,
                        color: Color(0xFFB58900),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Enter OTP Code",
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "We sent a 6-digit verification code to\n${widget.email}",
                      textAlign: TextAlign.center,
                      style:
                          const TextStyle(color: Colors.black54, height: 1.35),
                    ),
                    const SizedBox(height: 18),
                    _otpBoxes(),
                    const SizedBox(height: 18),

                    TextButton(
                      onPressed: canResend ? _resendOtp : null,
                      child: const Text(
                        "Resend Code",
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      _seconds == 0
                          ? "You can resend now"
                          : "Resend code in $_timeText",
                      style: const TextStyle(color: Colors.black54),
                    ),

                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _verifyOtp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4CAF50),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                "Verify Code",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextButton(
                      onPressed: _loading
                          ? null
                          : () {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const LoginScreen()),
                                (r) => false,
                              );
                            },
                      child: const Text("Back to Login"),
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
