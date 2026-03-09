class Aplikasi {
  final int id;
  final String namaAplikasi;

  Aplikasi({required this.id, required this.namaAplikasi});

  factory Aplikasi.fromJson(Map<String, dynamic> json) {
    return Aplikasi(
      id: json['id'] as int? ?? 0,
      namaAplikasi: (json['namaAplikasi'] as String?) ?? 'Unknown',
    );
  }
}
