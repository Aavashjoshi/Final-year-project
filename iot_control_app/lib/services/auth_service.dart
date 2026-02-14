import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_config.dart';

class AuthService {
  static const _tokenKey = "token";
  static const _userNameKey = "user_name";
  static const _userEmailKey = "user_email";
  static const _userPhoneKey = "user_phone";

  // ✅ Adjust if needed
  static const Duration _timeout = Duration(seconds: 10);

  // -------------------------
  // ✅ Small HTTP helpers
  // -------------------------
  static Future<http.Response> _post(String path, Map<String, dynamic> body) {
    final url = Uri.parse("${ApiConfig.baseUrl}$path");
    return http
        .post(
          url,
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(body),
        )
        .timeout(_timeout);
  }

  static Future<http.Response> _get(String path, {String? token}) {
    final url = Uri.parse("${ApiConfig.baseUrl}$path");
    return http
        .get(
          url,
          headers: token == null || token.isEmpty
              ? {}
              : {"Authorization": "Bearer $token"},
        )
        .timeout(_timeout);
  }

  static String _messageFrom(Map<String, dynamic> data, String fallback) {
    final m = data["message"];
    if (m == null) return fallback;
    return m.toString();
    }

  static Map<String, dynamic> _safeJson(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {};
    } catch (_) {
      return {};
    }
  }

  static String _err(Object e) {
    final s = e.toString().toLowerCase();
    if (s.contains("timed out") || s.contains("timeout")) {
      return "Request timeout. Check WiFi/Server.";
    }
    if (s.contains("socketexception") ||
        s.contains("connection refused") ||
        s.contains("failed host lookup") ||
        s.contains("network")) {
      return "Cannot connect to server. Check IP/Port/WiFi.";
    }
    return "Network error: $e";
  }

  // ✅ LOGIN
  static Future<(bool, String)> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _post("/api/auth/login", {
        "email": email.trim(),
        "password": password,
      });

      final data = _safeJson(res.body);

      if (res.statusCode == 200) {
        final token = (data["token"] ?? "").toString();
        final user = (data["user"] is Map) ? data["user"] as Map : {};

        final name = (user["name"] ?? "").toString();
        final userEmail = (user["email"] ?? "").toString();
        final phone = (user["phone"] ?? "").toString();

        if (token.isEmpty) return (false, "Token not received from server");

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, token);
        await prefs.setString(_userNameKey, name);
        await prefs.setString(_userEmailKey, userEmail);
        await prefs.setString(_userPhoneKey, phone);

        return (true, _messageFrom(data, "Login successful"));
      }

      // if server sends message
      final fallback = res.statusCode >= 500
          ? "Server error. Try again."
          : "Login failed";
      return (false, _messageFrom(data, fallback));
    } catch (e) {
      return (false, _err(e));
    }
  }

  // ✅ REGISTER (send OTP)
  static Future<(bool, String)> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final res = await _post("/api/auth/register", {
        "name": name.trim(),
        "email": email.trim(),
        "phone": phone.trim(),
        "password": password,
      });

      final data = _safeJson(res.body);

      if (res.statusCode == 201) {
        return (true, _messageFrom(data, "OTP sent"));
      }

      final fallback = res.statusCode >= 500
          ? "Server error. Try again."
          : "Registration failed";
      return (false, _messageFrom(data, fallback));
    } catch (e) {
      return (false, _err(e));
    }
  }

  // ✅ VERIFY OTP (signup)
  static Future<(bool, String)> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final res = await _post("/api/auth/verify-otp", {
        "email": email.trim(),
        "otp": otp.trim(),
      });

      final data = _safeJson(res.body);

      if (res.statusCode == 200) {
        return (true, _messageFrom(data, "Email verified"));
      }

      final fallback =
          res.statusCode >= 500 ? "Server error. Try again." : "Invalid OTP";
      return (false, _messageFrom(data, fallback));
    } catch (e) {
      return (false, _err(e));
    }
  }

  // ✅ RESEND OTP (signup)
  static Future<(bool, String)> resendOtp({required String email}) async {
    try {
      final res = await _post("/api/auth/resend-otp", {
        "email": email.trim(),
      });

      final data = _safeJson(res.body);

      if (res.statusCode == 200) {
        return (true, _messageFrom(data, "OTP resent"));
      }

      final fallback =
          res.statusCode >= 500 ? "Server error. Try again." : "Resend failed";
      return (false, _messageFrom(data, fallback));
    } catch (e) {
      return (false, _err(e));
    }
  }

  // ✅ FORGOT PASSWORD (send reset OTP)
  static Future<(bool, String)> forgotPassword({required String email}) async {
    try {
      final res = await _post("/api/auth/forgot-password", {
        "email": email.trim(),
      });

      final data = _safeJson(res.body);

      if (res.statusCode == 200) {
        return (true, _messageFrom(data, "OTP sent"));
      }

      final fallback =
          res.statusCode >= 500 ? "Server error. Try again." : "Request failed";
      return (false, _messageFrom(data, fallback));
    } catch (e) {
      return (false, _err(e));
    }
  }

  // ✅ RESEND RESET OTP
  static Future<(bool, String)> resendResetOtp({required String email}) async {
    try {
      final res = await _post("/api/auth/resend-reset-otp", {
        "email": email.trim(),
      });

      final data = _safeJson(res.body);

      if (res.statusCode == 200) {
        return (true, _messageFrom(data, "Reset OTP resent"));
      }

      final fallback =
          res.statusCode >= 500 ? "Server error. Try again." : "Resend failed";
      return (false, _messageFrom(data, fallback));
    } catch (e) {
      return (false, _err(e));
    }
  }

  // ✅ VERIFY RESET OTP
  static Future<(bool, String)> verifyResetOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final res = await _post("/api/auth/verify-reset-otp", {
        "email": email.trim(),
        "otp": otp.trim(),
      });

      final data = _safeJson(res.body);

      if (res.statusCode == 200) {
        return (true, _messageFrom(data, "OTP verified"));
      }

      final fallback =
          res.statusCode >= 500 ? "Server error. Try again." : "Invalid OTP";
      return (false, _messageFrom(data, fallback));
    } catch (e) {
      return (false, _err(e));
    }
  }

  // ✅ RESET PASSWORD
  static Future<(bool, String)> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final res = await _post("/api/auth/reset-password", {
        "email": email.trim(),
        "otp": otp.trim(),
        "newPassword": newPassword,
      });

      final data = _safeJson(res.body);

      if (res.statusCode == 200) {
        return (true, _messageFrom(data, "Password reset successful"));
      }

      final fallback =
          res.statusCode >= 500 ? "Server error. Try again." : "Reset failed";
      return (false, _messageFrom(data, fallback));
    } catch (e) {
      return (false, _err(e));
    }
  }

  // ✅ VERIFY TOKEN
  static Future<bool> verifyToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token == null || token.isEmpty) return false;

      final res = await _get("/api/auth/me", token: token);
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ✅ LOGOUT
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userEmailKey);
    await prefs.remove(_userPhoneKey);
  }

  // ✅ GET TOKEN
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // ✅ GET USER NAME
  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey) ?? "";
  }

  // ✅ GET USER EMAIL
  static Future<String> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey) ?? "";
  }

  // ✅ GET USER PHONE
  static Future<String> getUserPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userPhoneKey) ?? "";
  }

  // ✅ FETCH ME (optional)
  static Future<Map<String, dynamic>> fetchMe() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_tokenKey);
      if (token == null || token.isEmpty) return {};

      final res = await _get("/api/auth/me", token: token);
      if (res.statusCode == 200) return _safeJson(res.body);
      return {};
    } catch (_) {
      return {};
    }
  }
}
