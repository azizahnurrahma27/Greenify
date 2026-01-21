import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/bahan_baku.dart';
import '../services/bahan_baku_service.dart';

class TambahEditBahanBakuScreen extends StatefulWidget {
  final BahanBaku? bahanBaku;

  const TambahEditBahanBakuScreen({Key? key, this.bahanBaku}) : super(key: key);

  @override
  State<TambahEditBahanBakuScreen> createState() =>
      _TambahEditBahanBakuScreenState();
}

class _TambahEditBahanBakuScreenState extends State<TambahEditBahanBakuScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaBahanController = TextEditingController();
  final _jumlahBahanController = TextEditingController();
  final _satuanController = TextEditingController();
  final _kaloriController = TextEditingController();
  final _proteinController = TextEditingController();
  final _karbohidratController = TextEditingController();
  final _lemakController = TextEditingController();
  final _jejakKarbonController = TextEditingController();
  bool _isLoading = false;

  final List<String> _satuanList = [
    'gram',
    'kilogram',
    'liter',
    'mililiter',
    'pcs',
    'buah',
    'bungkus',
    'sachet',
    'sendok makan',
    'sendok teh',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.bahanBaku != null) {
      _namaBahanController.text = widget.bahanBaku!.namaBahan;
      _jumlahBahanController.text = widget.bahanBaku!.jumlahBahan.toString();
      // Remove any parentheses from the satuan value
      _satuanController.text = widget.bahanBaku!.satuan.split(' ')[0];
      _kaloriController.text = widget.bahanBaku!.kalori?.toString() ?? '';
      _proteinController.text = widget.bahanBaku!.protein?.toString() ?? '';
      _karbohidratController.text =
          widget.bahanBaku!.karbohidrat?.toString() ?? '';
      _lemakController.text = widget.bahanBaku!.lemak?.toString() ?? '';
      _jejakKarbonController.text = widget.bahanBaku!.jejakKarbon.toString();
    }
  }

  @override
  void dispose() {
    _namaBahanController.dispose();
    _jumlahBahanController.dispose();
    _satuanController.dispose();
    _kaloriController.dispose();
    _proteinController.dispose();
    _karbohidratController.dispose();
    _lemakController.dispose();
    _jejakKarbonController.dispose();
    super.dispose();
  }

  Future<void> _saveBahanBaku() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final bahanBaku = BahanBaku(
        id: widget.bahanBaku?.id,
        namaBahan: _namaBahanController.text,
        jumlahBahan: _jumlahBahanController.text,
        satuan: _satuanController.text,
        kalori:
            _kaloriController.text.isNotEmpty
                ? double.parse(_kaloriController.text)
                : null,
        protein:
            _proteinController.text.isNotEmpty
                ? double.parse(_proteinController.text)
                : null,
        karbohidrat:
            _karbohidratController.text.isNotEmpty
                ? double.parse(_karbohidratController.text)
                : null,
        lemak:
            _lemakController.text.isNotEmpty
                ? double.parse(_lemakController.text)
                : null,
        jejakKarbon: double.parse(_jejakKarbonController.text),
      );

      if (widget.bahanBaku == null) {
        await BahanBakuService.createBahanBaku(bahanBaku);
      } else {
        await BahanBakuService.updateBahanBaku(
          widget.bahanBaku!.id!,
          bahanBaku,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${widget.bahanBaku == null ? 'Menambahkan' : 'Mengubah'} bahan baku berhasil',
            ),
            backgroundColor: Colors.green,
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
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.bahanBaku == null ? 'Tambah Bahan Baku' : 'Edit Bahan Baku',
        ),
        backgroundColor: const Color(0xFF8BC34A),
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(color: Colors.grey[100]),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Nama Bahan Card
              _buildCard(
                child: TextFormField(
                  controller: _namaBahanController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Bahan',
                    prefixIcon: Icon(Icons.inventory_2),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama bahan tidak boleh kosong';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Jumlah dan Satuan Card
              _buildCard(
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _jumlahBahanController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Jumlah',
                          prefixIcon: Icon(Icons.numbers),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Jumlah tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return DropdownButtonFormField<String>(
                            isExpanded: true,
                            value:
                                _satuanController.text.isEmpty
                                    ? null
                                    : _satuanController.text,
                            decoration: const InputDecoration(
                              labelText: 'Satuan',
                              prefixIcon: Icon(Icons.scale),
                              border: OutlineInputBorder(),
                            ),
                            items:
                                _satuanList.map((String value) {
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(
                                      value,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  _satuanController.text = newValue;
                                });
                              }
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Pilih satuan';
                              }
                              return null;
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Nutrisi Card
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 16),
                      child: Text(
                        'Informasi Nutrisi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _buildNutrientField(
                      controller: _kaloriController,
                      label: 'Kalori',
                      suffix: 'kal',
                      icon: Icons.local_fire_department,
                    ),
                    const SizedBox(height: 12),
                    _buildNutrientField(
                      controller: _proteinController,
                      label: 'Protein',
                      suffix: 'g',
                      icon: Icons.egg_outlined,
                    ),
                    const SizedBox(height: 12),
                    _buildNutrientField(
                      controller: _karbohidratController,
                      label: 'Karbohidrat',
                      suffix: 'g',
                      icon: Icons.grain,
                    ),
                    const SizedBox(height: 12),
                    _buildNutrientField(
                      controller: _lemakController,
                      label: 'Lemak',
                      suffix: 'g',
                      icon: Icons.water_drop_outlined,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Jejak Karbon Card
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 16),
                      child: Text(
                        'Jejak Karbon',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextFormField(
                      controller: _jejakKarbonController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jejak Karbon',
                        suffix: Text('kg CO₂'),
                        prefixIcon: Icon(Icons.eco),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Jejak karbon tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveBahanBaku,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8BC34A),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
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
                        : Text(
                          widget.bahanBaku == null
                              ? 'Tambah Bahan Baku'
                              : 'Simpan Perubahan',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }

  Widget _buildNutrientField({
    required TextEditingController controller,
    required String label,
    required String suffix,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        suffix: Text(suffix),
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }
}
