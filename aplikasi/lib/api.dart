import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class Api {
  static String server = kIsWeb ? 'http://127.0.0.1:8000' : 'http://10.0.2.2:8000';
  static String? token;
  static Future<dynamic> send(String method, String path, [Map? body]) async {
    final req = http.Request(method, Uri.parse('$server/api$path'))
      ..headers.addAll({'Accept': 'application/json', 'Content-Type': 'application/json', if (token != null) 'Authorization': 'Bearer $token'});
    if (body != null) req.body = jsonEncode(body);
    late http.Response res;
    try {
      res = await http.Response.fromStream(await req.send().timeout(const Duration(seconds: 10)));
    } catch (_) {
      throw 'Server tidak terjangkau. Cek alamat dan pastikan Laravel menyala.';
    }
    dynamic data;
    try {
      data = res.body.isEmpty ? null : jsonDecode(res.body);
    } on FormatException {
      throw 'Jawaban server tidak dikenali (${res.statusCode}). Cek alamat server.';
    }
    if (res.statusCode >= 300) throw data?['message'] ?? 'Error ${res.statusCode}';
    return data;
  }
}
