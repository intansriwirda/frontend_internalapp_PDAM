import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_internalapp/models/divisi.dart';
import 'package:flutter_internalapp/models/infrastructure_repair.dart';
import 'package:flutter_internalapp/services/divisi_service.dart';
import 'package:flutter_internalapp/services/auth_service.dart';
import 'package:flutter_internalapp/services/infrastructure_service.dart';

class InfrastructureFormScreen extends StatefulWidget {
  const InfrastructureFormScreen({super.key});

  @override
  State<InfrastructureFormScreen> createState() => _InfrastructureFormScreenState();
}

class _InfrastructureFormScreenState extends State<InfrastructureFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _kategoriController = TextEditingController();
  final _deskripsiController = TextEditingController();

  List<Divisi> _divisiList = [];
  Divisi? _selectedDivisi;
  bool _isLoading = false;
  String _namaUser = '';
  String _emailUser = '';
  List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final nama = await AuthService.getNama();
    final email = await AuthService.getEmail();
    final divisi = await DivisiService.getAll();
    if (mounted) {
      setState(() {
        _namaUser = nama ?? '';
        _emailUser = email ?? '';
        _divisiList = divisi;
      });
    }
  }

  Future<void> _pickImages() async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage(imageQuality: 70);
    if (pickedFiles.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(pickedFiles.map((f) => File(f.path)));
      });
    }
  }

  Future<void> _pickFromCamera() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera, imageQuality: 70);
    if (photo != null) {
      setState(() => _selectedImages.add(File(photo.path)));
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Tambah Foto', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPickerOption(icon: Icons.photo_library_rounded, label: 'Galeri', onTap: () { Navigator.pop(context); _pickImages(); }),
                _buildPickerOption(icon: Icons.camera_alt_rounded, label: 'Kamera', onTap: () { Navigator.pop(context); _pickFromCamera(); }),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerOption({required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF00B4DB).withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: const Color(0xFF00B4DB), size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDivisi == null) {
      _showSnackBar('Harap pilih divisi', isError: true);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null || token.isEmpty) {
      _showSnackBar('Token tidak ditemukan. Silakan login kembali.', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repair = InfrastructureRepair(
        divisi: _selectedDivisi!,
        namaPelapor: _namaUser,
        emailPelapor: _emailUser,
        kategori: _kategoriController.text,
        deskripsi: _deskripsiController.text,
      );

      final created = await InfrastructureService.create(repair);

      if (_selectedImages.isNotEmpty && created.id != null) {
        await InfrastructureService.uploadImages(created.id!, _selectedImages);
      }

      if (mounted) {
        _showSnackBar('Laporan berhasil dikirim!', isError: false);
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) Navigator.pop(context, true);
        });
      }
    } catch (e) {
      if (mounted) _showSnackBar('Gagal mengirim: $e', isError: true);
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
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF00B4DB), width: 1.5)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5)),
    );
  }

  @override
  void dispose() {
    _kategoriController.dispose();
    _deskripsiController.dispose();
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
        title: const Text('Laporan Infrastruktur', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: -0.5)),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          children: [
            const Icon(Icons.build_rounded, size: 60, color: Color(0xFF00B4DB)),
            const SizedBox(height: 16),
            const Text('Perbaikan Infrastruktur', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 8),
            const Text(
              'Laporkan kerusakan perangkat atau infrastruktur\nagar segera ditindaklanjuti tim IT.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 16),

            // Info card user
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
                  Row(
                    children: [
                      const Icon(Icons.person_rounded, color: Color(0xFF00B4DB), size: 20),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nama Pelapor', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          Text(_namaUser, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.email_rounded, color: Color(0xFF00B4DB), size: 20),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Email', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          Text(_emailUser, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1E293B))),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Form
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
                    // Dropdown Divisi
                    DropdownButtonFormField<Divisi>(
                      value: _selectedDivisi,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF94A3B8)),
                      items: _divisiList.map((d) => DropdownMenuItem(value: d, child: Text(d.namaDivisi, style: const TextStyle(fontSize: 14)))).toList(),
                      onChanged: (val) => setState(() => _selectedDivisi = val),
                      validator: (value) => value == null ? 'Silakan pilih divisi' : null,
                      decoration: _customInputDecoration(label: 'Divisi Anda', hint: 'Pilih Divisi...', icon: Icons.corporate_fare_rounded),
                    ),
                    const SizedBox(height: 20),

                    // Kategori
                    TextFormField(
                      controller: _kategoriController,
                      decoration: _customInputDecoration(label: 'Kategori Perangkat', hint: 'Contoh: Printer, PC, Jaringan...', icon: Icons.devices_rounded),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Kategori wajib diisi' : null,
                    ),
                    const SizedBox(height: 20),

                    // Deskripsi
                    TextFormField(
                      controller: _deskripsiController,
                      maxLines: 4,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        labelText: 'Deskripsi Kerusakan',
                        hintText: 'Jelaskan detail kerusakan yang terjadi...',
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
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF00B4DB), width: 1.5)),
                        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5)),
                        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5)),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Deskripsi wajib diisi' : null,
                    ),
                    const SizedBox(height: 20),

                    // Upload foto
                    const Text('Foto Kerusakan (Opsional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                    const SizedBox(height: 12),

                    if (_selectedImages.isNotEmpty) ...[
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
                        itemCount: _selectedImages.length,
                        itemBuilder: (context, index) {
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(_selectedImages[index], fit: BoxFit.cover, width: double.infinity, height: double.infinity),
                              ),
                              Positioned(
                                top: 4, right: 4,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                    child: const Icon(Icons.close, color: Colors.white, size: 14),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                    ],

                    GestureDetector(
                      onTap: _showImagePickerOptions,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00B4DB).withOpacity(0.05),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF00B4DB).withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.add_photo_alternate_rounded, color: const Color(0xFF00B4DB).withOpacity(0.7), size: 32),
                            const SizedBox(height: 8),
                            Text(
                              _selectedImages.isEmpty ? 'Tambah Foto' : 'Tambah Foto Lagi',
                              style: const TextStyle(color: Color(0xFF00B4DB), fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            const Text('Dari galeri atau kamera', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Tombol Submit
            Container(
              width: double.infinity,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(colors: [Color(0xFF00B4DB), Color(0xFF000046)], begin: Alignment.centerLeft, end: Alignment.centerRight),
                boxShadow: [BoxShadow(color: const Color(0xFF000046).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
              ),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: _isLoading
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)),
                          SizedBox(width: 12),
                          Text('Mengirim...', style: TextStyle(color: Colors.white, fontSize: 16)),
                        ],
                      )
                    : const Text('Kirim Laporan', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}