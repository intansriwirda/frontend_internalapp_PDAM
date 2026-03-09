import 'package:flutter_internalapp/models/aplikasi.dart';
import 'package:flutter_internalapp/models/divisi.dart';

class ComplaintImage {
  final int? id;
  final String fileName;
  final String filePath;

  ComplaintImage({
    this.id,
    required this.fileName,
    required this.filePath,
  });

  factory ComplaintImage.fromJson(Map<String, dynamic> json) {
    return ComplaintImage(
      id: json['id'] as int?,
      fileName: (json['fileName'] as String?) ?? '',
      filePath: (json['filePath'] as String?) ?? '',
    );
  }
}

class Complaint {
  final int? id;
  final Aplikasi aplikasi;
  final Divisi divisi;
  final String namaPelapor;
  final String permasalahan;
  final String? status;
  final DateTime? createdAt;
  final DateTime? tanggalPengerjaan;
  final List<ComplaintImage> images;

  Complaint({
    this.id,
    required this.aplikasi,
    required this.divisi,
    required this.namaPelapor,
    required this.permasalahan,
    this.status,
    this.createdAt,
    this.tanggalPengerjaan,
    this.images = const [],
  });

  factory Complaint.fromJson(Map<String, dynamic> json) {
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

    return Complaint(
      id: json['id'] as int?,
      aplikasi: json['aplikasi'] != null
          ? Aplikasi.fromJson(json['aplikasi'] as Map<String, dynamic>)
          : Aplikasi(id: 0, namaAplikasi: 'Unknown'),
      divisi: json['divisi'] != null
          ? Divisi.fromJson(json['divisi'] as Map<String, dynamic>)
          : Divisi(id: 0, namaDivisi: 'Unknown'),
      namaPelapor: (json['namaPelapor'] as String?) ?? '',
      permasalahan: (json['permasalahan'] as String?) ?? '',
      status: json['status'] as String?,
      createdAt: parsedDate,
      tanggalPengerjaan: parsedTanggalPengerjaan,
      images: json['images'] != null
          ? (json['images'] as List).map((e) => ComplaintImage.fromJson(e)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'aplikasi': {'id': aplikasi.id},
      'divisi': {'id': divisi.id},
      'namaPelapor': namaPelapor,
      'permasalahan': permasalahan,
    };
  }
}