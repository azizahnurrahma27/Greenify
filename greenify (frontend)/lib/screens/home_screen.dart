import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'login_screen.dart';
import '../services/menu_makanan_service.dart';
import '../services/komposisi_makanan_service.dart';
import '../screens/pesanan_screen.dart';
import '../services/pesanan_service.dart';
import '../services/mahasiswa_service.dart';
import 'profile_screen.dart';
import 'detail_pesanan_screen.dart';
import 'edukasi_screen.dart';
import '../services/pemenang_spin_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  List<dynamic> _menuHarianList = [];
  bool _loadingMenuHarian = true;
  List<Map<String, dynamic>> _cartItems = [];
  Map<String, dynamic>? _mahasiswaData;
  Map<int, Map<String, double>> _menuNutrisi = {};
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final Map<int, String?> _base64ImageCache = {};

  Map<String, dynamic>? _spinWinner;
  bool _loadingSpinWinner = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _loadMenuHarian();
    _loadMahasiswaProfile();
    _loadSpinWinner();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadMenuHarian() async {
    setState(() => _loadingMenuHarian = true);
    try {
      final list = await MenuMakananService().getMenuHarianAktif();
      setState(() {
        _menuHarianList = list;
        _loadingMenuHarian = false;
      });
      _animationController.forward();
      await _loadAllMenuNutrisi(list);
    } catch (_) {
      setState(() {
        _menuHarianList = [];
        _loadingMenuHarian = false;
      });
    }
  }

  Future<void> _loadAllMenuNutrisi(List<dynamic> menuList) async {
    final komposisiService = KomposisiMakananService();
    Map<int, Map<String, double>> nutrisiMap = {};

    for (final menu in menuList) {
      final menuId = menu['menu_makanan']['id'];
      try {
        final result = await komposisiService.getAll(menuMakananId: menuId);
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
    if (mounted) {
      setState(() => _menuNutrisi = nutrisiMap);
    }
  }

  Future<void> _loadMahasiswaProfile() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      // Ambil profil jika mahasiswa atau dosen
      if (authProvider.user?.role == 'mahasiswa' ||
          authProvider.user?.role == 'dosen') {
        final data = await MahasiswaService().getMahasiswaProfile();
        if (mounted) {
          setState(() => _mahasiswaData = data['data']);
        }
      }
    } catch (e) {
      print('Error loading profile: $e');
    }
  }

  Future<void> _loadSpinWinner() async {
    setState(() => _loadingSpinWinner = true);
    try {
      final winner = await PemenangSpinService().getCurrentWinner();
      if (mounted) {
        setState(() {
          _spinWinner = winner;
          _loadingSpinWinner = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _spinWinner = null;
          _loadingSpinWinner = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          'Greenify',
          style: TextStyle(
            color: Color(0xFF2D3748),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FAFC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.history_outlined,
                color: Color(0xFF4A5568),
              ),
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PesananScreen(),
                    ),
                  ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FAFC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Badge(
                label: Text(
                  _cartItems.length.toString(),
                  style: const TextStyle(fontSize: 10),
                ),
                backgroundColor: const Color(0xFF8BC34A),
                child: const Icon(
                  Icons.shopping_cart_outlined,
                  color: Color(0xFF4A5568),
                ),
              ),
              onPressed: () => _showCart(context),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FAFC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: Stack(
                children: [
                  const Icon(Icons.person_outline, color: Color(0xFF4A5568)),
                  if (_mahasiswaData != null)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF8BC34A),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              onPressed:
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfileScreen(),
                    ),
                  ).then((_) => _loadMahasiswaProfile()),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF7FAFC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.logout_outlined, color: Color(0xFF4A5568)),
              onPressed: () async {
                await authProvider.logout();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                );
              },
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await _loadMenuHarian();
          await _loadSpinWinner();
        },
        color: const Color(0xFF8BC34A),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === SPIN WINNER SECTION (FULL WIDTH, BLUE) ===
              if (!_loadingSpinWinner &&
                  _spinWinner != null &&
                  (_spinWinner?['klaim'] ??
                          _spinWinner?['klaim'] ??
                          _spinWinner?['winner']?['klaim']) !=
                      'sudah')
                _buildSpinWinnerBanner(authProvider),
              // Header Section
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF8BC34A).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.waving_hand,
                              color: Color(0xFF8BC34A),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Selamat datang,',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Color(0xFF718096),
                                  ),
                                ),
                                Text(
                                  authProvider.user?.name ?? "User",
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2D3748),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8BC34A), Color(0xFF689F38)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.restaurant_menu,
                              color: Colors.white,
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Temukan menu favorit Anda hari ini!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Education Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: InkWell(
                  onTap:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EdukasiScreen(),
                        ),
                      ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8BC34A).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF8BC34A).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF8BC34A).withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.school,
                            color: Color(0xFF8BC34A),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Edukasi Gizi',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2D3748),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Pelajari tentang gizi dan makanan sehat',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          color: Color(0xFF8BC34A),
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Menu Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF8BC34A).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.local_fire_department,
                        color: Color(0xFF8BC34A),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Menu Harian Tersedia',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Menu Grid
              SizedBox(
                height: 320,
                child:
                    _loadingMenuHarian
                        ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF8BC34A),
                            strokeWidth: 3,
                          ),
                        )
                        : _menuHarianList.isEmpty
                        ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Icon(
                                  Icons.restaurant_outlined,
                                  size: 48,
                                  color: Colors.grey[400],
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Belum ada menu harian tersedia.',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        )
                        : FadeTransition(
                          opacity: _fadeAnimation,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            itemCount: _menuHarianList.length,
                            separatorBuilder:
                                (_, __) => const SizedBox(width: 16),
                            itemBuilder: (context, idx) {
                              final menuHarian = _menuHarianList[idx];
                              final menu = menuHarian['menu_makanan'] ?? {};
                              final fotoUrl =
                                  menu['foto_url'] ??
                                  (menu['id'] != null
                                      ? 'http://127.0.0.1:8000/api/menu-makanan/${menu['id']}/image'
                                      : null);
                              final sisaStok = menuHarian['sisa_stok'] ?? 0;
                              return _buildMenuCard(
                                menu,
                                fotoUrl,
                                sisaStok,
                                menuHarian,
                                idx,
                              );
                            },
                          ),
                        ),
              ),

              const SizedBox(height: 24),

              // (hapus bagian SPIN WINNER SECTION yang sebelumnya di bawah menu)
            ],
          ),
        ),
      ),
    );
  }

  void _addToCart(Map menuHarian) {
    setState(() {
      _cartItems.add({'menu_harian': menuHarian, 'jumlah': 1});
    });

    // Show SnackBar at the top
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.check, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 12),
            const Text('Ditambahkan ke keranjang'),
          ],
        ),
        backgroundColor: const Color(0xFF8BC34A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 32, 16, 0), // Top margin
      ),
    );
  }

  Future<void> _showCart(BuildContext context) async {
    if (_cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keranjang kosong'),
          backgroundColor: Colors.grey,
        ),
      );
      return;
    }

    // Show cart preview bottom sheet first
    final bool? shouldProceed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _CartPreview(items: _cartItems),
    );

    if (shouldProceed == true) {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => DetailPesananScreen(
                items: _cartItems,
                total: _cartItems.fold<double>(0, (sum, item) {
                  final price =
                      double.tryParse(
                        item['menu_harian']['menu_makanan']['harga'].toString(),
                      ) ??
                      0.0;
                  return sum + (price * (item['jumlah'] as int));
                }),
              ),
        ),
      );

      if (result != null) {
        try {
          await PesananService().createPesanan(result);
          setState(() => _cartItems.clear());
          if (mounted) {
            // Show success dialog with option to view orders
            await showDialog(
              context: context,
              builder:
                  (context) => AlertDialog(
                    title: const Text('Pesanan Berhasil'),
                    content: const Text('Pesanan Anda telah berhasil dibuat.'),
                    actions: [
                      TextButton(
                        child: const Text('Lihat Pesanan'),
                        onPressed: () {
                          Navigator.pop(context); // Close dialog
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PesananScreen(),
                            ),
                          );
                        },
                      ),
                      TextButton(
                        child: const Text('OK'),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: ${e.toString()}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    }
  }

  Widget _buildMenuCard(
    Map menu,
    String? fotoUrl,
    int sisaStok,
    dynamic menuHarian,
    int index,
  ) {
    final menuId = menu['id'];
    final nutrisi = _menuNutrisi[menuId] ?? {};

    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 300 + (index * 100)),
      tween: Tween<double>(begin: 0, end: 1),
      builder: (context, double value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: Container(
              width: 200,
              constraints: const BoxConstraints(
                maxHeight: 350, // Batasi tinggi maksimal card
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Section
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                        child:
                            fotoUrl != null && fotoUrl.isNotEmpty
                                ? Image.network(
                                  fotoUrl,
                                  width: 200,
                                  height: 120,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (c, e, s) =>
                                          _buildBase64OrPlaceholder(menuId),
                                )
                                : _buildBase64OrPlaceholder(menuId),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color:
                                sisaStok > 0
                                    ? const Color(0xFF8BC34A)
                                    : Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            sisaStok > 0 ? 'Tersedia' : 'Habis',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Content Section
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Jangan pakai Flexible di sini, biarkan Text tampil penuh 2 baris
                          Text(
                            menu['nama_makanan'] ?? '-',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF2D3748),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            menu['harga'] != null
                                ? 'Rp ${_formatPrice(menu['harga'])}'
                                : '-',
                            style: const TextStyle(
                              color: Color(0xFF8BC34A),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 1),
                          Row(
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                size: 14,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Stok: $sisaStok',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 1),
                          // Nutrisi pakai Flexible agar tidak overflow
                          if (nutrisi.isNotEmpty) ...[
                            Flexible(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  _nutrisiChip(
                                    'P',
                                    nutrisi['protein'],
                                    Colors.blue,
                                  ),
                                  _nutrisiChip(
                                    'K',
                                    nutrisi['karbohidrat'],
                                    Colors.orange,
                                  ),
                                  _nutrisiChip(
                                    'L',
                                    nutrisi['lemak'],
                                    Colors.red,
                                  ),
                                  _nutrisiChip(
                                    'C',
                                    nutrisi['jejak_karbon'],
                                    Colors.green,
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    sisaStok > 0
                                        ? const Color(0xFF8BC34A)
                                        : Colors.grey[300],
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                              onPressed:
                                  sisaStok > 0
                                      ? () => _addToCart(menuHarian)
                                      : null,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_shopping_cart,
                                    size: 16,
                                    color:
                                        sisaStok > 0
                                            ? Colors.white
                                            : Colors.grey[500],
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Tambah',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color:
                                          sisaStok > 0
                                              ? Colors.white
                                              : Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBase64OrPlaceholder(int? menuId) {
    if (menuId == null) return _buildPlaceholderImage();
    // Cek cache dulu
    if (_base64ImageCache.containsKey(menuId)) {
      final base64 = _base64ImageCache[menuId];
      if (base64 != null) {
        return Image.memory(
          _decodeBase64(base64),
          width: 200,
          height: 120,
          fit: BoxFit.cover,
        );
      } else {
        return _buildPlaceholderImage();
      }
    }
    // FutureBuilder untuk ambil base64 image
    return FutureBuilder<String?>(
      future: MenuMakananService().getImageBase64(menuId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData &&
            snapshot.data != null) {
          _base64ImageCache[menuId] = snapshot.data;
          return Image.memory(
            _decodeBase64(snapshot.data!),
            width: 200,
            height: 120,
            fit: BoxFit.cover,
          );
        } else {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              width: 200,
              height: 120,
              alignment: Alignment.center,
              child: const CircularProgressIndicator(strokeWidth: 2),
            );
          }
          _base64ImageCache[menuId] = null;
          return _buildPlaceholderImage();
        }
      },
    );
  }

  Uint8List _decodeBase64(String base64String) {
    // Remove data:image/...;base64, if exists
    final regex = RegExp(r'data:image/[^;]+;base64,');
    final cleaned = base64String.replaceAll(regex, '');
    return base64Decode(cleaned);
  }

  Widget _nutrisiChip(String label, double? value, Color color) {
    if (value == null || value == 0) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        '$label: ${value.toStringAsFixed(1)}g',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 200,
      height: 120,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.grey[200]!, Colors.grey[100]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(Icons.restaurant, color: Color(0xFF8BC34A), size: 48),
    );
  }

  String _formatPrice(dynamic price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  Widget _buildSpinWinnerBanner(AuthProvider authProvider) {
    final winner = _spinWinner;
    if (winner == null) return const SizedBox.shrink();

    final mahasiswa = winner['mahasiswa'];
    final user = mahasiswa?['user'];
    final winnerId = mahasiswa?['id'];
    final currentUserId = _mahasiswaData?['id'];

    final isCurrentUserWinner =
        currentUserId != null && winnerId == currentUserId;

    final Color bgColor = isCurrentUserWinner ? Colors.blue : Colors.blue[50]!;

    final Color textColor =
        isCurrentUserWinner ? Colors.white : Colors.blue[900]!;

    final Color iconColor =
        isCurrentUserWinner ? Colors.white : Colors.blue[700]!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(0),
          bottomRight: Radius.circular(0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.emoji_events, color: iconColor, size: 36),
          const SizedBox(width: 16),
          Expanded(
            child:
                isCurrentUserWinner
                    ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selamat!',
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Kamu menjadi pemenang dalam spin minggu ini.\nSilakan kunjungi kantin dan tunjukkan bukti ini.',
                          style: TextStyle(color: textColor, fontSize: 14),
                        ),
                      ],
                    )
                    : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pemenang Spin Minggu Ini',
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user?['name'] ?? '-',
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        if (user?['email'] != null)
                          Text(
                            user?['email'],
                            style: TextStyle(
                              color: textColor.withOpacity(0.7),
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
          ),
          if (isCurrentUserWinner)
            const Padding(
              padding: EdgeInsets.only(left: 8, top: 2),
              child: Icon(Icons.check_circle, color: Colors.white, size: 32),
            ),
        ],
      ),
    );
  }
}

class CartPreviewSheet extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const CartPreviewSheet({Key? key, required this.items}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final total = items.fold<double>(0, (sum, item) {
      final price =
          double.tryParse(
            item['menu_harian']['menu_makanan']['harga'].toString(),
          ) ??
          0.0;
      return sum + (price * (item['jumlah'] as int));
    });

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Keranjang Belanja',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ...items.map((item) {
                  final menuMakanan = item['menu_harian']['menu_makanan'];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            menuMakanan['nama_makanan'],
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                        Text(
                          '${item['jumlah']}x',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Rp ${total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8BC34A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Kembali'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8BC34A),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Lanjutkan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartPreview extends StatelessWidget {
  final List<Map<String, dynamic>> items;

  const _CartPreview({required this.items});

  @override
  Widget build(BuildContext context) {
    final total = items.fold<double>(0, (sum, item) {
      final price =
          double.tryParse(
            item['menu_harian']['menu_makanan']['harga'].toString(),
          ) ??
          0.0;
      return sum + (price * (item['jumlah'] as int));
    });

    // Tambahkan batasan tinggi dan scroll
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Keranjang',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ...items.map(
                (item) => ListTile(
                  title: Text(
                    item['menu_harian']['menu_makanan']['nama_makanan'],
                  ),
                  subtitle: Text('${item['jumlah']}x'),
                  trailing: Text(
                    'Rp ${item['menu_harian']['menu_makanan']['harga']}',
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                title: const Text('Total'),
                trailing: Text(
                  'Rp ${total.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF8BC34A),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8BC34A),
                  minimumSize: const Size(double.infinity, 48),
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Pesan Sekarang'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
