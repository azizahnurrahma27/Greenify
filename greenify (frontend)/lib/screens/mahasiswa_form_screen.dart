import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'home_screen.dart';
import '../services/program_studi_service.dart';

class MahasiswaFormScreen extends StatefulWidget {
  final int userId;
  final String nama;
  const MahasiswaFormScreen({required this.userId, required this.nama});

  @override
  State<MahasiswaFormScreen> createState() => _MahasiswaFormScreenState();
}

class _MahasiswaFormScreenState extends State<MahasiswaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _npmController = TextEditingController();
  String? _selectedProdi;
  bool _isLoading = false;
  List<dynamic> _prodiList = [];
  final _prodiService = ProgramStudiService();

  @override
  void initState() {
    super.initState();
    _loadProgramStudi();
  }

  Future<void> _loadProgramStudi() async {
    try {
      final prodiList = await _prodiService.getProgramStudis();
      setState(() {
        _prodiList = prodiList;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data program studi'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      // Find program_studi_id based on selected name
      final selectedProdi = _prodiList.firstWhere(
        (prodi) => prodi['nama'] == _selectedProdi,
        orElse: () => null,
      );

      if (selectedProdi == null) {
        throw Exception('Program studi tidak ditemukan');
      }

      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/mahasiswa'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': widget.userId,
          'nama': widget.nama,
          'npm': _npmController.text,
          'program_studi_id': selectedProdi['id'],
          'status': 'aktif',
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Gagal menyimpan data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lengkapi Data Mahasiswa'),
        backgroundColor: Colors.green,
        elevation: 0,
      ),
      body: Container(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _npmController,
                decoration: InputDecoration(
                  labelText: 'NPM',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.numbers),
                ),
                validator:
                    (v) => v == null || v.isEmpty ? 'NPM wajib diisi' : null,
              ),
              SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _selectedProdi,
                decoration: InputDecoration(
                  labelText: 'Program Studi',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.school),
                ),
                items:
                    _prodiList
                        .map<DropdownMenuItem<String>>(
                          (prodi) => DropdownMenuItem<String>(
                            value: prodi['nama'].toString(),
                            child: Text(prodi['nama'].toString()),
                          ),
                        )
                        .toList(),
                onChanged: (val) => setState(() => _selectedProdi = val),
                validator: (v) => v == null ? 'Pilih program studi' : null,
              ),
              SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child:
                      _isLoading
                          ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                          : Text('Simpan', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
