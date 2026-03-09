import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_internalapp/config/api_config.dart';
import 'package:flutter_internalapp/models/infrastructure_repair.dart';

class InfrastructureService {
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<InfrastructureRepair>> getAll({String? status}) async {
    final headers = await _getHeaders();
    final url = status != null
        ? '${ApiConfig.baseUrl}/infrastructure-repairs?status=$status'
        : '${ApiConfig.baseUrl}/infrastructure-repairs';

    final response = await http.get(Uri.parse(url), headers: headers);
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => InfrastructureRepair.fromJson(e)).toList();
    }
    throw Exception('Gagal mengambil data');
  }

  static Future<List<InfrastructureRepair>> getAllAdmin({String? status}) async {
    final headers = await _getHeaders();
    final url = status != null
        ? '${ApiConfig.baseUrl}/infrastructure-repairs/admin/all?status=$status'
        : '${ApiConfig.baseUrl}/infrastructure-repairs/admin/all';

    final response = await http.get(Uri.parse(url), headers: headers);
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => InfrastructureRepair.fromJson(e)).toList();
    }
    throw Exception('Gagal mengambil data admin');
  }

  static Future<InfrastructureRepair> create(InfrastructureRepair repair) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/infrastructure-repairs'),
      headers: headers,
      body: jsonEncode(repair.toJson()),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return InfrastructureRepair.fromJson(jsonDecode(response.body));
    }
    throw Exception('Gagal menambah data: ${response.statusCode} - ${response.body}');
  }

  static Future<InfrastructureRepair> updateStatus(
      int id, String status, {String? catatan, String? tanggalPengerjaan}) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/infrastructure-repairs/$id/status'),
      headers: headers,
      body: jsonEncode({
        'status': status,
        'catatan': catatan ?? '',
        'tanggalPengerjaan': tanggalPengerjaan ?? '',
      }),
    );
    if (response.statusCode == 200) {
      return InfrastructureRepair.fromJson(jsonDecode(response.body));
    }
    throw Exception('Gagal update status');
  }

  static Future<void> uploadImages(int repairId, List<File> images) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/infrastructure-repairs/$repairId/images'),
    );
    request.headers['Authorization'] = 'Bearer $token';

    for (File image in images) {
      request.files.add(await http.MultipartFile.fromPath('images', image.path));
    }

    final response = await request.send();
    if (response.statusCode != 200) {
      throw Exception('Gagal upload image');
    }
  }

  static Future<List<InfrastructureStatusHistory>> getHistory(int repairId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/infrastructure-repairs/$repairId/history'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => InfrastructureStatusHistory.fromJson(e)).toList();
    }
    throw Exception('Gagal mengambil histori');
  }

  static Future<void> delete(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/infrastructure-repairs/$id'),
      headers: headers,
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus data');
    }
  }
}