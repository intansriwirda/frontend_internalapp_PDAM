import 'package:flutter/material.dart';
import 'package:flutter_internalapp/config/api_config.dart';
import 'package:flutter_internalapp/models/infrastructure_repair.dart';
import 'package:flutter_internalapp/services/infrastructure_service.dart';

class InfrastructureDetailScreen extends StatefulWidget {
  final InfrastructureRepair repair;

  const InfrastructureDetailScreen({super.key, required this.repair});

  @override
  State<InfrastructureDetailScreen> createState() => _InfrastructureDetailScreenState();
}

class _InfrastructureDetailScreenState extends State<InfrastructureDetailScreen> {
  List<InfrastructureStatusHistory> _history = [];
  bool _isLoadingHistory = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      final history = await InfrastructureService.getHistory(widget.repair.id!);
      setState(() {
        _history = history;
        _isLoadingHistory = false;
      });
    } catch (e) {
      setState(() => _isLoadingHistory = false);
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Tidak tersedia';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${date.day} ${months[date.month - 1]} ${date.year}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> _getStatusStyle(String status) {
    switch (status) {
      case 'DIKERJAKAN':
        return {
          'color': const Color(0xFFF59E0B),
          'bg': const Color(0xFFFEF3C7),
          'icon': Icons.build_circle_rounded,
          'label': 'Dikerjakan',
        };
      case 'SELESAI':
        return {
          'color': const Color(0xFF10B981),
          'bg': const Color(0xFFD1FAE5),
          'icon': Icons.check_circle_rounded,
          'label': 'Selesai',
        };
      default:
        return {
          'color': const Color(0xFF64748B),
          'bg': const Color(0xFFF1F5F9),
          'icon': Icons.pending_rounded,
          'label': 'Pending',
        };
    }
  }

  void _showFullImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: InteractiveViewer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image, color: Colors.white, size: 60),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repair = widget.repair;
    final statusStyle = _getStatusStyle(repair.status);
    final statusColor = statusStyle['color'] as Color;
    final statusBg = statusStyle['bg'] as Color;
    final statusIcon = statusStyle['icon'] as IconData;
    final statusLabel = statusStyle['label'] as String;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // HEADER
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF000046),
            iconTheme: const IconThemeData(color: Colors.white),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00B4DB), Color(0xFF000046)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.build_rounded, size: 40, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 14, color: statusColor),
                            const SizedBox(width: 6),
                            Text(statusLabel,
                                style: TextStyle(
                                    color: statusColor, fontSize: 13, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            title: const Text('Detail Laporan',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // INFO PELAPOR
                  _buildSection(
                    title: 'Informasi Pelapor',
                    icon: Icons.person_rounded,
                    child: Column(
                      children: [
                        _buildInfoRow(Icons.person_outline_rounded, 'Nama Pelapor', repair.namaPelapor),
                        if (repair.emailPelapor != null && repair.emailPelapor!.isNotEmpty)
                          _buildInfoRow(Icons.email_outlined, 'Email', repair.emailPelapor!),
                        _buildInfoRow(Icons.corporate_fare_rounded, 'Divisi', repair.divisi.namaDivisi),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // DETAIL LAPORAN
                  _buildSection(
                    title: 'Detail Laporan',
                    icon: Icons.description_rounded,
                    child: Column(
                      children: [
                        _buildInfoRow(Icons.devices_rounded, 'Kategori', repair.kategori),
                        _buildInfoRow(Icons.calendar_today_rounded, 'Tanggal Laporan', _formatDate(repair.createdAt)),
                        if (repair.tanggalPengerjaan != null)
                          _buildInfoRow(Icons.engineering_rounded, 'Tanggal Pengerjaan', _formatDate(repair.tanggalPengerjaan)),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Deskripsi Kerusakan',
                                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500)),
                              const SizedBox(height: 6),
                              Text(repair.deskripsi,
                                  style: const TextStyle(fontSize: 15, color: Color(0xFF1E293B), height: 1.5)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // FOTO KERUSAKAN
                  if (repair.images.isNotEmpty) ...[
                    _buildSection(
                      title: 'Foto Kerusakan',
                      icon: Icons.photo_library_rounded,
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: repair.images.length,
                        itemBuilder: (context, index) {
                          final image = repair.images[index];
                          final imageUrl =
                              'http://10.0.2.2:8081/${image.filePath}';
                          return GestureDetector(
                            onTap: () => _showFullImage(imageUrl),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    color: const Color(0xFFF1F5F9),
                                    child: const Center(
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2, color: Color(0xFF00B4DB)),
                                    ),
                                  );
                                },
                                errorBuilder: (_, __, ___) => Container(
                                  color: const Color(0xFFF1F5F9),
                                  child: const Icon(Icons.broken_image_rounded,
                                      color: Color(0xFF94A3B8)),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // HISTORI STATUS
                  _buildSection(
                    title: 'Histori Status',
                    icon: Icons.history_rounded,
                    child: _isLoadingHistory
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(color: Color(0xFF00B4DB)),
                            ),
                          )
                        : _history.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Center(
                                  child: Text('Belum ada perubahan status',
                                      style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14)),
                                ),
                              )
                            : Column(
                                children: _history.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final h = entry.value;
                                  final isLast = index == _history.length - 1;
                                  final hStyle = _getStatusStyle(h.statusBaru);

                                  return Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      // Timeline indicator
                                      Column(
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              color: (hStyle['bg'] as Color),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(hStyle['icon'] as IconData,
                                                size: 18, color: hStyle['color'] as Color),
                                          ),
                                          if (!isLast)
                                            Container(
                                              width: 2,
                                              height: 40,
                                              color: const Color(0xFFE2E8F0),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Padding(
                                          padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  if (h.statusLama != null) ...[
                                                    Text(h.statusLama!,
                                                        style: const TextStyle(
                                                            fontSize: 12,
                                                            color: Color(0xFF94A3B8),
                                                            decoration: TextDecoration.lineThrough)),
                                                    const Padding(
                                                      padding: EdgeInsets.symmetric(horizontal: 6),
                                                      child: Icon(Icons.arrow_forward_rounded,
                                                          size: 12, color: Color(0xFF94A3B8)),
                                                    ),
                                                  ],
                                                  Text(h.statusBaru,
                                                      style: TextStyle(
                                                          fontSize: 13,
                                                          fontWeight: FontWeight.bold,
                                                          color: hStyle['color'] as Color)),
                                                ],
                                              ),
                                              if (h.catatan != null && h.catatan!.isNotEmpty) ...[
                                                const SizedBox(height: 4),
                                                Text(h.catatan!,
                                                    style: const TextStyle(
                                                        fontSize: 13, color: Color(0xFF475569))),
                                              ],
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  if (h.changedBy != null) ...[
                                                    const Icon(Icons.person_rounded,
                                                        size: 12, color: Color(0xFF94A3B8)),
                                                    const SizedBox(width: 4),
                                                    Text(h.changedBy!,
                                                        style: const TextStyle(
                                                            fontSize: 11, color: Color(0xFF94A3B8))),
                                                    const SizedBox(width: 8),
                                                  ],
                                                  const Icon(Icons.access_time_rounded,
                                                      size: 12, color: Color(0xFF94A3B8)),
                                                  const SizedBox(width: 4),
                                                  Text(_formatDate(h.changedAt),
                                                      style: const TextStyle(
                                                          fontSize: 11, color: Color(0xFF94A3B8))),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required IconData icon, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: const Color(0xFF94A3B8).withOpacity(0.12),
              blurRadius: 20,
              offset: const Offset(0, 6))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF00B4DB).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: const Color(0xFF00B4DB)),
              ),
              const SizedBox(width: 12),
              Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Color(0xFFF1F5F9), shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: const Color(0xFF64748B)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}