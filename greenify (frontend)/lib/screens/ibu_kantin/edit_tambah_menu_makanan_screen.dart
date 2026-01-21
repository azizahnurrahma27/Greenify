import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/menu_makanan_service.dart';

class EditTambahMenuMakananScreen extends StatefulWidget {
  final Map<String, dynamic>? menuMakanan;

  const EditTambahMenuMakananScreen({Key? key, this.menuMakanan})
    : super(key: key);

  @override
  State<EditTambahMenuMakananScreen> createState() =>
      _EditTambahMenuMakananScreenState();
}

class _EditTambahMenuMakananScreenState
    extends State<EditTambahMenuMakananScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = MenuMakananService();

  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _deskripsiController = TextEditingController();
  final _kategoriController = TextEditingController();
  XFile? _image; // Change File to XFile
  String? _existingImageUrl;
  bool _isLoading = false;
  bool _statusSehat = false;
  List<Map<String, dynamic>> _kategoriList = [];
  Map<String, dynamic>? _selectedKategori;
  bool _isNewCategory = false;

  @override
  void initState() {
    super.initState();
    _loadKategori();
    if (widget.menuMakanan != null) {
      _namaController.text = widget.menuMakanan!['nama_makanan'];
      _deskripsiController.text = widget.menuMakanan!['deskripsi'] ?? '';
      _hargaController.text = widget.menuMakanan!['harga'].toString();
      _statusSehat = widget.menuMakanan!['status_sehat'] ?? false;
      _existingImageUrl = widget.menuMakanan!['foto_url'];
      if (widget.menuMakanan!['kategori_makanan'] != null) {
        _kategoriController.text =
            widget.menuMakanan!['kategori_makanan']['nama_kategori'];
      }
    }
  }

  Future<void> _loadKategori() async {
    try {
      final kategoriList = await _service.getKategoriMakanan();
      setState(() {
        _kategoriList = kategoriList;
        if (widget.menuMakanan != null &&
            widget.menuMakanan!['kategori_makanan'] != null) {
          _selectedKategori = _kategoriList.firstWhere(
            (k) => k['id'] == widget.menuMakanan!['kategori_makanan']['id'],
            orElse: () => _kategoriList.first,
          );
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading categories: ${e.toString()}')),
      );
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = pickedFile; // Store XFile directly
        _existingImageUrl = null; // Clear existing image when new one is picked
      });
    }
  }

  Future<void> _saveMenu() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final menuData = {
          'nama_makanan': _namaController.text,
          'deskripsi': _deskripsiController.text,
          'harga': double.parse(_hargaController.text),
          'status_sehat': _statusSehat,
          'foto':
              _image != null
                  ? await _image!.readAsBytes()
                  : null, // Send bytes instead of File
          'foto_name': _image?.name, // Add filename
        };

        if (_isNewCategory && _kategoriController.text.isNotEmpty) {
          menuData['nama_kategori'] = _kategoriController.text;
        } else if (_selectedKategori != null) {
          menuData['kategori_makanan_id'] = _selectedKategori!['id'];
        }

        if (widget.menuMakanan != null) {
          await _service.updateMenuMakanan(widget.menuMakanan!['id'], menuData);
        } else {
          await _service.createMenuMakanan(menuData);
        }
        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
      setState(() => _isLoading = false);
    }
  }

  Widget _buildImagePreview() {
    if (_image != null) {
      return Column(
        children: [
          const Icon(Icons.image, size: 100),
          Text('Selected: ${_image!.name}'),
        ],
      );
    } else if (_existingImageUrl != null) {
      return Image.network(
        'http://127.0.0.1:8000/${_existingImageUrl!}',
        height: 200,
        errorBuilder: (context, error, stackTrace) => const Icon(Icons.error),
      );
    }
    return const Column(
      children: [
        Icon(Icons.image_not_supported, size: 100),
        Text('No image selected'),
      ],
    );
  }

  Widget _buildKategoriField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child:
                  _isNewCategory
                      ? TextFormField(
                        controller: _kategoriController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Kategori Baru',
                        ),
                        validator: (value) {
                          if (_isNewCategory &&
                              (value == null || value.isEmpty)) {
                            return 'Nama kategori tidak boleh kosong';
                          }
                          return null;
                        },
                      )
                      : DropdownButtonFormField<Map<String, dynamic>>(
                        value: _selectedKategori,
                        items:
                            _kategoriList.map((kategori) {
                              return DropdownMenuItem(
                                value: kategori,
                                child: Text(kategori['nama_kategori']),
                              );
                            }).toList(),
                        onChanged: (value) {
                          setState(() => _selectedKategori = value);
                        },
                        decoration: const InputDecoration(
                          labelText: 'Pilih Kategori',
                        ),
                      ),
            ),
            IconButton(
              icon: Icon(_isNewCategory ? Icons.list : Icons.add),
              onPressed: () {
                setState(() {
                  _isNewCategory = !_isNewCategory;
                  if (!_isNewCategory) {
                    _kategoriController.clear();
                  }
                });
              },
              tooltip:
                  _isNewCategory ? 'Pilih dari list' : 'Tambah kategori baru',
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.menuMakanan != null ? 'Edit Menu' : 'Tambah Menu'),
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _namaController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Makanan',
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nama makanan tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _hargaController,
                        decoration: const InputDecoration(labelText: 'Harga'),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Harga tidak boleh kosong';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Harga harus berupa angka';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _deskripsiController,
                        decoration: const InputDecoration(
                          labelText: 'Deskripsi',
                        ),
                        maxLines: 3,
                      ),
                      _buildKategoriField(),
                      SwitchListTile(
                        title: const Text('Status Sehat'),
                        value: _statusSehat,
                        onChanged: (bool value) {
                          setState(() => _statusSehat = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildImagePreview(),
                      ElevatedButton(
                        onPressed: _pickImage,
                        child: const Text('Pilih Gambar'),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _saveMenu,
                        child: Text(
                          widget.menuMakanan != null ? 'Update' : 'Simpan',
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
    _namaController.dispose();
    _hargaController.dispose();
    _deskripsiController.dispose();
    _kategoriController.dispose();
    super.dispose();
  }
}
