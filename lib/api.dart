import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'models.dart';

class OptsamApi {
  // Same intelligence/backend used by https://optsam-fundus.vercel.app
  static const String baseUrl = 'https://retinaai-pro-api.onrender.com';

  static Future<bool> checkHealth() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/api/health')).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return false;
      final data = jsonDecode(res.body);
      if (data is Map && data['model_loaded'] == true) return true;
      if (data is Map && (data['status']?.toString().toLowerCase() == 'ok')) return true;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<AnalyzeResult> analyzeImage(File file) async {
    final uri = Uri.parse('$baseUrl/api/analyze');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamed = await request.send().timeout(const Duration(seconds: 90));
    final body = await streamed.stream.bytesToString();

    Map<String, dynamic> json;
    try {
      json = jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception('Jibu la server halikueleweka. Tafadhali jaribu tena.');
    }

    if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
      final msg = json['message'] ?? json['detail'] ?? json['error'] ?? 'Hitilafu ya uchambuzi.';
      throw Exception(msg.toString());
    }

    return AnalyzeResult.fromJson(json);
  }
}
