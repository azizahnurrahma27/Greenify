import 'package:flutter/material.dart';
import '../services/pesanan_service.dart';
import '../services/massange_service.dart';
import '../utils/secure_storage.dart';
import 'detail_pesanan_view.dart';
import 'massange_screen.dart';

class PesananScreen extends StatefulWidget {
  final bool isIbuKantin;

  const PesananScreen({Key? key, this.isIbuKantin = false}) : super(key: key);

  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  List<dynamic> _pesananList = [];
  bool _loading = true;
  String _selectedStatus = 'semua';

  // Tambahkan map untuk unread count per pesanan
  Map<int, int> _unreadCounts = {};

  @override
  void initState() {
    super.initState();
    _loadPesanan();
  }

  Future<void> _loadPesanan() async {
    if (!mounted) return;

    setState(() => _loading = true);

    try {
      final pesanan = await PesananService().getPesanan();
      print('Loaded pesanan: $pesanan'); // Debug print
      if (!mounted) return;

      setState(() {
        _pesananList = pesanan;
        _loading = false;
      });

      // Setelah pesanan di-load, load unread count untuk setiap pesanan
      await _loadUnreadCounts();
    } catch (e) {
      print('Error in _loadPesanan: $e');
      if (!mounted) return;

      setState(() {
        _pesananList = [];
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text('Gagal memuat pesanan: ${e.toString()}')),
            ],
          ),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'Coba Lagi',
            textColor: Colors.white,
            onPressed: _loadPesanan,
          ),
        ),
      );
    }
  }

  Future<void> _loadUnreadCounts() async {
    // Ambil unread count per pesanan secara paralel
    final pesananIds = _pesananList.map<int>((p) => p['id'] as int).toList();
    final futures =
        pesananIds.map((id) async {
          try {
            final unread = await MassangeService().getUnreadCountForPesanan(id);
            return MapEntry(id, unread);
          } catch (_) {
            return MapEntry(id, 0);
          }
        }).toList();

    final results = await Future.wait(futures);
    if (mounted) {
      setState(() {
        _unreadCounts = Map.fromEntries(results);
      });
    }
  }

  List<dynamic> _getFilteredPesanan() {
    if (_selectedStatus == 'semua') {
      return _pesananList;
    }
    return _pesananList.where((p) => p['status'] == _selectedStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Pesanan',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        shadowColor: Colors.grey.withOpacity(0.1),
        surfaceTintColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.grey.withOpacity(0.1),
                  Colors.grey.withOpacity(0.3),
                  Colors.grey.withOpacity(0.1),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Filter Section with improved design
          Container(
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(
                    '',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Row(
                    children: [
                      _buildFilterChip('Semua', 'semua', Icons.all_inbox),
                      _buildFilterChip(
                        'Menunggu',
                        'menunggu_pembayaran',
                        Icons.payment,
                      ),
                      _buildFilterChip('Diproses', 'diproses', Icons.kitchen),
                      _buildFilterChip(
                        'Siap Diambil',
                        'siap_diambil',
                        Icons.check_circle_outline,
                      ),
                      _buildFilterChip('Selesai', 'selesai', Icons.done_all),
                      _buildFilterChip(
                        'Dibatalkan',
                        'dibatalkan',
                        Icons.cancel_outlined,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Pesanan List
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadPesanan,
              color: const Color(0xFF8BC34A),
              child:
                  _loading
                      ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              color: Color(0xFF8BC34A),
                              strokeWidth: 3,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Memuat pesanan...',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      )
                      : _pesananList.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                        itemCount: _getFilteredPesanan().length,
                        padding: const EdgeInsets.all(20),
                        itemBuilder: (context, index) {
                          final pesanan = _getFilteredPesanan()[index];
                          return _buildPesananCard(pesanan);
                        },
                      ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 60,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Belum ada pesanan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Pesanan Anda akan muncul di sini',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildPesananCard(Map<String, dynamic> pesanan) {
    print('Building card for pesanan: $pesanan'); // Debug print
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailPesananView(pesanan: pesanan),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with ID and Status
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
                            Icons.receipt,
                            color: Color(0xFF8BC34A),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Pesanan #${pesanan['id']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Hanya tampilkan icon chat jika status bukan selesai/dibatalkan
                        if (pesanan['status'] != 'selesai' &&
                            pesanan['status'] != 'dibatalkan')
                          Stack(
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.chat_bubble_outline,
                                  color: Color(0xFF8BC34A),
                                ),
                                tooltip: 'Chat',
                                onPressed: () async {
                                  int? receiverId;
                                  if (widget.isIbuKantin) {
                                    receiverId =
                                        pesanan['mahasiswa']?['user']?['id'];
                                  } else {
                                    receiverId = 2;
                                  }
                                  if (receiverId != null) {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => MassangeScreen(
                                              pesananId: pesanan['id'],
                                              receiverId: receiverId!,
                                            ),
                                      ),
                                    );
                                    // Setelah kembali dari chat, refresh unread count
                                    await _loadUnreadCounts();
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Tidak dapat membuka chat.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                              // Badge merah jika ada unread
                              if ((_unreadCounts[pesanan['id']] ?? 0) > 0)
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(pesanan['status']),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _formatStatus(pesanan['status']),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Order Items
                if (pesanan['detail_pesanans'] != null) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Pesanan',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(
                          pesanan['detail_pesanans'].length,
                          (i) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF8BC34A,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${pesanan['detail_pesanans'][i]['jumlah']}x',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                      color: Color(0xFF8BC34A),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    pesanan['detail_pesanans'][i]['menu_harian']['menu_makanan']['nama_makanan'],
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.black87,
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
                  const SizedBox(height: 16),
                ],

                // Total and Payment Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF8BC34A).withOpacity(0.1),
                        const Color(0xFF8BC34A).withOpacity(0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Pembayaran',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            'Rp ${pesanan['total_harga']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 18,
                              color: Color(0xFF8BC34A),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  _getPaymentIcon(pesanan['metode_pembayaran']),
                                  size: 16,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _formatPaymentMethod(
                                    pesanan['metode_pembayaran'],
                                  ),
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 6),
                              Text(
                                pesanan['waktu_pengambilan'],
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Show Mahasiswa/Dosen Info for Ibu Kantin
                if (widget.isIbuKantin &&
                    (pesanan['mahasiswa'] != null ||
                        pesanan['dosen'] != null)) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.withOpacity(0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                Icons.person_outline,
                                color: Color(0xFF8BC34A),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pemesan',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                // Tampilkan nama sesuai role
                                Text(
                                  pesanan['mahasiswa'] != null
                                      ? (pesanan['mahasiswa']['user']['name'] ??
                                          '-')
                                      : (pesanan['dosen']?['user']?['name'] ??
                                          '-'),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      pesanan['mahasiswa'] != null
                                          ? 'NPM: ${pesanan['mahasiswa']['npm'] ?? '-'}'
                                          : 'NIDN: ${pesanan['dosen']?['nidn'] ?? '-'}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.blue[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (pesanan['mahasiswa'] != null &&
                                pesanan['mahasiswa']['program_studi'] != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  pesanan['mahasiswa']['program_studi']['nama'] ??
                                      '-',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.orange[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],

                // Add Action Buttons for Ibu Kantin
                if (widget.isIbuKantin &&
                    pesanan['status'] != 'selesai' &&
                    pesanan['status'] != 'dibatalkan') ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (pesanan['status'] == 'menunggu_pembayaran') ...[
                        Expanded(
                          child: _buildActionButton(
                            'Proses Pesanan',
                            const Color(0xFF8BC34A),
                            () => _updateStatus(pesanan['id'], 'diproses'),
                          ),
                        ),
                      ] else if (pesanan['status'] == 'diproses') ...[
                        Expanded(
                          child: _buildActionButton(
                            'Siap Diambil',
                            Colors.blue,
                            () => _updateStatus(pesanan['id'], 'siap_diambil'),
                          ),
                        ),
                      ] else if (pesanan['status'] == 'siap_diambil') ...[
                        Expanded(
                          child: _buildActionButton(
                            'Selesaikan',
                            Colors.green,
                            () => _updateStatus(pesanan['id'], 'selesai'),
                          ),
                        ),
                      ],
                      const SizedBox(width: 12),
                      if (pesanan['status'] != 'selesai')
                        Expanded(
                          child: _buildActionButton(
                            'Batalkan',
                            Colors.red,
                            () => _updateStatus(pesanan['id'], 'dibatalkan'),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, Color color, VoidCallback onPressed) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      onPressed: onPressed,
      child: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }

  Future<void> _updateStatus(int pesananId, String status) async {
    try {
      final shouldUpdate = await showDialog<bool>(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text('Konfirmasi ${_formatStatus(status)}'),
              content: Text(
                'Apakah Anda yakin ingin ${_formatStatus(status).toLowerCase()} pesanan ini?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Batal'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(
                    'Ya, ${_formatStatus(status)}',
                    style: TextStyle(color: _getStatusColor(status)),
                  ),
                ),
              ],
            ),
      );

      if (shouldUpdate != true) return;
      if (!mounted) return;

      // Show loading indicator
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 12),
              Text('Mengubah status pesanan...'),
            ],
          ),
          duration: Duration(seconds: 1),
        ),
      );

      // Update status
      await PesananService().updateStatus(pesananId, status);

      if (!mounted) return;

      // Tunggu sebentar sebelum reload data agar backend sempat update
      await Future.delayed(const Duration(milliseconds: 700));

      // Reload data
      await _loadPesanan();

      if (!mounted) return;

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status pesanan berhasil diubah menjadi ${_formatStatus(status)}',
          ),
          backgroundColor: const Color(0xFF8BC34A),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildFilterChip(String label, String status, IconData icon) {
    final isSelected = _selectedStatus == status;

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedStatus = status;
            });
          },
          borderRadius: BorderRadius.circular(25),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF8BC34A) : Colors.grey[100],
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: isSelected ? const Color(0xFF8BC34A) : Colors.grey[300]!,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isSelected ? Colors.white : Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'menunggu_pembayaran':
        return Colors.orange.shade600;
      case 'diproses':
        return const Color(0xFF8BC34A);
      case 'siap_diambil':
        return Colors.blue.shade600;
      case 'selesai':
        return Colors.green.shade600;
      case 'dibatalkan':
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  String _formatStatus(String status) {
    switch (status) {
      case 'menunggu_pembayaran':
        return 'Menunggu';
      case 'diproses':
        return 'Diproses';
      case 'siap_diambil':
        return 'Siap Diambil';
      case 'selesai':
        return 'Selesai';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  String _formatPaymentMethod(String method) {
    switch (method) {
      case 'cash':
        return 'Tunai';
      case 'qris':
        return 'QRIS';
      case 'saldo':
        return 'Saldo';
      default:
        return method;
    }
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'cash':
        return Icons.money;
      case 'qris':
        return Icons.qr_code;
      case 'saldo':
        return Icons.account_balance_wallet;
      default:
        return Icons.payment;
    }
  }

  Future<Map<String, String>> getAuthHeaders() async {
    final token = await SecureStorage.getToken();
    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }
}
