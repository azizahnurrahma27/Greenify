import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:typed_data';
import 'dart:convert';
import '../bahan_baku_screen.dart';
import 'program_studi_screen.dart';
import 'menu_makanan_screen.dart' as menu_makanan;
import 'komposisi_makanan_screen.dart';
import '../../services/menu_makanan_service.dart';
import '../../services/mahasiswa_service.dart';
import '../../services/pesanan_service.dart';
import '../../services/pemenang_spin_service.dart';
import '../login_screen.dart';
import '../pesanan_screen.dart';
import 'top_customers_screen.dart';
import 'laporan_keuangan.dart';
import 'laporan_penjualan.dart';
import 'klaim_pemenang.dart';

class IbuKantinDashboardScreen extends StatefulWidget {
  const IbuKantinDashboardScreen({Key? key}) : super(key: key);

  @override
  State<IbuKantinDashboardScreen> createState() =>
      _IbuKantinDashboardScreenState();
}

class _IbuKantinDashboardScreenState extends State<IbuKantinDashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;
  List<dynamic> _menuHarianList = [];
  bool _loadingMenuHarian = true;
  List<dynamic> _topCustomers = [];
  bool _loadingTopCustomers = true;
  Timer? _refreshTimer;
  int _pendingOrders = 0;
  double? _totalPendapatanHariIni;
  int? _totalPenjualanHariIni;
  List<dynamic> _topMakananLaku = []; // Tambahkan ini
  final MenuMakananService _menuMakananService = MenuMakananService();
  final Map<int, String?> _base64ImageCache = {};

  // Tambahkan state untuk pemenang spin
  Map<String, dynamic>? _spinWinner;
  bool _loadingSpinWinner = true;

  @override
  void initState() {
    super.initState();
    _loadMenuHarian();
    _loadTopCustomers();
    _loadPendingOrders();
    _loadPendapatanHariIni();
    _loadTotalPenjualanHariIni(); // <-- Sudah ada

    // Timer untuk pending orders & pendapatan hari ini
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      _loadPendingOrders();
      _loadPendapatanHariIni();
      _loadTotalPenjualanHariIni(); // <-- Tambahkan ini
    });

    // Load pemenang spin
    _loadSpinWinner();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadMenuHarian() async {
    if (!mounted) return;

    setState(() {
      _loadingMenuHarian = true;
    });
    try {
      final list = await MenuMakananService().getMenuHarianAktif();
      if (!mounted) return;

      setState(() {
        _menuHarianList = list;
        _loadingMenuHarian = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _menuHarianList = [];
        _loadingMenuHarian = false;
      });
    }
  }

  Future<void> _loadTopCustomers() async {
    setState(() => _loadingTopCustomers = true);
    try {
      final customers = await MahasiswaService().getTopCustomers();
      print('Debug - Loaded customers: $customers');
      setState(() {
        _topCustomers = customers;
        _loadingTopCustomers = false;
      });
    } catch (e) {
      print('Error loading top customers: $e');
      setState(() {
        _topCustomers = [];
        _loadingTopCustomers = false;
      });
    }
  }

  Future<void> _loadPendingOrders() async {
    if (!mounted) return;

    try {
      // Patch: tambahkan header ngrok agar tidak dapat HTML warning
      final count = await MahasiswaService().getPendingOrdersCountWithNgrok();
      if (!mounted) return;

      setState(() {
        _pendingOrders = count;
      });
    } catch (e) {
      print('Error loading pending orders: $e');
    }
  }

  Future<void> _loadPendapatanHariIni() async {
    try {
      final laporan = await PesananService().getLaporanKeuangan(
        filter: 'harian',
      );
      print('Laporan keuangan harian: $laporan'); // Debug log
      if (!mounted) return;
      setState(() {
        // Pastikan fallback ke 0 jika null/empty
        final total = laporan['total_keuangan'];
        if (total == null || total == '' || total == false) {
          _totalPendapatanHariIni = 0.0;
        } else if (total is String) {
          _totalPendapatanHariIni = double.tryParse(total) ?? 0.0;
        } else if (total is num) {
          _totalPendapatanHariIni = total.toDouble();
        } else {
          _totalPendapatanHariIni = 0.0;
        }
      });
    } catch (e) {
      print('Error _loadPendapatanHariIni: $e'); // Debug log
      if (!mounted) return;
      setState(() {
        _totalPendapatanHariIni = 0.0;
      });
    }
  }

  Future<void> _loadTotalPenjualanHariIni() async {
    try {
      final result = await PesananService().getTotalPenjualanHariIni();
      if (!mounted) return;
      setState(() {
        _totalPenjualanHariIni = result['total_penjualan_hari_ini'] ?? 0;
        // Ambil 3 makanan terlaris
        final makananLaku = result['makanan_laku'] ?? [];
        _topMakananLaku = makananLaku.take(3).toList();
      });
    } catch (e) {
      print('Error _loadTotalPenjualanHariIni: $e');
      if (!mounted) return;
      setState(() {
        _totalPenjualanHariIni = 0;
        _topMakananLaku = [];
      });
    }
  }

  Future<void> _loadSpinWinner() async {
    setState(() => _loadingSpinWinner = true);
    try {
      final winner = await PemenangSpinService().getCurrentWinner();
      if (!mounted) return;
      setState(() {
        _spinWinner = winner;
        _loadingSpinWinner = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _spinWinner = null;
        _loadingSpinWinner = false;
      });
    }
  }

  List<dynamic> _getFilteredAndSortedCustomers() {
    try {
      var customers =
          _topCustomers
              .where((c) => c != null && c['jumlah_pesanan'] != null)
              .toList()
            ..sort(
              (a, b) => (b['jumlah_pesanan'] ?? 0).compareTo(
                a['jumlah_pesanan'] ?? 0,
              ),
            );

      // Put top customer in center
      if (customers.length >= 3) {
        return [customers[1], customers[0], customers[2]]; // [2nd, 1st, 3rd]
      }
      return customers;
    } catch (e) {
      print('Error filtering customers: $e');
      return [];
    }
  }

  String _formatRupiah(double value) {
    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        backgroundColor: const Color(0xFF8BC34A),
        elevation: 0,
        title: const Text(
          'KANTIN',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
          ),
        ],
      ),
      endDrawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF8BC34A),
                image: DecorationImage(
                  image: NetworkImage(
                    'https://img.freepik.com/free-photo/healthy-vegetables-wooden-table_1150-38014.jpg',
                  ),
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Color(0x88000000),
                    BlendMode.darken,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: const [
                  Text(
                    'Menu Ibu Kantin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                ],
              ),
            ),
            _buildDrawerItem(Icons.dashboard, 'Dashboard'),
            _buildDrawerItem(Icons.restaurant_menu, 'Menu Makanan'),
            const Divider(),
            _buildDrawerItem(Icons.inventory, 'Bahan Baku'),
            _buildDrawerItem(Icons.school, 'Program Studi'),
            _buildDrawerItem(Icons.list, 'Komposisi Makanan'),
            _buildDrawerItem(Icons.attach_money, 'Laporan Keuangan'),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFF8BC34A)),
              title: const Text(
                'Logout',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              onTap: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });

          switch (index) {
            case 0:
              _navigateToMenu();
              break;
            case 1:
              _navigateToPesanan();
              break;
          }
        },
        selectedItemColor: const Color(0xFF8BC34A),
        unselectedItemColor: Colors.grey,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'List Menu',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none, // Allow badge to overflow
              children: [
                const Icon(Icons.shopping_cart),
                if (_pendingOrders > 0)
                  Positioned(
                    right: -8,
                    top: -6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        _pendingOrders <= 99 ? '$_pendingOrders' : '99+',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Pesanan Masuk',
          ),
        ],
      ),
      body: ListView(
        children: [
          // Header section with green background
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF8BC34A),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Dashboard',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // Total Penjualan Hari Ini Section (card baru)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LaporanPenjualanScreen(),
                  ),
                );
              },
              child: Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.shopping_bag,
                        color: Color(0xFF8BC34A),
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Penjualan Hari Ini',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF8BC34A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_totalPenjualanHariIni ?? 0} item',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Tambahkan: 3 Makanan Terlaris Hari Ini
          if (_topMakananLaku.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.emoji_events, color: Color(0xFF8BC34A)),
                          SizedBox(width: 8),
                          Text(
                            '3 Makanan Terlaris Hari Ini',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF8BC34A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._topMakananLaku.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final makanan = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: _getRankingColor(idx),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Center(
                                  child: Text(
                                    '${idx + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  makanan['nama_makanan'] ?? '-',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                              Text(
                                '${makanan['jumlah_terjual'] ?? 0}x',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF8BC34A),
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            ),

          // Total Pendapatan Hari Ini Section (tetap)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const LaporanKeuanganScreen(),
                  ),
                );
              },
              child: Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.attach_money,
                        color: Color(0xFF8BC34A),
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Pendapatan Hari Ini',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF8BC34A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatRupiah(_totalPendapatanHariIni ?? 0),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Top Customers Section
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // === SPIN WINNER SECTION (pindahkan ke sini, di atas Top 3 Pemesan) ===
                if (!_loadingSpinWinner && _spinWinner != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildSpinWinnerCard(),
                  ),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF8BC34A).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.people_alt_outlined,
                        color: Color(0xFF8BC34A),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Top 3 Pemesan Terbanyak',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _loadingTopCustomers
                    ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF8BC34A),
                        strokeWidth: 2,
                      ),
                    )
                    : _topCustomers.isEmpty
                    ? Center(
                      child: Text(
                        'Belum ada data pemesan',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    )
                    : Column(
                      children: [
                        SizedBox(
                          height: 240,
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children:
                                    _getFilteredAndSortedCustomers().take(3).toList().asMap().entries.map((
                                      entry,
                                    ) {
                                      final index = entry.key;
                                      final customer = entry.value;
                                      final isFirst =
                                          index == 1; // Center position
                                      final isSecond =
                                          index == 0; // Left position
                                      final isThird =
                                          index == 2; // Right position

                                      double getProfileSize() {
                                        // Make all profile pictures the same size
                                        return 80;
                                      }

                                      double getBottomMargin() {
                                        // Uniform bottom margin
                                        return 0;
                                      }

                                      String getPositionLabel() {
                                        if (isFirst) return 'Top 1';
                                        if (isSecond) return 'Top 2';
                                        return 'Top 3';
                                      }

                                      Color getPositionColor() {
                                        if (isFirst) return Colors.amber;
                                        if (isSecond) return Colors.grey[400]!;
                                        if (isThird) return Colors.brown[300]!;
                                        return Colors.grey[300]!; // fallback
                                      }

                                      return Expanded(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            // Position Label
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: getPositionColor()
                                                    .withOpacity(0.2),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                getPositionLabel(),
                                                style: TextStyle(
                                                  color: getPositionColor(),
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            // Trophy/Medal Icon
                                            Icon(
                                              Icons.emoji_events,
                                              color: getPositionColor(),
                                              size: 32,
                                            ),
                                            const SizedBox(height: 8),
                                            // Profile Picture
                                            Container(
                                              width: getProfileSize(),
                                              height: getProfileSize(),
                                              margin: EdgeInsets.only(
                                                bottom: getBottomMargin(),
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                  color:
                                                      isFirst
                                                          ? Colors.amber
                                                          : isSecond
                                                          ? Colors.grey[400]!
                                                          : Colors.brown[300]!,
                                                  width: isFirst ? 4 : 3,
                                                ),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: Colors.black
                                                        .withOpacity(0.1),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 4),
                                                  ),
                                                ],
                                              ),
                                              child: Center(
                                                child: Text(
                                                  (customer['user']?['name'] ??
                                                          'U')
                                                      .toString()
                                                      .substring(0, 1)
                                                      .toUpperCase(),
                                                  style: TextStyle(
                                                    color:
                                                        isFirst
                                                            ? Colors.amber
                                                            : isSecond
                                                            ? Colors.grey[400]
                                                            : Colors.brown[300],
                                                    fontSize: isFirst ? 40 : 24,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            // Name and Order count
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                  ),
                                              child: Column(
                                                children: [
                                                  Text(
                                                    customer['user']?['name'] ??
                                                        '-',
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize:
                                                          isFirst ? 16 : 14,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  // Order Count Label
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                          vertical: 4,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: getPositionColor()
                                                          .withOpacity(0.2),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    child: Column(
                                                      children: [
                                                        Text(
                                                          'Total Pesanan',
                                                          style: TextStyle(
                                                            color:
                                                                getPositionColor(),
                                                            fontSize: 10,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                          ),
                                                        ),
                                                        Text(
                                                          '${customer['jumlah_pesanan'] ?? 0}',
                                                          style: TextStyle(
                                                            color:
                                                                getPositionColor(),
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 14,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => TopCustomersScreen(
                                      customers: _topCustomers,
                                    ),
                              ),
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Text(
                                'Lihat Semua',
                                style: TextStyle(
                                  color: Color(0xFF8BC34A),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Icon(
                                Icons.chevron_right,
                                color: Color(0xFF8BC34A),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
              ],
            ),
          ),

          // Menu Harian Section - GoFood Style
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header dengan View All
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF8BC34A).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.restaurant_menu,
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
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: _navigateToMenu,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8BC34A).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Lihat Semua',
                          style: TextStyle(
                            color: Color(0xFF8BC34A),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Menu Cards
                SizedBox(
                  height: 240,
                  child:
                      _loadingMenuHarian
                          ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF8BC34),
                              strokeWidth: 2,
                            ),
                          )
                          : _menuHarianList.isEmpty
                          ? _buildEmptyMenuState()
                          : ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _menuHarianList.length,
                            separatorBuilder:
                                (_, __) => const SizedBox(width: 16),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            itemBuilder: (context, idx) {
                              final menuHarian = _menuHarianList[idx];
                              final menu = menuHarian['menu_makanan'] ?? {};
                              final fotoUrl =
                                  menu['foto_url'] ??
                                  (menu['id'] != null
                                      ? 'http://127.0.0.1:8000/api/menu-makanan/${menu['id']}/image'
                                      : null);

                              return _buildMenuCard(menuHarian, menu, fotoUrl);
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

  Widget _buildMenuCard(dynamic menuHarian, Map menu, String? fotoUrl) {
    final sisaStok = menuHarian['sisa_stok'] ?? 0;
    final kuotaTersedia = menuHarian['kuota_tersedia'] ?? 0;
    final stockPercentage = kuotaTersedia > 0 ? sisaStok / kuotaTersedia : 0.0;
    final int? menuId = menu['id'];

    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image section with badge
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child:
                    fotoUrl != null && fotoUrl.isNotEmpty
                        ? Image.network(
                          fotoUrl,
                          width: 180,
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (c, e, s) => _buildBase64OrPlaceholder(menuId),
                        )
                        : _buildBase64OrPlaceholder(menuId),
              ),
              // Discount/Promo badge (optional)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'POPULER',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              // Stock indicator
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getStockColor(stockPercentage),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Stok: $sisaStok',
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
          // Content section
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Food name
                  Text(
                    menu['nama_makanan'] ?? '-',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.black87,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Rating (mock data)
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 14),
                      const SizedBox(width: 4),
                      const Text(
                        '4.5',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 2,
                        height: 2,
                        decoration: const BoxDecoration(
                          color: Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '15 min',
                        style: TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Price and add button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          menu['harga'] != null
                              ? 'Rp ${_formatPrice(menu['harga'])}'
                              : '-',
                          style: const TextStyle(
                            color: Color(0xFF8BC34A),
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
          width: 180,
          height: 120,
          fit: BoxFit.cover,
        );
      } else {
        return _buildPlaceholderImage();
      }
    }
    // FutureBuilder untuk ambil base64 image
    return FutureBuilder<String?>(
      future: _menuMakananService.getImageBase64(menuId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            snapshot.hasData &&
            snapshot.data != null) {
          _base64ImageCache[menuId] = snapshot.data;
          return Image.memory(
            _decodeBase64(snapshot.data!),
            width: 180,
            height: 120,
            fit: BoxFit.cover,
          );
        } else {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              width: 180,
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

  Widget _buildPlaceholderImage() {
    return Container(
      width: 180,
      height: 120,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF8BC34A).withOpacity(0.1),
            const Color(0xFF8BC34A).withOpacity(0.2),
          ],
        ),
      ),
      child: const Icon(Icons.fastfood, color: Color(0xFF8BC34A), size: 40),
    );
  }

  Widget _buildEmptyMenuState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(40),
            ),
            child: Icon(
              Icons.restaurant_menu,
              color: Colors.grey[400],
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada menu tersedia',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Menu harian akan muncul di sini',
            style: TextStyle(color: Colors.grey[500], fontSize: 12),
          ),
        ],
      ),
    );
  }

  Color _getStockColor(double percentage) {
    if (percentage > 0.5) return const Color(0xFF8BC34A);
    if (percentage > 0.2) return Colors.orange;
    return Colors.red;
  }

  String _formatPrice(dynamic price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
  }

  Widget _buildDrawerItem(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF8BC34A)),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
      onTap: () {
        Navigator.pop(context);
        switch (title) {
          case 'Dashboard':
            break;
          case 'Menu Makanan':
            _navigateToMenu();
            break;
          case 'Bahan Baku':
            _navigateToStok();
            break;
          case 'Pesan':
            _navigateToPesan();
            break;
          case 'Program Studi':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProgramStudiScreen(),
              ),
            );
            break;
          case 'Komposisi Makanan':
            _navigateToKomposisiMakanan();
            break;
          case 'Laporan Keuangan':
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const LaporanKeuanganScreen(),
              ),
            );
            break;
          default:
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Fitur $title akan segera hadir')),
            );
        }
      },
    );
  }

  void _navigateToStok() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BahanBakuScreen()),
    );
  }

  void _navigateToPesan() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur Pesan akan segera hadir')),
    );
  }

  void _navigateToMenu() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => menu_makanan.MenuMakananScreen(
              onMenuHarianChanged:
                  _loadMenuHarian, // callback untuk reload dashboard
            ),
      ),
    );
  }

  void _navigateToPesanan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PesananScreen(isIbuKantin: true),
      ),
    );
    // Setelah kembali dari halaman pesanan, refresh pendapatan hari ini
    _loadPendapatanHariIni();
  }

  void _navigateToKomposisiMakanan() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => KomposisiMakananScreen()),
    );
  }

  // Tambahkan fungsi untuk warna ranking badge
  Color _getRankingColor(int index) {
    switch (index) {
      case 0:
        return const Color(0xFFFFD700); // Gold
      case 1:
        return const Color(0xFFC0C0C0); // Silver
      case 2:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return const Color(0xFF8BC34A); // Green
    }
  }

  Widget _buildSpinWinnerCard() {
    final winner = _spinWinner;
    if (winner == null) return const SizedBox.shrink();

    final mahasiswa = winner['mahasiswa'];
    final user = mahasiswa?['user'];
    final klaim = winner['klaim'];

    return Card(
      color: const Color(0xFF8BC34A),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.emoji_events, color: Colors.white, size: 36),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pemenang Spin Minggu Ini',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?['name'] ?? '-',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  if (user?['email'] != null)
                    Text(
                      user?['email'],
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Chip(
                        label: Text(
                          klaim == 'sudah' ? 'SUDAH DIKLAIM' : 'BELUM DIKLAIM',
                          style: TextStyle(
                            color:
                                klaim == 'sudah' ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor:
                            klaim == 'sudah' ? Colors.green : Colors.yellow,
                      ),
                      const SizedBox(width: 8),
                      if (klaim == 'belum')
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF8BC34A),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                          ),
                          onPressed: () async {
                            // Navigasi ke halaman klaim dan dapatkan hasilnya
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) =>
                                        KlaimPemenangScreen(winner: winner),
                              ),
                            );
                            // Setelah klaim, reload winner
                            await _loadSpinWinner();
                            // Jika klaim gagal, tampilkan snackbar
                            if (result is String && result.isNotEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(result),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          },
                          child: const Text('Klaim Hadiah'),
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
}
