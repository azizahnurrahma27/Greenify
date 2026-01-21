import 'package:flutter/material.dart';
import '../services/mahasiswa_service.dart';
import '../services/program_studi_service.dart';

class ProfileFormScreen extends StatefulWidget {
  final bool isInitialSetup;
  final VoidCallback? onComplete;

  const ProfileFormScreen({
    Key? key,
    this.isInitialSetup = false,
    this.onComplete,
  }) : super(key: key);

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  final _namaController = TextEditingController();
  final _npmController = TextEditingController();
  int? _selectedProdi;
  List<Map<String, dynamic>> _prodiList = [];
  bool _loadingProdi = true;

  @override
  void initState() {
    super.initState();
    _loadProgramStudi();
  }

  Future<void> _loadProgramStudi() async {
    try {
      setState(() => _loadingProdi = true);
      final prodiService = ProgramStudiService();
      final prodiData = await prodiService.getProgramStudis();
      _prodiList =
          prodiData
              .map(
                (item) => {
                  'id': int.parse(item['id'].toString()),
                  'nama': item['nama'].toString(),
                },
              )
              .toList();

      if (_prodiList.isNotEmpty) {
        _selectedProdi = _prodiList.first['id'] as int;
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading program studi: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _loadingProdi = false);
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProdi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih Program Studi terlebih dahulu'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Add debug print
      print('Selected Program Studi ID: $_selectedProdi');

      await MahasiswaService().createMahasiswa({
        'nama': _namaController.text,
        'npm': _npmController.text,
        'program_studi_id': _selectedProdi,
        'status': 'aktif',
      });

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil dilengkapi'),
          backgroundColor: Color(0xFF8BC34A),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      String errorMsg = e.toString();
      if (errorMsg.contains('Failed to fetch')) {
        errorMsg =
            'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $errorMsg'),
          backgroundColor: Colors.red,
        ),
      );
      print('Error details: $e'); // Add debug print
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Lengkapi Profil',
          style: TextStyle(color: Color(0xFF2D3748)),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF2D3748)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Silakan lengkapi data profil Anda untuk melanjutkan',
                  style: TextStyle(fontSize: 16, color: Color(0xFF718096)),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _namaController,
                  decoration: InputDecoration(
                    labelText: 'Nama Lengkap',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _npmController,
                  decoration: InputDecoration(
                    labelText: 'NPM',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'NPM tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                _loadingProdi
                    ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF8BC34A),
                        ),
                      ),
                    )
                    : DropdownButtonFormField<int>(
                      value: _selectedProdi,
                      decoration: InputDecoration(
                        labelText: 'Program Studi',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items:
                          _prodiList.map((prodi) {
                            return DropdownMenuItem<int>(
                              value: prodi['id'] as int,
                              child: Text(prodi['nama'] as String),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setState(() => _selectedProdi = value);
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Program studi harus dipilih';
                        }
                        return null;
                      },
                    ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8BC34A),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child:
                        _isLoading
                            ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : const Text(
                              'Simpan',
                              style: TextStyle(fontSize: 16),
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _npmController.dispose();
    super.dispose();
  }
}
