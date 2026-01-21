import 'package:flutter/material.dart';
import '../../services/komposisi_makanan_service.dart';
import '../../services/menu_makanan_service.dart';
import '../../services/bahan_baku_service.dart';

class EditTambahKomposisiMakananScreen extends StatefulWidget {
  final int? menuMakananId;
  final List<Map<String, dynamic>>? initialKomposisi;

  const EditTambahKomposisiMakananScreen({
    Key? key,
    required this.menuMakananId,
    this.initialKomposisi,
  }) : super(key: key);

  @override
  State<EditTambahKomposisiMakananScreen> createState() =>
      _EditTambahKomposisiMakananScreenState();
}

class _EditTambahKomposisiMakananScreenState
    extends State<EditTambahKomposisiMakananScreen> {
  List<Map<String, dynamic>> komposisiList = [];
  bool isLoading = false;
  final _formKey = GlobalKey<FormState>();
  int? selectedMenuId;
  List<Map<String, dynamic>> menuList = [];
  List<Map<String, dynamic>> bahanBakuList = [];
  Map<String, dynamic>? selectedMenuDetail;

  @override
  void initState() {
    super.initState();
    komposisiList =
        widget.initialKomposisi != null
            ? List<Map<String, dynamic>>.from(widget.initialKomposisi!)
            : [
              {'bahan_baku_id': null, 'jumlah_bahan': '', 'satuan': 'gram'},
            ];
    selectedMenuId = widget.menuMakananId;
    fetchMenuList();
    fetchBahanBakuList();
  }

  Future<void> fetchMenuList() async {
    final service = MenuMakananService();
    try {
      final data = await service.getAll();
      // Hapus duplikat berdasarkan id
      final uniqueMenus = <int, Map<String, dynamic>>{};
      for (var menu in data) {
        if (menu['id'] != null) uniqueMenus[menu['id']] = menu;
      }
      setState(() {
        menuList = uniqueMenus.values.toList();
        if (selectedMenuId != null) {
          // Jika selectedMenuId tidak ada di menuList, set null
          final found = menuList.any((menu) => menu['id'] == selectedMenuId);
          selectedMenuId = found ? selectedMenuId : null;
          selectedMenuDetail = menuList.firstWhere(
            (menu) => menu['id'] == selectedMenuId,
            orElse: () => {},
          );
        }
      });
    } catch (e) {
      _showErrorSnackBar('Gagal memuat menu: $e');
    }
  }

  Future<void> fetchBahanBakuList() async {
    final service = BahanBakuService();
    try {
      final data = await service.getAll();
      // Hapus duplikat berdasarkan id
      final uniqueBahan = <int, Map<String, dynamic>>{};
      for (var bahan in data) {
        if (bahan['id'] != null) uniqueBahan[bahan['id']] = bahan;
      }
      setState(() {
        bahanBakuList = uniqueBahan.values.toList();
        // Validasi setiap komposisiList agar bahan_baku_id ada di bahanBakuList
        for (var item in komposisiList) {
          if (item['bahan_baku_id'] != null &&
              !bahanBakuList.any((b) => b['id'] == item['bahan_baku_id'])) {
            item['bahan_baku_id'] = null;
          }
        }
      });
    } catch (e) {
      _showErrorSnackBar('Gagal memuat bahan baku: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void addRow() {
    setState(() {
      komposisiList.add({
        'bahan_baku_id': null,
        'jumlah_bahan': '',
        'satuan': 'gram',
      });
    });
  }

  void removeRow(int index) {
    setState(() {
      komposisiList.removeAt(index);
    });
  }

  Future<void> saveKomposisi() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedMenuId == null) {
      _showErrorSnackBar('Pilih menu makanan terlebih dahulu');
      return;
    }

    setState(() => isLoading = true);

    final service = KomposisiMakananService();
    try {
      // Jika mode edit (ada id di komposisi), update, jika tidak, create
      for (final item in komposisiList) {
        if (item['id'] != null) {
          // Edit komposisi
          await service.update(item['id'], {
            'menu_makanan_id': selectedMenuId,
            'bahan_baku_id': item['bahan_baku_id'],
            'jumlah_bahan':
                double.tryParse(item['jumlah_bahan'].toString()) ?? 0,
            'satuan': item['satuan'],
          });
        } else {
          // Tambah komposisi baru
          await service.create({
            'menu_makanan_id': selectedMenuId,
            'bahan_baku_id': item['bahan_baku_id'],
            'jumlah_bahan':
                double.tryParse(item['jumlah_bahan'].toString()) ?? 0,
            'satuan': item['satuan'],
          });
        }
      }
      _showSuccessSnackBar('Komposisi berhasil disimpan');
      Navigator.pop(context, true);
    } catch (e) {
      _showErrorSnackBar('Gagal menyimpan: $e');
    }
    setState(() => isLoading = false);
  }

  Widget _buildMenuSelector() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade50, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade100),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.restaurant_menu,
                  color: Colors.green.shade700,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Pilih Menu Makanan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: DropdownButtonFormField<int>(
              value: selectedMenuId,
              decoration: const InputDecoration(
                hintText: 'Pilih menu makanan...',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              items:
                  menuList
                      .map(
                        (menu) => DropdownMenuItem<int>(
                          value: menu['id'],
                          child: Text(
                            menu['nama_makanan'] ??
                                menu['nama'] ??
                                'Menu ${menu['id']}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      )
                      .toList(),
              onChanged: (id) {
                setState(() {
                  selectedMenuId = id;
                  selectedMenuDetail = menuList.firstWhere(
                    (menu) => menu['id'] == id,
                    orElse: () => {},
                  );
                });
              },
              validator: (v) => v == null ? 'Wajib pilih menu makanan' : null,
              dropdownColor: Colors.white,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          if (selectedMenuDetail != null && selectedMenuDetail!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Row(
                children: [
                  if (selectedMenuDetail!['foto'] != null)
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: DecorationImage(
                          image: NetworkImage(selectedMenuDetail!['foto']),
                          fit: BoxFit.cover,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.restaurant,
                        color: Colors.green.shade600,
                        size: 32,
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedMenuDetail!['nama_makanan'] ??
                              selectedMenuDetail!['nama'] ??
                              'Menu Terpilih',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${selectedMenuDetail!['id']}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showBahanBakuSearchDialog(int index) async {
    final TextEditingController searchController = TextEditingController();
    List<Map<String, dynamic>> filteredList = List.from(bahanBakuList);

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Cari Bahan Baku'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      hintText: 'Ketik nama bahan...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) {
                      setStateDialog(() {
                        filteredList =
                            bahanBakuList
                                .where(
                                  (bahan) => (bahan['nama_bahan'] ?? '')
                                      .toLowerCase()
                                      .contains(value.toLowerCase()),
                                )
                                .toList();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 200,
                    width: double.maxFinite,
                    child:
                        filteredList.isEmpty
                            ? const Center(child: Text('Tidak ditemukan'))
                            : ListView.builder(
                              itemCount: filteredList.length,
                              itemBuilder: (context, i) {
                                final bahan = filteredList[i];
                                return ListTile(
                                  title: Text(bahan['nama_bahan'] ?? 'Bahan'),
                                  onTap: () {
                                    Navigator.pop(context, bahan['id']);
                                  },
                                );
                              },
                            ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tutup'),
                ),
              ],
            );
          },
        );
      },
    ).then((selectedId) {
      if (selectedId != null) {
        setState(() {
          komposisiList[index]['bahan_baku_id'] = selectedId;
        });
      }
    });
  }

  Widget _buildKomposisiCard(int index, Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: Colors.green.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Bahan Komposisi',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
                if (komposisiList.length > 1)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: Icon(
                        Icons.delete_outline,
                        color: Colors.red.shade600,
                      ),
                      onPressed: () => removeRow(index),
                      iconSize: 20,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => _showBahanBakuSearchDialog(index),
              child: AbsorbPointer(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: DropdownButtonFormField<int>(
                    value: item['bahan_baku_id'],
                    decoration: const InputDecoration(
                      hintText: 'Pilih bahan baku...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    items:
                        bahanBakuList
                            .map(
                              (bahan) => DropdownMenuItem<int>(
                                value: bahan['id'],
                                child: Text(
                                  bahan['nama_bahan'] ?? 'Bahan ${bahan['id']}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: null, // Disable default dropdown
                    validator:
                        (v) => v == null ? 'Wajib pilih bahan baku' : null,
                    dropdownColor: Colors.white,
                    icon: Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: TextFormField(
                      decoration: const InputDecoration(
                        hintText: 'Jumlah',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      initialValue: item['jumlah_bahan'].toString(),
                      validator:
                          (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
                      onChanged: (v) => item['jumlah_bahan'] = v,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: DropdownButtonFormField<String>(
                      isExpanded:
                          true, // Tambahkan ini agar dropdown tidak overflow
                      value: item['satuan'] ?? 'gram',
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'gram', child: Text('gram')),
                        DropdownMenuItem(value: 'ml', child: Text('ml')),
                        DropdownMenuItem(value: 'pcs', child: Text('pcs')),
                        DropdownMenuItem(
                          value: 'sendok',
                          child: Text('sendok'),
                        ),
                        DropdownMenuItem(value: 'cup', child: Text('cup')),
                      ],
                      onChanged: (v) => setState(() => item['satuan'] = v),
                      validator:
                          (v) =>
                              v == null || v.isEmpty
                                  ? 'Wajib pilih satuan'
                                  : null,
                      dropdownColor: Colors.white,
                      icon: Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit =
        komposisiList.isNotEmpty && komposisiList.first['id'] != null;
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Komposisi' : 'Tambah Komposisi',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.green.shade600,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body:
          isLoading
              ? Container(
                color: Colors.grey.shade50,
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text(
                        'Menyimpan komposisi...',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              )
              : Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          _buildMenuSelector(),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.restaurant,
                                  color: Colors.green.shade700,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Komposisi Bahan',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...komposisiList.asMap().entries.map((entry) {
                            return _buildKomposisiCard(entry.key, entry.value);
                          }),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.green.shade300,
                                style: BorderStyle.solid,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TextButton.icon(
                              onPressed: addRow,
                              icon: Icon(
                                Icons.add,
                                color: Colors.green.shade600,
                              ),
                              label: Text(
                                'Tambah Bahan Baku',
                                style: TextStyle(
                                  color: Colors.green.shade600,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: saveKomposisi,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 2,
                          ),
                          child: Text(
                            isEdit ? 'Update Komposisi' : 'Simpan Komposisi',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
    );
  }
}
