class Divisi {
  final int id;
  final String namaDivisi;

  Divisi({required this.id, required this.namaDivisi});

  factory Divisi.fromJson(Map<String, dynamic> json) {
    return Divisi(
      id: json['id'] as int? ?? 0,
      namaDivisi: (json['namaDivisi'] as String?) ?? 'Unknown',
    );
  }
}
