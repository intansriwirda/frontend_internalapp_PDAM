import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_internalapp/config/api_config.dart';
import 'package:flutter_internalapp/models/complaint.dart';

class ComplaintService {
  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<List<Complaint>> getAll() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/complaints'),
      headers: headers,
    );
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Complaint.fromJson(e)).toList();
    }
    throw Exception('Gagal mengambil data complaint');
  }

  static Future<List<Complaint>> getAllAdmin({String? status}) async {
    final headers = await _getHeaders();
    final url = status != null
        ? '${ApiConfig.baseUrl}/complaints/admin/all?status=$status'
        : '${ApiConfig.baseUrl}/complaints/admin/all';
    final response = await http.get(Uri.parse(url), headers: headers);
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => Complaint.fromJson(e)).toList();
    }
    throw Exception('Gagal mengambil data admin complaint');
  }

  static Future<Complaint> create(Complaint complaint) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/complaints'),
      headers: headers,
      body: jsonEncode(complaint.toJson()),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Complaint.fromJson(jsonDecode(response.body));
    }
    throw Exception('Gagal menambah complaint: ${response.statusCode} - ${response.body}');
  }

  static Future<Complaint> updateStatus(
      int id, String status, {String? catatan, String? tanggalPengerjaan}) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/complaints/$id/status'),
      headers: headers,
      body: jsonEncode({
        'status': status,
        'catatan': catatan ?? '',
        'tanggalPengerjaan': tanggalPengerjaan ?? '',
      }),
    );
    if (response.statusCode == 200) {
      return Complaint.fromJson(jsonDecode(response.body));
    }
    throw Exception('Gagal update status complaint');
  }

  static Future<void> uploadImages(int complaintId, List<File> images) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiConfig.baseUrl}/complaints/$complaintId/images'),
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

  static Future<void> delete(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/complaints/$id'),
      headers: headers,
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus complaint');
    }
  }
}