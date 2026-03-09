import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_internalapp/config/api_config.dart';
import 'package:flutter_internalapp/models/divisi.dart';

class DivisiService {
  static Future<List<Divisi>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/divisi'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Divisi.fromJson(e)).toList();
    }
    throw Exception('Gagal mengambil data divisi');
  }
}