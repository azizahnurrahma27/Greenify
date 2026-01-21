import 'package:flutter/material.dart';
import '../../services/program_studi_service.dart';

class EditTambahProgramStudiScreen extends StatefulWidget {
  final Map<String, dynamic>? programStudi;

  const EditTambahProgramStudiScreen({Key? key, this.programStudi})
    : super(key: key);

  @override
  State<EditTambahProgramStudiScreen> createState() =>
      _EditTambahProgramStudiScreenState();
}

class _EditTambahProgramStudiScreenState
    extends State<EditTambahProgramStudiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = ProgramStudiService();

  late TextEditingController _namaController;
  late TextEditingController _jenjangController;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(
      text: widget.programStudi?['nama'] ?? '',
    );
    _jenjangController = TextEditingController(
      text: widget.programStudi?['jenjang'] ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.programStudi == null
              ? 'Tambah Program Studi'
              : 'Edit Program Studi',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(labelText: 'Nama'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16.0),
            TextFormField(
              controller: _jenjangController,
              decoration: const InputDecoration(labelText: 'Jenjang'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Jenjang tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16.0),
            ElevatedButton(
              onPressed: _handleSubmit,
              child: Text(
                widget.programStudi == null ? 'Tambah' : 'Simpan Perubahan',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      try {
        final data = {
          'nama': _namaController.text,
          'jenjang': _jenjangController.text,
        };

        if (widget.programStudi == null) {
          await _service.createProgramStudi(data);
        } else {
          await _service.updateProgramStudi(widget.programStudi!['id'], data);
        }

        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _jenjangController.dispose();
    super.dispose();
  }
}
