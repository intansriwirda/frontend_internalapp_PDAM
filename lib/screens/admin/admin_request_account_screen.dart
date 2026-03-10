import 'package:flutter/material.dart';
import 'package:flutter_internalapp/models/request_account.dart';
import 'package:flutter_internalapp/services/request_account_service.dart';

class AdminRequestAccountScreen extends StatefulWidget {
  const AdminRequestAccountScreen({super.key});

  @override
  State<AdminRequestAccountScreen> createState() => _AdminRequestAccountScreenState();
}

class _AdminRequestAccountScreenState extends State<AdminRequestAccountScreen> {
  List<RequestAccount> _requests = [];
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
      final data = await RequestAccountService.getAllAdmin(
        status: _selectedFilter == 'SEMUA' ? null : _selectedFilter,
      );
      setState(() { _requests = data; _isLoading = false; });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) _showSnackBar('Gagal memuat data: $e', isError: true);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFEF4444) : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return months[month - 1];
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Belum dijadwalkan';
    return '${date.day} ${_getMonthName(date.month)} ${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> _getStatusStyle(String status) {
    switch (status) {
      case 'DIKERJAKAN':
        return {'color': const Color(0xFFF59E0B), 'bg': const Color(0xFFFEF3C7), 'icon': Icons.build_circle_rounded};
      case 'SELESAI':
        return {'color': const Color(0xFF10B981), 'bg': const Color(0xFFD1FAE5), 'icon': Icons.check_circle_rounded};
      default:
        return {'color': const Color(0xFF64748B), 'bg': const Color(0xFFF1F5F9), 'icon': Icons.pending_rounded};
    }
  }

  void _showUpdateStatusDialog(RequestAccount request) {
    String selectedStatus = request.status ?? 'PENDING';
    final catatanController = TextEditingController();
    DateTime? selectedDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Update Status',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                const SizedBox(height: 4),
                Text(request.namaPemohon,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                const SizedBox(height: 20),

                const Text('Status',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                const SizedBox(height: 8),
                Row(
                  children: ['PENDING', 'DIKERJAKAN', 'SELESAI'].map((status) {
                    final isSelected = selectedStatus == status;
                    Color color = status == 'SELESAI'
                        ? const Color(0xFF10B981)
                        : status == 'DIKERJAKAN'
                            ? const Color(0xFFF59E0B)
                            : const Color(0xFF64748B);
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setDialogState(() => selectedStatus = status),
                        child: Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? color : color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(status,
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : color)),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),

                const Text('Tanggal Pengerjaan',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030));
                    if (date != null) {
                      final time =
                          await showTimePicker(context: context, initialTime: TimeOfDay.now());
                      if (time != null) {
                        setDialogState(() {
                          selectedDate = DateTime(
                              date.year, date.month, date.day, time.hour, time.minute);
                        });
                      }
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0))),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 18, color: Color(0xFF00B4DB)),
                        const SizedBox(width: 10),
                        Text(
                          selectedDate != null
                              ? _formatDate(selectedDate)
                              : 'Pilih tanggal pengerjaan',
                          style: TextStyle(
                              fontSize: 13,
                              color: selectedDate != null
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                const Text('Catatan (Opsional)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                const SizedBox(height: 8),
                TextField(
                  controller: catatanController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'Tambah catatan...',
                    hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.all(14),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF00B4DB), width: 1.5)),
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: const Color(0xFFF1F5F9),
                            foregroundColor: const Color(0xFF475569),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            backgroundColor: const Color(0xFF00B4DB),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          Navigator.pop(context);
                          try {
                            await RequestAccountService.updateStatus(
                              request.id!,
                              selectedStatus,
                              catatan: catatanController.text,
                              tanggalPengerjaan: selectedDate?.toIso8601String(),
                            );
                            _loadData();
                            if (mounted) _showSnackBar('Status berhasil diupdate', isError: false);
                          } catch (e) {
                            if (mounted) _showSnackBar('Gagal update: $e', isError: true);
                          }
                        },
                        child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
                onTap: () {
                  setState(() => _selectedFilter = filter);
                  _loadData();
                },
                child: Container(
                  margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF00B4DB) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: isSelected ? const Color(0xFF00B4DB) : const Color(0xFFE2E8F0)),
                    boxShadow: isSelected
                        ? [BoxShadow(
                            color: const Color(0xFF00B4DB).withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4))]
                        : [],
                  ),
                  child: Center(
                    child: Text(filter,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : const Color(0xFF64748B))),
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF00B4DB)))
              : _requests.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.manage_accounts_rounded,
                              size: 80, color: const Color(0xFF00B4DB).withOpacity(0.5)),
                          const SizedBox(height: 16),
                          const Text('Belum Ada Request',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B))),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadData,
                      color: const Color(0xFF00B4DB),
                      child: ListView.builder(
                        padding:
                            const EdgeInsets.only(left: 20, right: 20, bottom: 20, top: 10),
                        itemCount: _requests.length,
                        itemBuilder: (context, index) => _buildCard(_requests[index]),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildCard(RequestAccount request) {
    final statusStyle = _getStatusStyle(request.status ?? 'PENDING');
    final statusColor = statusStyle['color'] as Color;
    final statusBg = statusStyle['bg'] as Color;
    final statusIcon = statusStyle['icon'] as IconData;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: const Color(0xFF94A3B8).withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 6))
          ]),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                            color: const Color(0xFF00B4DB).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border:
                                Border.all(color: const Color(0xFF00B4DB).withOpacity(0.3))),
                        child: Text(request.aplikasi.namaAplikasi,
                            style: const TextStyle(
                                color: Color(0xFF0091B3),
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                            color: statusBg, borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 13, color: statusColor),
                            const SizedBox(width: 5),
                            Text(request.status ?? 'PENDING',
                                style: TextStyle(
                                    color: statusColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => _showUpdateStatusDialog(request),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: const Color(0xFF00B4DB).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.edit_rounded, color: Color(0xFF00B4DB), size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Color(0xFFF1F5F9), height: 1),
            const SizedBox(height: 12),
            Row(children: [
              const Icon(Icons.calendar_today_rounded, size: 14, color: Color(0xFF94A3B8)),
              const SizedBox(width: 6),
              Text('Request: ${_formatDate(request.createdAt)}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            ]),
            if (request.tanggalPengerjaan != null) ...[
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.engineering_rounded, size: 14, color: Color(0xFF94A3B8)),
                const SizedBox(width: 6),
                Text('Pengerjaan: ${_formatDate(request.tanggalPengerjaan)}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ]),
            ],
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.person_rounded, size: 14, color: Color(0xFF94A3B8)),
              const SizedBox(width: 6),
              Text(request.namaPemohon,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
            ]),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.email_outlined, size: 14, color: Color(0xFF94A3B8)),
              const SizedBox(width: 6),
              Text(request.emailPemohon,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            ]),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.corporate_fare_rounded, size: 14, color: Color(0xFF94A3B8)),
              const SizedBox(width: 6),
              Text(request.divisi.namaDivisi,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
            ]),
            if (request.catatan != null && request.catatan!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0))),
                child: Text(request.catatan!,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
              ),
            ],
          ],
        ),
      ),
    );
  }
}