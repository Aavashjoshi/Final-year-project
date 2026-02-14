import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/auth_service.dart';
import '../utils/app_popup.dart';

class OtpVerifyPage extends StatefulWidget {
  final String email;
  const OtpVerifyPage({super.key, required this.email});

  @override
  State<OtpVerifyPage> createState() => _OtpVerifyPageState();
}

class _OtpVerifyPageState extends State<OtpVerifyPage> {
  final List<TextEditingController> _ctrl =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focus = List.generate(6, (_) => FocusNode());

  bool _loading = false;

  Timer? _timer;
  int _secondsLeft = 60;

  String get _otp => _ctrl.map((c) => c.text.trim()).join();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus[0].requestFocus();
    });
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _ctrl) {
      c.dispose();
    }
    for (final f in _focus) {
      f.dispose();
    }
    super.dispose();
  }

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

  void _onChanged(int i, String v) {
    // keep only last char if pasted
    if (v.length > 1) {
      _ctrl[i].text = v.substring(v.length - 1);
      _ctrl[i].selection = TextSelection.fromPosition(
        TextPosition(offset: _ctrl[i].text.length),
      );
    }

    if (_ctrl[i].text.isNotEmpty) {
      if (i < 5) {
        _focus[i + 1].requestFocus();
      } else {
        FocusScope.of(context).unfocus();
      }
    }
  }

  void _onBackspace(int i) {
    if (_ctrl[i].text.isEmpty && i > 0) {
      _focus[i - 1].requestFocus();
      _ctrl[i - 1].selection = TextSelection.fromPosition(
        TextPosition(offset: _ctrl[i - 1].text.length),
      );
    }
  }

  Future<void> _verify() async {
    final otp = _otp;

    if (otp.length != 6) {
      _showInfo("Please enter 6-digit OTP");
      return;
    }

    setState(() => _loading = true);

    final (ok, message) = await AuthService.verifyOtp(
      email: widget.email,
      otp: otp,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (ok) {
      _showSuccess(message);
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } else {
      _showError(message);
    }
  }

  Future<void> _resend() async {
    if (_secondsLeft != 0) return;

    setState(() => _loading = true);

    final (ok, message) = await AuthService.resendOtp(email: widget.email);

    if (!mounted) return;
    setState(() => _loading = false);

    if (ok) {
      _showSuccess(message);
      _startTimer();
    } else {
      _showError(message);
    }
  }

  String _formatTime(int s) {
    final m = (s ~/ 60);
    final sec = (s % 60).toString().padLeft(2, '0');
    return "$m:$sec";
  }

  // ✅ width removed so 6 boxes always fit in one line
  Widget _otpBox(int i) {
    return SizedBox(
      height: 56,
      child: Focus(
        onKeyEvent: (_, e) {
          if (e is KeyDownEvent &&
              e.logicalKey == LogicalKeyboardKey.backspace) {
            _onBackspace(i);
          }
          return KeyEventResult.ignored;
        },
        child: TextField(
          controller: _ctrl[i],
          focusNode: _focus[i],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          maxLength: 1,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(1),
          ],
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            counterText: "",
            filled: true,
            fillColor: const Color(0xFFEFF3F8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (v) => _onChanged(i, v),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resendEnabled = !_loading && _secondsLeft == 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 18,
                bottom: MediaQuery.of(context).viewInsets.bottom + 18,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 22,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                            color: Colors.black.withOpacity(0.08),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 86,
                            height: 86,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF3C7),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: const Icon(
                              Icons.lock_rounded,
                              size: 46,
                              color: Color(0xFFE0A800),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            "Enter OTP Code",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "We sent a 6-digit verification code to\n${widget.email}",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.black54,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 18),

                          // ✅ ALWAYS ONE LINE OTP
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(
                              6,
                              (i) => Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                                  child: _otpBox(i),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          TextButton(
                            onPressed: resendEnabled ? _resend : null,
                            child: Text(
                              "Resend Code",
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: resendEnabled
                                    ? Colors.black87
                                    : Colors.black38,
                              ),
                            ),
                          ),
                          Text(
                            _secondsLeft == 0
                                ? "You can resend now"
                                : "Resend code in ${_formatTime(_secondsLeft)}",
                            style: TextStyle(
                              fontSize: 13,
                              color: _secondsLeft == 0
                                  ? Colors.green
                                  : Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 14),

                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _verify,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF22C55E),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: _loading
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      "Verify Code",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 8),

                          TextButton(
                            onPressed:
                                _loading ? null : () => Navigator.pop(context),
                            child: const Text("Back to Login"),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
