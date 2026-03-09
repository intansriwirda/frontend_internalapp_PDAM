import 'package:flutter/material.dart';
import 'package:flutter_internalapp/services/complaint_service.dart';
import 'package:flutter_internalapp/services/request_account_service.dart';
import 'package:flutter_internalapp/services/infrastructure_service.dart';
import 'package:flutter_internalapp/models/complaint.dart';
import 'package:flutter_internalapp/models/request_account.dart';
import 'package:flutter_internalapp/models/infrastructure_repair.dart';

class AdminHistoryScreen extends StatefulWidget {
  const AdminHistoryScreen({super.key});

  @override
  State<AdminHistoryScreen> createState() => _AdminHistoryScreenState();
}

class _AdminHistoryScreenState extends State<AdminHistoryScreen> {
  List<Map<String, dynamic>> _allHistory = [];
  bool _isLoading = true;
  String _selectedFilter = 'SEMUA';
  final List<String> _filters = ['SEMUA', 'PENDING', 'DIKERJAKAN', 'SELESAI'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);

      final complaints = await ComplaintService.getAllAdmin();
      final requests = await RequestAccountService.getAllAdmin();
      final repairs = await InfrastructureService.getAllAdmin();

      List<Map<String, dynamic>> history = [];

      for (var c in complaints) {
        history.add({
          'type': 'complaint',
          'icon': Icons.report_problem_rounded,
          'color': const Color(0xFF3B82F6),
          'title': c.aplikasi.namaAplikasi,
          'subtitle': c.permasalahan,
          'pelapor': c.namaPelapor,
          'status': c.status ?? 'PENDING',
          'createdAt': c.createdAt,
          'tanggalPengerjaan': c.tanggalPengerjaan,
          'divisi': c.divisi.namaDivisi,
        });
      }

      for (var r in requests) {
        history.add({
          'type': 'request',
          'icon': Icons.manage_accounts_rounded,
          'color': const Color(0xFF8B5CF6),
          'title': r.aplikasi.namaAplikasi,
          'subtitle': r.catatan ?? '-',
          'pelapor': r.namaPemohon,
          'status': r.status ?? 'PENDING',
          'createdAt': r.createdAt,
          'tanggalPengerjaan': r.tanggalPengerjaan,
          'divisi': r.divisi.namaDivisi,
        });
      }

      for (var i in repairs) {
        history.add({
          'type': 'infrastructure',
          'icon': Icons.build_rounded,
          'color': const Color(0xFFF59E0B),
          'title': i.kategori,
          'subtitle': i.deskripsi,
          'pelapor': i.namaPelapor,
          'status': i.status,
          'createdAt': i.createdAt,
          'tanggalPengerjaan': i.tanggalPengerjaan,
          'divisi': i.divisi.namaDivisi,
        });
      }

      // Sort by createdAt terbaru
      history.sort((a, b) {
        final aDate = a['createdAt'] as DateTime?;
        final bDate = b['createdAt'] as DateTime?;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return bDate.compareTo(aDate);
      });

      setState(() {
        _allHistory = history;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat histori: $e'), backgroundColor: const Color(0xFFEF4444)),
        );
      }
    }
  }

  List<Map<String, dynamic>> get _filteredHistory {
    if (_selectedFilter == 'SEMUA') return _allHistory;
    return _allHistory.where((h) => h['status'] == _selectedFilter).toList();
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month - 1];
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Belum dijadwalkan';
    return '${date.day} ${_getMonthName(date.month)} ${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'complaint': return 'Komplain';
      case 'request': return 'Request Akun';
      case 'infrastructure': return 'Infrastruktur';
      default: return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // FILTER
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _filters.length,
            itemBuilder: (context, index) {
              final filter = _filters[index];
              final isSelected = _selectedFilter == filter;
              return GestureDetector(
                onTap: () => setState(() => _selectedFilter = filter),
                child: Container(
                  margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF00B4DB) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: isSelected ? const Color(0xFF00B4DB) : const Color(0xFFE2E8F0)),
                    boxShadow: isSelected ? [BoxShadow(color: const Color(0xFF00B4DB).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
                  ),
                  child: Center(child: Text(filter, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : const Color(0xFF64748B)))),
                ),
              );
            },
          ),
        ),

        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF00B4DB)))
              : _filteredHistory.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history_rounded, size: 80, color: const Color(0xFF00B4DB).withOpacity(0.5)),
                          const SizedBox(height: 16),
                          const Text('Belum Ada Histori', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadData,
                      color: const Color(0xFF00B4DB),
                      child: ListView.builder(
                        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20, top: 10),
                        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                        itemCount: _filteredHistory.length,
                        itemBuilder: (context, index) => _buildHistoryCard(_filteredHistory[index]),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> item) {
    final Color typeColor = item['color'] as Color;
    final String status = item['status'] as String;

    Color statusColor = status == 'SELESAI' || status == 'APPROVED'
        ? const Color(0xFF10B981)
        : status == 'DIKERJAKAN'
            ? const Color(0xFFF59E0B)
            : status == 'REJECTED'
                ? const Color(0xFFEF4444)
                : const Color(0xFF64748B);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: const Color(0xFF94A3B8).withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 6))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // BARIS ATAS
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: typeColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                      child: Icon(item['icon'] as IconData, color: typeColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getTypeLabel(item['type'] as String),
                          style: TextStyle(fontSize: 11, color: typeColor, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          item['title'] as String,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                  child: Text(status, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFF1F5F9), height: 1),
            const SizedBox(height: 12),

            // INFO
            Row(children: [
              const Icon(Icons.person_rounded, size: 14, color: Color(0xFF94A3B8)),
              const SizedBox(width: 6),
              Text(item['pelapor'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
              const SizedBox(width: 12),
              const Icon(Icons.corporate_fare_rounded, size: 14, color: Color(0xFF94A3B8)),
              const SizedBox(width: 6),
              Expanded(child: Text(item['divisi'] as String, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)), overflow: TextOverflow.ellipsis)),
            ]),
            const SizedBox(height: 6),

            // DESKRIPSI
            Text(
              item['subtitle'] as String,
              style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.4),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),

            // TANGGAL
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 12, color: Color(0xFF94A3B8)),
                const SizedBox(width: 4),
                Text('Dibuat: ${_formatDate(item['createdAt'] as DateTime?)}', style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
              ],
            ),
            if (item['tanggalPengerjaan'] != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.engineering_rounded, size: 12, color: Color(0xFF94A3B8)),
                  const SizedBox(width: 4),
                  Text('Dikerjakan: ${_formatDate(item['tanggalPengerjaan'] as DateTime?)}', style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}