import 'package:flutter/material.dart';
import '../../services/komposisi_makanan_service.dart';
import '../../services/menu_makanan_service.dart';
import 'edit_tambah_komposisi_makanan.dart';

class KomposisiMakananScreen extends StatefulWidget {
  const KomposisiMakananScreen({Key? key}) : super(key: key);

  @override
  State<KomposisiMakananScreen> createState() => _KomposisiMakananScreenState();
}

class _KomposisiMakananScreenState extends State<KomposisiMakananScreen> {
  int? selectedMenuId;
  String? selectedMenuName;
  List<Map<String, dynamic>> menuList = [];
  List<Map<String, dynamic>> komposisiList = [];
  List<Map<String, dynamic>> groupedMenuList = [];
  bool isLoading = false;
  Map<String, dynamic> totalNutrisi = {};

  @override
  void initState() {
    super.initState();
    fetchMenuList();
    fetchKomposisi();
  }

  Future<void> fetchMenuList() async {
    setState(() => isLoading = true);
    final service = MenuMakananService();
    try {
      final data = await service.getAll();
      setState(() {
        menuList = List<Map<String, dynamic>>.from(data);
      });
    } catch (e) {
      _showErrorSnackBar('Gagal memuat menu: $e');
    }
    setState(() => isLoading = false);
  }

  Future<void> fetchKomposisi() async {
    setState(() => isLoading = true);
    final service = KomposisiMakananService();
    try {
      Map<String, dynamic> result = {};
      if (selectedMenuId != null) {
        result = await service.getAll(menuMakananId: selectedMenuId);
      } else {
        result = await service.getAll();
      }
      setState(() {
        komposisiList = List<Map<String, dynamic>>.from(result['list'] ?? []);
        totalNutrisi = result['total'] ?? {};
        _groupKomposisiByMenu();
      });
    } catch (e) {
      _showErrorSnackBar('Gagal memuat komposisi: $e');
    }
    setState(() => isLoading = false);
  }

  void _groupKomposisiByMenu() {
    Map<int, Map<String, dynamic>> menuMap = {};

    for (var komposisi in komposisiList) {
      int menuId = komposisi['menu_makanan_id'] ?? 0;

      if (!menuMap.containsKey(menuId)) {
        // Cari data menu dari menuList
        final menuData = menuList.firstWhere(
          (menu) => menu['id'] == menuId,
          orElse: () => {},
        );

        menuMap[menuId] = {
          'menu_id': menuId,
          'menu_name':
              komposisi['menu_makanan']?['nama_makanan'] ??
              komposisi['menu_makanan']?['nama'] ??
              menuData['nama_makanan'] ??
              menuData['nama'] ??
              'Menu $menuId',
          'menu_foto':
              komposisi['menu_makanan']?['foto_url'] ??
              menuData['foto_url'] ??
              komposisi['menu_makanan']?['foto'] ??
              menuData['foto'] ??
              komposisi['menu_makanan']?['gambar'] ??
              menuData['gambar'],
          'menu_harga':
              komposisi['menu_makanan']?['harga'] ?? menuData['harga'],
          'total_bahan': 0,
          'komposisi_list': [],
          // Tambahkan total nutrisi per menu
          'total_protein': 0.0,
          'total_karbohidrat': 0.0,
          'total_lemak': 0.0,
          'total_jejak_karbon': 0.0,
        };
      }

      menuMap[menuId]!['total_bahan'] =
          (menuMap[menuId]!['total_bahan'] as int) + 1;
      menuMap[menuId]!['komposisi_list'].add(komposisi);

      // Akumulasi total nutrisi per menu
      menuMap[menuId]!['total_protein'] +=
          (komposisi['total_protein'] ?? 0).toDouble();
      menuMap[menuId]!['total_karbohidrat'] +=
          (komposisi['total_karbohidrat'] ?? 0).toDouble();
      menuMap[menuId]!['total_lemak'] +=
          (komposisi['total_lemak'] ?? 0).toDouble();
      menuMap[menuId]!['total_jejak_karbon'] +=
          (komposisi['total_jejak_karbon'] ?? 0).toDouble();
    }

    groupedMenuList = menuMap.values.toList();
    groupedMenuList.sort(
      (a, b) => (a['menu_name'] as String).compareTo(b['menu_name'] as String),
    );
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

  void _onMenuSelected(int? id, String? name) async {
    setState(() {
      selectedMenuId = id;
      selectedMenuName = name;
      komposisiList = [];
      groupedMenuList = [];
    });
    await fetchKomposisi();
  }

  Future<void> _navigateToTambahKomposisi() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => EditTambahKomposisiMakananScreen(
              menuMakananId: null,
              initialKomposisi: null,
            ),
      ),
    );
    if (result == true) {
      fetchKomposisi();
    }
  }

  void _onEditKomposisi(Map<String, dynamic> komposisi) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => EditTambahKomposisiMakananScreen(
              menuMakananId: komposisi['menu_makanan_id'],
              initialKomposisi: [
                komposisi,
              ], // jika parameternya List<Map<String, dynamic>>?
            ),
      ),
    );
    if (result == true) {
      fetchKomposisi();
    }
  }

  void _onDeleteKomposisi(Map<String, dynamic> komposisi) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Hapus Komposisi'),
            content: const Text('Yakin ingin menghapus komposisi ini?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
    if (confirm == true) {
      try {
        final service = KomposisiMakananService();
        await service.delete(komposisi['id']);
        _showErrorSnackBar('Komposisi berhasil dihapus');
        fetchKomposisi();
      } catch (e) {
        _showErrorSnackBar('Gagal menghapus komposisi: $e');
      }
    }
  }

  Future<void> _onDeleteAllKomposisi(int menuMakananId) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Hapus Semua Komposisi'),
            content: const Text(
              'Yakin ingin menghapus semua komposisi untuk menu ini?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Hapus', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
    );
    if (confirm == true) {
      try {
        final service = KomposisiMakananService();
        // Hapus semua komposisi dengan menu_makanan_id ini
        final komposisiToDelete =
            komposisiList
                .where((k) => k['menu_makanan_id'] == menuMakananId)
                .toList();
        for (final k in komposisiToDelete) {
          await service.delete(k['id']);
        }
        _showErrorSnackBar('Semua komposisi berhasil dihapus');
        fetchKomposisi();
      } catch (e) {
        _showErrorSnackBar('Gagal menghapus semua komposisi: $e');
      }
    }
  }

  void _showDetailKomposisi(Map<String, dynamic> menuData) {
    // Ambil total nutrisi dari menuData
    double totalProtein = (menuData['total_protein'] ?? 0).toDouble();
    double totalKarbo = (menuData['total_karbohidrat'] ?? 0).toDouble();
    double totalLemak = (menuData['total_lemak'] ?? 0).toDouble();
    double totalJejak = (menuData['total_jejak_karbon'] ?? 0).toDouble();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            maxChildSize: 0.9,
            minChildSize: 0.5,
            builder:
                (context, scrollController) => Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(top: 12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            if (menuData['menu_foto'] != null)
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  image: DecorationImage(
                                    image: NetworkImage(menuData['menu_foto']),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              )
                            else
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.restaurant,
                                  color: Colors.green.shade600,
                                  size: 24,
                                ),
                              ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    menuData['menu_name'],
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  if (menuData['menu_harga'] != null)
                                    Text(
                                      'Rp ${menuData['menu_harga']}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.green.shade600,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  Text(
                                    '${menuData['total_bahan']} Bahan',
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
                      // Tambahkan total nutrisi menu ini
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _nutrisiTotalBox(
                              'Protein',
                              totalProtein,
                              Colors.blue.shade700,
                            ),
                            _nutrisiTotalBox(
                              'Karbo',
                              totalKarbo,
                              Colors.orange.shade700,
                            ),
                            _nutrisiTotalBox(
                              'Lemak',
                              totalLemak,
                              Colors.red.shade700,
                            ),
                            _nutrisiTotalBox(
                              'Jejak C',
                              totalJejak,
                              Colors.green.shade700,
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          padding: const EdgeInsets.all(20),
                          itemCount: menuData['komposisi_list'].length,
                          itemBuilder: (context, index) {
                            final komposisi = menuData['komposisi_list'][index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: ListTile(
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  komposisi['bahan_baku']?['nama_bahan'] ??
                                      'Bahan ${komposisi['bahan_baku_id']}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${komposisi['jumlah_bahan']} ${komposisi['satuan']}',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        if (komposisi['total_protein'] != null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              right: 8,
                                            ),
                                            child: Text(
                                              'Protein: ${komposisi['total_protein']}g',
                                              style: TextStyle(
                                                color: Colors.blue.shade700,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        if (komposisi['total_karbohidrat'] !=
                                            null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              right: 8,
                                            ),
                                            child: Text(
                                              'Karbo: ${komposisi['total_karbohidrat']}g',
                                              style: TextStyle(
                                                color: Colors.orange.shade700,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        if (komposisi['total_lemak'] != null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              right: 8,
                                            ),
                                            child: Text(
                                              'Lemak: ${komposisi['total_lemak']}g',
                                              style: TextStyle(
                                                color: Colors.red.shade700,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        if (komposisi['total_jejak_karbon'] !=
                                            null)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              right: 8,
                                            ),
                                            child: Text(
                                              'Jejak C: ${komposisi['total_jejak_karbon']}g',
                                              style: TextStyle(
                                                color: Colors.green.shade700,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                // Ganti trailing menjadi titik tiga
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      _onEditKomposisi(komposisi);
                                    } else if (value == 'delete') {
                                      _onDeleteKomposisi(komposisi);
                                    }
                                  },
                                  itemBuilder:
                                      (context) => [
                                        PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.edit,
                                                color: Colors.blue.shade700,
                                                size: 20,
                                              ),
                                              const SizedBox(width: 8),
                                              const Text('Edit'),
                                            ],
                                          ),
                                        ),
                                        PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete,
                                                color: Colors.red.shade700,
                                                size: 20,
                                              ),
                                              const SizedBox(width: 8),
                                              const Text('Hapus'),
                                            ],
                                          ),
                                        ),
                                      ],
                                  icon: const Icon(
                                    Icons.more_vert,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
          ),
    );
  }

  void _onEditMenuKomposisi(Map<String, dynamic> menuData) async {
    final menuId = menuData['menu_id'];
    // Ambil semua komposisi untuk menu ini
    final komposisiMenu =
        komposisiList.where((k) => k['menu_makanan_id'] == menuId).toList();
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => EditTambahKomposisiMakananScreen(
              menuMakananId: menuId,
              initialKomposisi: komposisiMenu,
            ),
      ),
    );
    if (result == true) {
      fetchKomposisi();
    }
  }

  Widget _buildMenuCard(Map<String, dynamic> menuData) {
    final menuId = menuData['menu_id'];
    final imageUrl =
        menuId != null
            ? '${MenuMakananService.baseUrl}/api/menu-makanan/$menuId/image'
            : null;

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
          children: [
            Row(
              children: [
                if (imageUrl != null)
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      image: DecorationImage(
                        image: NetworkImage(imageUrl),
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
                    width: 70,
                    height: 70,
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
                      size: 28,
                    ),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        menuData['menu_name'],
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (menuData['menu_harga'] != null)
                        Text(
                          'Rp ${menuData['menu_harga']}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.green.shade600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${menuData['total_bahan']} Bahan',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Ganti dua tombol menjadi PopupMenuButton titik tiga
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      _onEditMenuKomposisi(menuData);
                    } else if (value == 'delete') {
                      _onDeleteAllKomposisi(menuId);
                    }
                  },
                  itemBuilder:
                      (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit,
                                color: Colors.blue.shade700,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              const Text('Edit semua komposisi'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete,
                                color: Colors.red.shade700,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              const Text('Hapus semua komposisi'),
                            ],
                          ),
                        ),
                      ],
                  icon: const Icon(Icons.more_vert, color: Colors.grey),
                ),
                ElevatedButton(
                  onPressed: () => _showDetailKomposisi(menuData),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'Detail',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            // Tambahkan total nutrisi per menu di bawah info menu
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _nutrisiTotalBox(
                    'Protein',
                    (menuData['total_protein'] ?? 0).toDouble(),
                    Colors.blue.shade700,
                  ),
                  _nutrisiTotalBox(
                    'Karbo',
                    (menuData['total_karbohidrat'] ?? 0).toDouble(),
                    Colors.orange.shade700,
                  ),
                  _nutrisiTotalBox(
                    'Lemak',
                    (menuData['total_lemak'] ?? 0).toDouble(),
                    Colors.red.shade700,
                  ),
                  _nutrisiTotalBox(
                    'Jejak C',
                    (menuData['total_jejak_karbon'] ?? 0).toDouble(),
                    Colors.green.shade700,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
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
                  Icons.filter_list,
                  color: Colors.green.shade700,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Filter Menu',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            value: selectedMenuId,
            decoration: InputDecoration(
              hintText: 'Pilih menu untuk filter...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.green.shade400),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
            ),
            items: [
              const DropdownMenuItem<int>(
                value: null,
                child: Text('Semua Menu'),
              ),
              ...menuList
                  .map(
                    (menu) => DropdownMenuItem<int>(
                      value: menu['id'],
                      child: Text(
                        menu['nama_makanan'] ??
                            menu['nama'] ??
                            'Menu ${menu['id']}',
                      ),
                    ),
                  )
                  .toList(),
            ],
            onChanged: (id) {
              final menu = menuList.firstWhere(
                (m) => m['id'] == id,
                orElse: () => {},
              );
              _onMenuSelected(id, menu['nama_makanan'] ?? menu['nama']);
            },
            dropdownColor: Colors.white,
            icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  // Widget untuk menampilkan total nutrisi
  Widget _nutrisiTotalBox(String label, double value, Color color) {
    return Column(
      children: [
        Text(
          value.toStringAsFixed(2),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(label, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Komposisi Makanan',
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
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
                        'Memuat komposisi...',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              )
              : Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _navigateToTambahKomposisi,
                            icon: const Icon(Icons.add),
                            label: const Text('Tambah Komposisi'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade600,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFilterSection(),
                      ],
                    ),
                  ),
                  Expanded(
                    child:
                        groupedMenuList.isEmpty
                            ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(40),
                                    ),
                                    child: Icon(
                                      Icons.restaurant_menu,
                                      size: 40,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Belum ada komposisi',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey.shade600,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tambahkan komposisi untuk menu makanan',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                            : Column(
                              children: [
                                // Hapus widget total keseluruhan di atas list
                                // Expanded list menu tetap
                                Expanded(
                                  child: ListView.builder(
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      0,
                                      20,
                                      20,
                                    ),
                                    itemCount: groupedMenuList.length,
                                    itemBuilder: (context, index) {
                                      return _buildMenuCard(
                                        groupedMenuList[index],
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                  ),
                ],
              ),
    );
  }
}
