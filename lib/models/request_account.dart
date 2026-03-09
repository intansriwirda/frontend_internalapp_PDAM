import 'package:flutter_internalapp/models/aplikasi.dart';
import 'package:flutter_internalapp/models/divisi.dart';

class RequestAccount {
  final int? id;
  final Aplikasi aplikasi;
  final Divisi divisi;
  final String namaPemohon;
  final String emailPemohon;
  final String? catatan;
  final String? status;
  final DateTime? createdAt;
  final DateTime? tanggalPengerjaan;

  RequestAccount({
    this.id,
    required this.aplikasi,
    required this.divisi,
    required this.namaPemohon,
    required this.emailPemohon,
    this.catatan,
    this.status,
    this.createdAt,
    this.tanggalPengerjaan,
  });

  factory RequestAccount.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    if (json['createdAt'] != null) {
      try {
        parsedDate = DateTime.parse(json['createdAt'].toString());
      } catch (e) {
        parsedDate = null;
      }
    }

    DateTime? parsedTanggalPengerjaan;
    if (json['tanggalPengerjaan'] != null) {
      try {
        parsedTanggalPengerjaan = DateTime.parse(json['tanggalPengerjaan'].toString());
      } catch (e) {
        parsedTanggalPengerjaan = null;
      }
    }

    return RequestAccount(
      id: json['id'] as int?,
      aplikasi: json['aplikasi'] != null
          ? Aplikasi.fromJson(json['aplikasi'] as Map<String, dynamic>)
          : Aplikasi(id: 0, namaAplikasi: 'Unknown'),
      divisi: json['divisi'] != null
          ? Divisi.fromJson(json['divisi'] as Map<String, dynamic>)
          : Divisi(id: 0, namaDivisi: 'Unknown'),
      namaPemohon: (json['namaPemohon'] as String?) ?? '',
      emailPemohon: (json['emailPemohon'] as String?) ?? '',
      catatan: json['catatan'] as String?,
      status: json['status'] as String?,
      createdAt: parsedDate,
      tanggalPengerjaan: parsedTanggalPengerjaan,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'aplikasi': {'id': aplikasi.id},
      'divisi': {'id': divisi.id},
      'namaPemohon': namaPemohon,
      'emailPemohon': emailPemohon,
      'catatan': catatan,
    };
  }
}