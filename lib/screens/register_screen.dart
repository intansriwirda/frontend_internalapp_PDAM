import 'package:flutter/material.dart';
// Sesuaikan import di bawah ini dengan project Anda
import 'package:flutter_internalapp/models/divisi.dart';
import 'package:flutter_internalapp/services/auth_service.dart';
import 'package:flutter_internalapp/services/divisi_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  List<Divisi> _divisiList = [];
  Divisi? _selectedDivisi;
  bool _isLoading = false;
  bool _obscurePassword = true;

  // --- Warna Berdasarkan Gambar ---
  final Color _primaryDark = const Color(0xFF041E42); // Biru tua gelap
  final Color _primaryLight = const Color(0xFF00A2D3); // Biru cyan (gradient)
  final Color _inputBackground = const Color(0xFFF5F7FA); // Abu-abu sangat terang untuk field

  @override
  void initState() {
    super.initState();
    _loadDivisi();
  }

    Future<void> _loadDivisi() async {
    try {
      final divisi = await DivisiService.getAll();
      print('Divisi loaded: ${divisi.length}'); // tambah ini
      setState(() => _divisiList = divisi);
    } catch (e) {
      print('Error load divisi: $e'); // tambah ini
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat divisi: $e')),
        );
      }
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDivisi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Pilih divisi terlebih dahulu'),
            backgroundColor: Colors.red),
      );
      return;
    }
    setState(() => _isLoading = true);
    try {
      await AuthService.register(
        nama: _namaController.text,
        email: _emailController.text,
        password: _passwordController.text,
        divisiId: _selectedDivisi!.id,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Register berhasil, silakan login'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal register: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
  

  // --- Widget Helper untuk Input Decoration ---
  InputDecoration _buildInputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w500),
      prefixIcon: Icon(icon, color: _primaryLight),
      filled: true,
      fillColor: _inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none, // Tanpa border saat idle (modern look)
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _primaryLight, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  // --- Custom Header (Back Button & Logo) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Icon(Icons.arrow_back_ios_new, size: 20, color: _primaryDark),
                        ),
                      ),
                      // Logo PDAM (Opsional, menyesuaikan gambar)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.15),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(Icons.water_drop, color: _primaryLight, size: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // --- Teks Judul ---
                  Text(
                    'Buat Akun Baru',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: _primaryDark,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Silakan lengkapi data diri Anda untuk\nmengakses Portal Internal.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // --- Input Nama ---
                  TextFormField(
                    controller: _namaController,
                    decoration: _buildInputDecoration('Nama Lengkap', Icons.person_outline),
                    validator: (val) => val!.isEmpty ? 'Nama tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 20),

                  // --- Input Email ---
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _buildInputDecoration('Email Pekerja', Icons.email_outlined),
                    validator: (val) {
                      if (val!.isEmpty) return 'Email tidak boleh kosong';
                      if (!val.contains('@')) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // --- Input Password ---
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: _buildInputDecoration('Password', Icons.lock_outline).copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: Colors.grey[600],
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (val) => val!.isEmpty ? 'Password tidak boleh kosong' : null,
                  ),
                  const SizedBox(height: 20),

                  // --- Dropdown Divisi ---
                  DropdownButtonFormField<Divisi>(
                    value: _selectedDivisi,
                    icon: Icon(Icons.keyboard_arrow_down, color: _primaryDark),
                    hint: const Text('Pilih Divisi / Departemen'),
                    items: _divisiList.map((d) {
                      return DropdownMenuItem(value: d, child: Text(d.namaDivisi));
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedDivisi = val),
                    decoration: _buildInputDecoration('Divisi', Icons.work_outline),
                  ),
                  const SizedBox(height: 48),

                  // --- Tombol Register (Gradient seperti Banner) ---
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [_primaryLight, _primaryDark],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _primaryLight.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                            )
                          : const Text(
                              'Daftar Sekarang',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}