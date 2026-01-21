import 'package:flutter/material.dart';
import '../../services/menu_makanan_service.dart';
import '../../services/komposisi_makanan_service.dart';
import 'edit_tambah_menu_makanan_screen.dart';

class MenuMakananScreen extends StatefulWidget {
  final VoidCallback? onMenuHarianChanged;
  const MenuMakananScreen({Key? key, this.onMenuHarianChanged})
    : super(key: key);

  @override
  State<MenuMakananScreen> createState() => _MenuMakananScreenState();
}

class _MenuMakananScreenState extends State<MenuMakananScreen> {
  final MenuMakananService _service = MenuMakananService();
  final KomposisiMakananService _komposisiService = KomposisiMakananService();
  List<Map<String, dynamic>> _menuList = [];
  Map<int, Map<String, double>> _menuNutrisi = {};
  bool _isLoading = true;
  Map<int, bool> _menuAktif = {}; // menu_id -> aktif/tidak
  Map<int, int> _sisaStokKemarin = {}; // menu_id -> sisa_stok terakhir hari ini

  @override
  void initState() {
    super.initState();
    _loadMenuMakanan();
    _loadMenuHarianAktif();
    _loadSisaStokHariIni();
  }

  Future<void> _loadSisaStokHariIni() async {
    try {
      // Ambil semua menu harian hari ini (status apapun)
      final response = await MenuMakananService().getMenuHarianAktif(
        includeAllStatus: true,
      );
      final List<dynamic> list = response;
      setState(() {
        _sisaStokKemarin = {
          for (var m in list) m['menu_makanan_id'] as int: m['sisa_stok'] ?? 0,
        };
      });
    } catch (_) {}
  }

  Future<void> _loadMenuHarianAktif() async {
    try {
      // Ambil menu harian yang aktif hari ini
      final response = await _service.getMenuHarianAktif();
      final List<dynamic> list = response;
      setState(() {
        _menuAktif = {
          for (var m in list)
            m['menu_makanan_id'] as int: m['status'] == 'tersedia',
        };
      });
    } catch (_) {}
  }

  Future<void> _loadMenuMakanan() async {
    try {
      final menuList = await _service.getMenuMakanan();
      setState(() {
        _menuList = menuList;
        _isLoading = false;
      });
      // Setelah menu di-load, load komposisi untuk setiap menu
      await _loadAllMenuNutrisi(menuList);
    } catch (e) {
      print('Error loading menu: $e');
      setState(() => _isLoading = false);
      // Show error snackbar
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading menu: $e')));
      }
    }
  }

  Future<void> _loadAllMenuNutrisi(List<Map<String, dynamic>> menuList) async {
    Map<int, Map<String, double>> nutrisiMap = {};
    for (final menu in menuList) {
      final menuId = menu['id'];
      try {
        final result = await _komposisiService.getAll(menuMakananId: menuId);
        final komposisiList = List<Map<String, dynamic>>.from(
          result['list'] ?? [],
        );
        double totalProtein = 0, totalKarbo = 0, totalLemak = 0, totalJejak = 0;
        for (final k in komposisiList) {
          totalProtein += (k['total_protein'] ?? 0).toDouble();
          totalKarbo += (k['total_karbohidrat'] ?? 0).toDouble();
          totalLemak += (k['total_lemak'] ?? 0).toDouble();
          totalJejak += (k['total_jejak_karbon'] ?? 0).toDouble();
        }
        nutrisiMap[menuId] = {
          'protein': totalProtein,
          'karbohidrat': totalKarbo,
          'lemak': totalLemak,
          'jejak_karbon': totalJejak,
        };
      } catch (_) {
        nutrisiMap[menuId] = {
          'protein': 0,
          'karbohidrat': 0,
          'lemak': 0,
          'jejak_karbon': 0,
        };
      }
    }
    setState(() {
      _menuNutrisi = nutrisiMap;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Menu Makanan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToAddEdit(context),
          ),
        ],
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _menuList.isEmpty
              ? const Center(
                child: Text(
                  'Tidak ada menu makanan',
                  style: TextStyle(fontSize: 16),
                ),
              )
              : RefreshIndicator(
                onRefresh: _loadMenuMakanan,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _menuList.length,
                  itemBuilder: (context, index) {
                    final menu = _menuList[index];
                    final nutrisi = _menuNutrisi[menu['id']] ?? {};
                    return _buildMenuCard(menu, nutrisi);
                  },
                ),
              ),
    );
  }

  Widget _buildMenuCard(
    Map<String, dynamic> menu,
    Map<String, double> nutrisi,
  ) {
    final menuId = menu['id'];
    final aktif = _menuAktif[menuId] ?? false;
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMenuImage(menu),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          menu['nama_makanan'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      if (menu['status_sehat'] == true)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.green.shade300,
                                Colors.green.shade600,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.eco, color: Colors.white, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'Sehat',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.lightGreen.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Rp ${_formatPrice(menu['harga'])}',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (menu['kategori_makanan'] != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            border: Border.all(color: Colors.blue.shade200),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            menu['kategori_makanan']['nama_kategori'],
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (menu['deskripsi'] != null &&
                      menu['deskripsi'].isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      menu['deskripsi'],
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey[700], fontSize: 13),
                    ),
                  ],
                  if (nutrisi.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _nutrisiChip(
                          'Protein',
                          nutrisi['protein'],
                          Colors.blue,
                        ),
                        _nutrisiChip(
                          'Karbo',
                          nutrisi['karbohidrat'],
                          Colors.orange,
                        ),
                        _nutrisiChip('Lemak', nutrisi['lemak'], Colors.red),
                        _nutrisiChip(
                          'Jejak C',
                          nutrisi['jejak_karbon'],
                          Colors.green,
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.lightGreen),
                        onPressed: () => _navigateToAddEdit(context, menu),
                        tooltip: 'Edit',
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.redAccent),
                        onPressed:
                            () => _confirmDelete(
                              menu['id'],
                              menu['nama_makanan'],
                            ),
                        tooltip: 'Hapus',
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text(
                        'Aktifkan Menu Harian',
                        style: TextStyle(fontSize: 14),
                      ),
                      const Spacer(),
                      Switch(
                        value: aktif,
                        onChanged: (val) => _onToggleMenuHarian(menu, val),
                        activeColor: Colors.green,
                        inactiveThumbColor: Colors.grey,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuImage(Map<String, dynamic> menu) {
    String? imageUrl = menu['foto_url'];
    final menuId = menu['id'];

    // Fallback jika foto_url kosong, gunakan endpoint image by id (seperti dashboard)
    if (imageUrl == null || imageUrl.isEmpty) {
      if (menuId != null) {
        imageUrl =
            '${MenuMakananService.baseUrl}/api/menu-makanan/$menuId/image';
      }
    } else if (!imageUrl.startsWith('http')) {
      if (!imageUrl.startsWith('/')) {
        imageUrl = '/$imageUrl';
      }
      imageUrl = '${MenuMakananService.baseUrl}$imageUrl';
    }

    // Paksa semua URL pakai https
    if (imageUrl != null && imageUrl.startsWith('http://')) {
      imageUrl = imageUrl.replaceFirst('http://', 'https://');
    }

    if (imageUrl != null && imageUrl.isNotEmpty) {
      print('Image URL: $imageUrl');
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          imageUrl,
          width: 70,
          height: 70,
          fit: BoxFit.cover,
          headers: {'ngrok-skip-browser-warning': 'true'},
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Colors.lightGreen.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            // Debug print jika error
            print('Image error: $error');
            return Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.lightGreen.shade200,
                    Colors.lightGreen.shade400,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.fastfood, color: Colors.white, size: 32),
            );
          },
        ),
      );
    }

    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.lightGreen.shade200, Colors.lightGreen.shade400],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.fastfood, color: Colors.white, size: 32),
    );
  }

  Widget _nutrisiChip(String label, double? value, Color color) {
    if (value == null || value == 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: color, size: 10),
          const SizedBox(width: 4),
          Text(
            '$label: ${value.toStringAsFixed(1)}g',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatPrice(dynamic price) {
    if (price == null) return '0';
    // Format number with thousand separators
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  void _navigateToAddEdit(BuildContext context, [Map<String, dynamic>? menu]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTambahMenuMakananScreen(menuMakanan: menu),
      ),
    ).then((value) {
      if (value == true) {
        _loadMenuMakanan();
      }
    });
  }

  Future<void> _confirmDelete(int id, String namaMenu) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Konfirmasi Hapus'),
            content: Text(
              'Apakah Anda yakin ingin menghapus menu "$namaMenu"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      await _deleteMenu(id);
    }
  }

  Future<void> _deleteMenu(int id) async {
    try {
      await _service.deleteMenuMakanan(id);
      _loadMenuMakanan();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Menu berhasil dihapus')));
      }
    } catch (e) {
      print('Error deleting menu: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error menghapus menu: $e')));
      }
    }
  }

  Future<void> _onToggleMenuHarian(
    Map<String, dynamic> menu,
    bool aktif,
  ) async {
    final menuId = menu['id'];
    if (aktif) {
      // Ambil sisa stok terakhir hari ini jika ada
      final sisaStokSebelumnya = _sisaStokKemarin[menuId] ?? 0;
      int? stokBaru;
      final controller = TextEditingController(
        text: sisaStokSebelumnya > 0 ? sisaStokSebelumnya.toString() : '',
      );
      final result = await showDialog<int>(
        context: context,
        builder: (ctx) {
          return AlertDialog(
            title: Text('Aktifkan Menu'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (sisaStokSebelumnya > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      'Sisa stok sebelumnya: $sisaStokSebelumnya',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText:
                        sisaStokSebelumnya > 0
                            ? 'Tambah stok (otomatis dijumlahkan)'
                            : 'Stok tersedia',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Batal'),
              ),
              TextButton(
                onPressed: () {
                  final val = int.tryParse(controller.text);
                  if (val != null && val > 0) {
                    Navigator.pop(ctx, val);
                  }
                },
                child: Text('Aktifkan'),
              ),
            ],
          );
        },
      );
      stokBaru = result;
      if (stokBaru == null) return;
      try {
        int totalStok = stokBaru;
        if (sisaStokSebelumnya > 0) {
          totalStok += sisaStokSebelumnya;
        }
        await _service.toggleMenuHarian(
          menuMakananId: menuId,
          aktif: true,
          kuotaTersedia: totalStok,
        );
        setState(() {
          _menuAktif[menuId] = true;
        });
        if (widget.onMenuHarianChanged != null) {
          widget.onMenuHarianChanged!();
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Menu diaktifkan')));
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal mengaktifkan menu: $e')));
      }
    } else {
      try {
        await _service.toggleMenuHarian(menuMakananId: menuId, aktif: false);
        setState(() {
          _menuAktif[menuId] = false;
        });
        if (widget.onMenuHarianChanged != null) {
          widget.onMenuHarianChanged!();
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Menu dinonaktifkan')));
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menonaktifkan menu: $e')));
      }
    }
    await _loadMenuHarianAktif();
    await _loadSisaStokHariIni();
  }
}
