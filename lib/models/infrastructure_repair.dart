import 'package:flutter_internalapp/models/divisi.dart';

class InfrastructureImage {
  final int? id;
  final String fileName;
  final String filePath;

  InfrastructureImage({this.id, required this.fileName, required this.filePath});

  factory InfrastructureImage.fromJson(Map<String, dynamic> json) {
    return InfrastructureImage(
      id: json['id'] as int?,
      fileName: (json['fileName'] as String?) ?? '',
      filePath: (json['filePath'] as String?) ?? '',
    );
  }
}

class InfrastructureStatusHistory {
  final int? id;
  final String? statusLama;
  final String statusBaru;
  final String? catatan;
  final String? changedBy;
  final DateTime? changedAt;

  InfrastructureStatusHistory({
    this.id,
    this.statusLama,
    required this.statusBaru,
    this.catatan,
    this.changedBy,
    this.changedAt,
  });

  factory InfrastructureStatusHistory.fromJson(Map<String, dynamic> json) {
    return InfrastructureStatusHistory(
      id: json['id'] as int?,
      statusLama: json['statusLama'] as String?,
      statusBaru: (json['statusBaru'] as String?) ?? '',
      catatan: json['catatan'] as String?,
      changedBy: json['changedBy'] != null ? json['changedBy']['nama'] as String? : null,
      changedAt: json['changedAt'] != null ? DateTime.tryParse(json['changedAt'].toString()) : null,
    );
  }
}

class InfrastructureRepair {
  final int? id;
  final Divisi divisi;
  final String namaPelapor;
  final String? emailPelapor;
  final String kategori;
  final String deskripsi;
  final String status;
  final DateTime? tanggalPengerjaan;
  final DateTime? createdAt;
  final List<InfrastructureImage> images;

  InfrastructureRepair({
    this.id,
    required this.divisi,
    required this.namaPelapor,
    this.emailPelapor,
    required this.kategori,
    required this.deskripsi,
    this.status = 'PENDING',
    this.tanggalPengerjaan,
    this.createdAt,
    this.images = const [],
  });

  factory InfrastructureRepair.fromJson(Map<String, dynamic> json) {
    return InfrastructureRepair(
      id: json['id'] as int?,
      divisi: json['divisi'] != null
          ? Divisi.fromJson(json['divisi'] as Map<String, dynamic>)
          : Divisi(id: 0, namaDivisi: 'Unknown'),
      namaPelapor: (json['namaPelapor'] as String?) ?? '',
      emailPelapor: json['emailPelapor'] as String?,
      kategori: (json['kategori'] as String?) ?? '',
      deskripsi: (json['deskripsi'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'PENDING',
      tanggalPengerjaan: json['tanggalPengerjaan'] != null
          ? DateTime.tryParse(json['tanggalPengerjaan'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      images: json['images'] != null
          ? (json['images'] as List).map((e) => InfrastructureImage.fromJson(e)).toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'divisi': {'id': divisi.id},
      'kategori': kategori,
      'deskripsi': deskripsi,
    };
  }
}