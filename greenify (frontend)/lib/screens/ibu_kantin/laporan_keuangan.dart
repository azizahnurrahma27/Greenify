import 'package:flutter/material.dart';
import '../../services/pesanan_service.dart';

class LaporanKeuanganScreen extends StatefulWidget {
  const LaporanKeuanganScreen({Key? key}) : super(key: key);

  @override
  State<LaporanKeuanganScreen> createState() => _LaporanKeuanganScreenState();
}

class _LaporanKeuanganScreenState extends State<LaporanKeuanganScreen> {
  String _filter = 'semua';
  bool _loading = true;
  String? _error;
  double? _totalKeuangan;
  double? _totalKeseluruhan;
  List<dynamic> _transaksi = [];

  @override
  void initState() {
    super.initState();
    _fetchLaporan();
  }

  Future<void> _fetchLaporan() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final laporan = await PesananService().getLaporanKeuangan(
        filter: _filter == 'semua' ? null : _filter,
      );
      setState(() {
        _totalKeuangan =
            laporan['total_keuangan'] is String
                ? double.tryParse(laporan['total_keuangan'].toString()) ?? 0.0
                : (laporan['total_keuangan'] ?? 0.0).toDouble();
        _totalKeseluruhan =
            laporan['total_keseluruhan'] is String
                ? double.tryParse(laporan['total_keseluruhan'].toString()) ??
                    0.0
                : (laporan['total_keseluruhan'] ?? 0.0).toDouble();
        _transaksi = laporan['transaksi'] ?? [];
        _loading = false;
      });
    } catch (e) {
      print('Error in _fetchLaporan: $e');
      setState(() {
        _error = 'Gagal memuat laporan keuangan';
        _loading = false;
      });
    }
  }

  String _formatRupiah(double value) {
    return 'Rp ${value.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'selesai':
        return Colors.green;
      case 'diproses':
        return Colors.orange;
      case 'siap_diambil':
        return Colors.blue;
      case 'dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Keuangan'),
        backgroundColor: const Color(0xFF8BC34A),
      ),
      body:
          _loading
              ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF8BC34A)),
              )
              : _error != null
              ? Center(
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              )
              : RefreshIndicator(
                onRefresh: _fetchLaporan,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Filter
                        Row(
                          children: [
                            const Text(
                              'Filter: ',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            DropdownButton<String>(
                              value: _filter,
                              items: const [
                                DropdownMenuItem(
                                  value: 'semua',
                                  child: Text('Semua'),
                                ),
                                DropdownMenuItem(
                                  value: 'harian',
                                  child: Text('Harian'),
                                ),
                                DropdownMenuItem(
                                  value: 'mingguan',
                                  child: Text('Mingguan'),
                                ),
                                DropdownMenuItem(
                                  value: 'bulanan',
                                  child: Text('Bulanan'),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _filter = val);
                                  _fetchLaporan();
                                }
                              },
                            ),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(
                                Icons.refresh,
                                color: Color(0xFF8BC34A),
                              ),
                              onPressed: _fetchLaporan,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Card Total Keuangan
                        Card(
                          color: const Color(0xFF8BC34A),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Keuangan (${_filter == 'semua' ? 'Semua' : _filter[0].toUpperCase() + _filter.substring(1)})',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _formatRupiah(_totalKeuangan ?? 0),
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Card Total Keseluruhan
                        Card(
                          color: Colors.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14.0),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.savings,
                                  color: Color(0xFF8BC34A),
                                ),
                                const SizedBox(width: 10),
                                const Text(
                                  'Total Keseluruhan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black54,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  _formatRupiah(_totalKeseluruhan ?? 0),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'Daftar Transaksi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _transaksi.isEmpty
                            ? const Center(
                              child: Padding(
                                padding: EdgeInsets.only(top: 32.0),
                                child: Text('Tidak ada transaksi.'),
                              ),
                            )
                            : ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _transaksi.length,
                              separatorBuilder:
                                  (_, __) => const SizedBox(height: 8),
                              itemBuilder: (context, i) {
                                final t = _transaksi[i];
                                final status = t['status'] ?? '-';
                                return Card(
                                  elevation: 1,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: _statusColor(status),
                                      child: const Icon(
                                        Icons.receipt_long,
                                        color: Colors.white,
                                      ),
                                    ),
                                    title: Text(
                                      _formatRupiah(
                                        t['total_harga'] is String
                                            ? double.tryParse(
                                                  t['total_harga'],
                                                ) ??
                                                0.0
                                            : (t['total_harga'] ?? 0.0)
                                                .toDouble(),
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Tanggal: ${t['created_at']?.substring(0, 10) ?? '-'}',
                                        ),
                                        Text(
                                          'Status: $status',
                                          style: TextStyle(
                                            color: _statusColor(status),
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        if (t['metode_pembayaran'] != null)
                                          Text(
                                            'Metode: ${t['metode_pembayaran']}',
                                          ),
                                        if (t['mahasiswa_id'] != null)
                                          Text(
                                            'Mahasiswa ID: ${t['mahasiswa_id']}',
                                          )
                                        else if (t['dosen_id'] != null)
                                          Text('Dosen ID: ${t['dosen_id']}'),
                                      ],
                                    ),
                                    trailing: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Text(
                                          'ID',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.black54,
                                          ),
                                        ),
                                        Text(
                                          '${t['id']}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                      ],
                    ),
                  ),
                ),
              ),
    );
  }
}
