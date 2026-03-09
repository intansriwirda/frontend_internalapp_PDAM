import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_internalapp/config/api_config.dart';
import 'package:flutter_internalapp/models/request_account.dart';

class RequestAccountService {
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<RequestAccount>> getAll() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/request-accounts'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => RequestAccount.fromJson(e)).toList();
    }
    throw Exception('Gagal mengambil data request account');
  }

  static Future<List<RequestAccount>> getAllAdmin({String? status}) async {
    final headers = await _getHeaders();
    final url = status != null
        ? '${ApiConfig.baseUrl}/request-accounts/admin/all?status=$status'
        : '${ApiConfig.baseUrl}/request-accounts/admin/all';
    final response = await http.get(Uri.parse(url), headers: headers);
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => RequestAccount.fromJson(e)).toList();
    }
    throw Exception('Gagal mengambil data admin request account');
  }

  // Tambah parameter files opsional
  static Future<RequestAccount> create(RequestAccount request, {List<File>? files}) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    // Kalau ada file PDF, pakai multipart
    if (files != null && files.isNotEmpty) {
      var multiRequest = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/request-accounts'),
      );
      multiRequest.headers['Authorization'] = 'Bearer $token';
      multiRequest.fields['data'] = jsonEncode(request.toJson());

      for (File file in files) {
        multiRequest.files.add(await http.MultipartFile.fromPath('files', file.path));
      }

      final streamedResponse = await multiRequest.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return RequestAccount.fromJson(jsonDecode(response.body));
      }
      throw Exception('Gagal menambah request account: ${response.statusCode} - ${response.body}');
    }

    // Kalau tidak ada file, pakai JSON biasa
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/request-accounts'),
      headers: headers,
      body: jsonEncode(request.toJson()),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return RequestAccount.fromJson(jsonDecode(response.body));
    }
    throw Exception('Gagal menambah request account: ${response.statusCode} - ${response.body}');
  }

  static Future<RequestAccount> updateStatus(
      int id, String status, {String? catatan, String? tanggalPengerjaan}) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/request-accounts/$id/status'),
      headers: headers,
      body: jsonEncode({
        'status': status,
        'catatan': catatan ?? '',
        'tanggalPengerjaan': tanggalPengerjaan ?? '',
      }),
    );
    if (response.statusCode == 200) {
      return RequestAccount.fromJson(jsonDecode(response.body));
    }
    throw Exception('Gagal update status request account');
  }

  static Future<void> delete(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/request-accounts/$id'),
      headers: headers,
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus request account');
    }
  }
}