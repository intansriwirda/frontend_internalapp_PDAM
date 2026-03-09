import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_internalapp/models/aplikasi.dart';
import 'package:flutter_internalapp/models/divisi.dart';
import 'package:flutter_internalapp/models/request_account.dart';
import 'package:flutter_internalapp/services/aplikasi_service.dart';
import 'package:flutter_internalapp/services/auth_service.dart';
import 'package:flutter_internalapp/services/divisi_service.dart';
import 'package:flutter_internalapp/services/request_account_service.dart';

class RequestAccountFormScreen extends StatefulWidget {
  const RequestAccountFormScreen({super.key});

  @override
  State<RequestAccountFormScreen> createState() => _RequestAccountFormScreenState();
}

class _RequestAccountFormScreenState extends State<RequestAccountFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _catatanController = TextEditingController();

  List<Aplikasi> _aplikasiList = [];
  List<Divisi> _divisiList = [];
  Aplikasi? _selectedAplikasi;
  Divisi? _selectedDivisi;
  bool _isLoading = false;
  String _namaPemohon = '';
  String _emailPemohon = '';
  final List<File> _selectedFiles = [];
  final List<String> _selectedFileNames = [];

  @override
  void initState() {
    super.initState();
    _loadDropdowns();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final nama = await AuthService.getNama();
    final email = await AuthService.getEmail();
    setState(() {
      _namaPemohon = nama ?? '';
      _emailPemohon = email ?? '';
    });
  }

  Future<void> _loadDropdowns() async {
    try {
      final aplikasi = await AplikasiService.getAll();
      final divisi = await DivisiService.getAll();
      setState(() {
        _aplikasiList = aplikasi;
        _divisiList = divisi;
      });
    } catch (e) {
      if (mounted) _showSnackBar('Gagal memuat data opsi: $e', isError: true);
    }
  }

  Future<void> _pickFile() async {
    if (_selectedFiles.length >= 3) {
      _showSnackBar('Maksimal 3 file PDF', isError: true);
      return;
    }

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      allowMultiple: false,
    );

    if (result != null && result.files.isNotEmpty) {
      final file = File(result.files.first.path!);
      final fileName = result.files.first.name;
      setState(() {
        _selectedFiles.add(file);
        _selectedFileNames.add(fileName);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null || token.isEmpty) {
      _showSnackBar('Token tidak ditemukan. Silakan login kembali.', isError: true);
      return;
    }

    if (_selectedAplikasi == null || _selectedDivisi == null) {
      _showSnackBar('Harap pilih Aplikasi dan Divisi terlebih dahulu', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final requestAccount = RequestAccount(
        aplikasi: _selectedAplikasi!,
        divisi: _selectedDivisi!,
        namaPemohon: _namaPemohon,
        emailPemohon: _emailPemohon,
        catatan: _catatanController.text,
      );

      await RequestAccountService.create(requestAccount, files: _selectedFiles);

      if (mounted) {
        _showSnackBar('Request akun berhasil dikirim!', isError: false);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) _showSnackBar('Gagal mengirim data: $e', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFEF4444) : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(20),
        elevation: 0,
      ),
    );
  }

  InputDecoration _customInputDecoration({required String label, required String hint, required IconData icon}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
      hintStyle: TextStyle(color: const Color(0xFF94A3B8).withOpacity(0.5), fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF00B4DB), size: 22),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF00B4DB), width: 1.5)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5)),
    );
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FB),
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E293B)),
        centerTitle: true,
        title: const Text('Request Account',
            style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: -0.5)),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          children: [
            const Icon(Icons.admin_panel_settings_rounded, size: 60, color: Color(0xFF000046)),
            const SizedBox(height: 16),
            const Text('Request Pembuatan Akun',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 8),
            const Text('Lengkapi data berikut untuk mengajukan\npermintaan pembuatan akun sistem.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.5)),
            const SizedBox(height: 12),

            // Info card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF00B4DB).withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Row(children: [
                    const Icon(Icons.person_rounded, color: Color(0xFF00B4DB), size: 20),
                    const SizedBox(width: 12),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Nama Pemohon', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      Text(_namaPemohon,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
                    ]),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    const Icon(Icons.email_rounded, color: Color(0xFF00B4DB), size: 20),
                    const SizedBox(width: 12),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Email', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      Text(_emailPemohon,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
                    ]),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: const Color(0xFF94A3B8).withOpacity(0.15), blurRadius: 24, offset: const Offset(0, 8))],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<Divisi>(
                      value: _selectedDivisi,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF94A3B8)),
                      items: _divisiList.map((d) => DropdownMenuItem(value: d, child: Text(d.namaDivisi, style: const TextStyle(fontSize: 14)))).toList(),
                      onChanged: (val) => setState(() => _selectedDivisi = val),
                      decoration: _customInputDecoration(label: 'Divisi Anda', hint: 'Pilih Divisi...', icon: Icons.corporate_fare_rounded),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<Aplikasi>(
                      value: _selectedAplikasi,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF94A3B8)),
                      items: _aplikasiList.map((a) => DropdownMenuItem(value: a, child: Text(a.namaAplikasi, style: const TextStyle(fontSize: 14)))).toList(),
                      onChanged: (val) => setState(() => _selectedAplikasi = val),
                      decoration: _customInputDecoration(label: 'Aplikasi yang Diminta', hint: 'Pilih Aplikasi...', icon: Icons.apps_rounded),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _catatanController,
                      maxLines: 4,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        labelText: 'Catatan (Opsional)',
                        hintText: 'Tambahkan catatan jika diperlukan...',
                        labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
                        hintStyle: TextStyle(color: const Color(0xFF94A3B8).withOpacity(0.5), fontSize: 13),
                        alignLabelWithHint: true,
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(bottom: 50),
                          child: Icon(Icons.description_rounded, color: Color(0xFF00B4DB), size: 22),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF00B4DB), width: 1.5)),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Upload PDF
                    const Text('Lampiran Dokumen PDF (Opsional)',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                    const SizedBox(height: 4),
                    const Text('Maksimal 3 file PDF', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                    const SizedBox(height: 12),

                    // Tombol pilih file
                    if (_selectedFiles.length < 3)
                      GestureDetector(
                        onTap: _pickFile,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF00B4DB).withOpacity(0.4)),
                          ),
                          child: const Column(
                            children: [
                              Icon(Icons.upload_file_rounded, color: Color(0xFF00B4DB), size: 32),
                              SizedBox(height: 8),
                              Text('Klik untuk pilih file PDF',
                                  style: TextStyle(fontSize: 14, color: Color(0xFF00B4DB), fontWeight: FontWeight.w600)),
                              SizedBox(height: 4),
                              Text('Format: PDF', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
                            ],
                          ),
                        ),
                      ),

                    // Daftar file yang dipilih
                    if (_selectedFiles.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ..._selectedFiles.asMap().entries.map((entry) {
                        final index = entry.key;
                        final fileName = _selectedFileNames[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F9FF),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF00B4DB).withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFFEF4444), size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(fileName,
                                    style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B), fontWeight: FontWeight.w500),
                                    overflow: TextOverflow.ellipsis),
                              ),
                              GestureDetector(
                                onTap: () => setState(() {
                                  _selectedFiles.removeAt(index);
                                  _selectedFileNames.removeAt(index);
                                }),
                                child: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8), size: 20),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF00B4DB), Color(0xFF000046)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [BoxShadow(color: const Color(0xFF000046).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
              ),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                          SizedBox(width: 12),
                          Text('Mengirim...', style: TextStyle(color: Colors.white, fontSize: 16)),
                        ],
                      )
                    : const Text('Kirim Request',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}