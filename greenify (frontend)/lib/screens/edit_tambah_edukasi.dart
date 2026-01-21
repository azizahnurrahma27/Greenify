import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import '../services/edukasi_service.dart';

class EditTambahEdukasiScreen extends StatefulWidget {
  final Map<String, dynamic>? edukasiData;

  const EditTambahEdukasiScreen({Key? key, this.edukasiData}) : super(key: key);

  @override
  _EditTambahEdukasiScreenState createState() =>
      _EditTambahEdukasiScreenState();
}

class _EditTambahEdukasiScreenState extends State<EditTambahEdukasiScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _isiController = TextEditingController();
  File? _selectedImage;
  Uint8List? _imageBytes;
  String? _fileName;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.edukasiData != null) {
      _judulController.text = widget.edukasiData!['judul'];
      _isiController.text = widget.edukasiData!['isi'];
    }
  }

  Future<void> _pickImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024, // Limit image size
        maxHeight: 1024,
        imageQuality: 85, // Compress image
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _fileName = pickedFile.name;
        });
      }
    } catch (e) {
      print('Error picking image: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error selecting image: $e')));
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_imageBytes == null && widget.edukasiData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih foto terlebih dahulu')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final Map<String, dynamic> result;

      if (widget.edukasiData != null) {
        result = await EdukasiService.updateEdukasi(
          id: widget.edukasiData!['id'],
          judul: _judulController.text,
          isi: _isiController.text,
          imageBytes: _imageBytes,
          fileName: _fileName,
        );
      } else {
        if (_imageBytes == null) {
          throw Exception('Image is required');
        }
        result = await EdukasiService.createEdukasi(
          judul: _judulController.text,
          isi: _isiController.text,
          imageBytes: _imageBytes!,
          fileName: _fileName ?? 'image.jpg',
        );
      }

      if (!mounted) return;

      if (result['success']) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.edukasiData != null
                  ? 'Edukasi berhasil diupdate'
                  : 'Edukasi berhasil dibuat',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${result['message']}')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.edukasiData != null ? 'Edit Edukasi' : 'Tambah Edukasi',
        ),
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _judulController,
                        decoration: const InputDecoration(labelText: 'Judul'),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Judul tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _isiController,
                        decoration: const InputDecoration(labelText: 'Isi'),
                        maxLines: 5,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Isi tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      if (_selectedImage != null) ...[
                        Container(
                          height: 200,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child:
                              kIsWeb
                                  ? Image.network(_selectedImage!.path)
                                  : Image.file(_selectedImage!),
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (_imageBytes != null) ...[
                        Container(
                          height: 200,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (widget.edukasiData != null &&
                          widget.edukasiData!['foto_url'] != null &&
                          _selectedImage == null) ...[
                        Container(
                          height: 200,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Image.network(widget.edukasiData!['foto_url']),
                        ),
                        const SizedBox(height: 8),
                      ],
                      ElevatedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.image),
                        label: const Text('Pilih Foto'),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _submitForm,
                        child: Text(
                          widget.edukasiData != null ? 'Update' : 'Simpan',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }

  @override
  void dispose() {
    _judulController.dispose();
    _isiController.dispose();
    super.dispose();
  }
}
