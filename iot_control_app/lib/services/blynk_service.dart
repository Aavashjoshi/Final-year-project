import 'dart:async';
import 'package:http/http.dart' as http;

class BlynkService {
  // ✅ Your Blynk device token
  static const String token = "82mHg-F4rph0527Fev74F37qLsYNvPQD";

  // ✅ Timeout to avoid hanging UI
  static const Duration _timeout = Duration(seconds: 6);

  // ✅ Base URL
  static const String _base = "https://blynk.cloud/external/api";

  /// ✅ Check if hardware (ESP32) is ONLINE or OFFLINE
  static Future<bool> isHardwareConnected() async {
    final url = Uri.parse("$_base/isHardwareConnected?token=$token");

    try {
      final res = await http.get(url).timeout(_timeout);

      if (res.statusCode != 200) {
        throw Exception(
            "Blynk hw status failed (${res.statusCode}): ${res.body}");
      }

      return res.body.trim().toLowerCase() == "true";
    } on TimeoutException {
      throw Exception("Blynk hw check timeout. Check internet / Blynk server.");
    } catch (e) {
      throw Exception("Blynk hw check error: $e");
    }
  }

  /// ✅ Write value to virtual pin (example: "V16", 1)
  static Future<void> writePin(String vPin, int value) async {
    final url = Uri.parse("$_base/update?token=$token&$vPin=$value");

    try {
      final res = await http.get(url).timeout(_timeout);

      if (res.statusCode != 200) {
        throw Exception("Blynk write failed (${res.statusCode}): ${res.body}");
      }
    } on TimeoutException {
      throw Exception("Blynk write timeout. Check internet / Blynk server.");
    } catch (e) {
      throw Exception("Blynk write error: $e");
    }
  }

  /// ✅ Read INT value from virtual pin (example: "V12")
  static Future<int> readPin(String vPin) async {
    final url = Uri.parse("$_base/get?token=$token&$vPin");

    try {
      final res = await http.get(url).timeout(_timeout);

      if (res.statusCode != 200) {
        throw Exception("Blynk read failed (${res.statusCode}): ${res.body}");
      }

      return _parseBlynkInt(res.body);
    } on TimeoutException {
      throw Exception("Blynk read timeout. Check internet / Blynk server.");
    } catch (e) {
      throw Exception("Blynk read error: $e");
    }
  }

  /// ✅ Read STRING value from virtual pin (example: "V11" Smoke Status)
  /// This FIXES your error: readStringPin not defined
  static Future<String> readStringPin(String vPin) async {
    final url = Uri.parse("$_base/get?token=$token&$vPin");

    try {
      final res = await http.get(url).timeout(_timeout);

      if (res.statusCode != 200) {
        throw Exception(
            "Blynk readString failed (${res.statusCode}): ${res.body}");
      }

      return _parseBlynkString(res.body);
    } on TimeoutException {
      throw Exception("Blynk readString timeout. Check internet / Blynk server.");
    } catch (e) {
      throw Exception("Blynk readString error: $e");
    }
  }

  /// ✅ Parses Blynk INT values like: ["1"] or ["0"] or "1"
  static int _parseBlynkInt(String body) {
    var s = body.trim();
    s = s.replaceAll('[', '').replaceAll(']', '').replaceAll('"', '').trim();

    if (s.contains(',')) {
      s = s.split(',').first.trim();
    }

    return int.tryParse(s) ?? 0;
  }

  /// ✅ Parses Blynk STRING values like: ["WARMING UP..."] or ["SMOKE DETECTED"]
  static String _parseBlynkString(String body) {
    var s = body.trim();
    s = s.replaceAll('[', '').replaceAll(']', '').trim();

    // remove surrounding quotes if present
    if (s.startsWith('"') && s.endsWith('"') && s.length >= 2) {
      s = s.substring(1, s.length - 1);
    }

    return s.trim();
  }
}
