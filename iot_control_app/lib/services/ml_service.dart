import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class MlService {
  static Future<double> predictEnergy(Map<String, dynamic> body) async {
    final url = Uri.parse("${ApiConfig.mlBaseUrl}/predict/energy");

    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    if (res.statusCode != 200) {
      throw Exception("ML API Error ${res.statusCode}: ${res.body}");
    }

    final json = jsonDecode(res.body);
    return (json["prediction"] as num).toDouble();
  }
}
