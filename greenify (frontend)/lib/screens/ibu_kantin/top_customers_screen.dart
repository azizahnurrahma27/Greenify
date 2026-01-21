import 'package:flutter/material.dart';
import '../../services/mahasiswa_service.dart';
import '../../services/pemenang_spin_service.dart';

class TopCustomersScreen extends StatefulWidget {
  final List<dynamic> customers;

  const TopCustomersScreen({Key? key, required this.customers})
    : super(key: key);

  @override
  State<TopCustomersScreen> createState() => _TopCustomersScreenState();
}

class _TopCustomersScreenState extends State<TopCustomersScreen> {
  Map<String, dynamic>? winner;
  bool spinning = false;
  int? winnerId;
  List<dynamic> customers = [];
  final _pemenangSpinService = PemenangSpinService();

  @override
  void initState() {
    super.initState();
    customers = List.from(widget.customers);
    _loadCurrentWinner();
  }

  Future<void> _loadCurrentWinner() async {
    final data = await _pemenangSpinService.getCurrentWinner();
    if (data != null) {
      setState(() {
        winner = data;
        winnerId = data['mahasiswa_id'] ?? data['id'];
      });
    }
  }

  Future<void> _refreshCustomers() async {
    try {
      final service = MahasiswaService();
      final newCustomers = await service.getTopCustomers();
      setState(() {
        customers = newCustomers;
      });
    } catch (e) {
      print('Error refreshing customers: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memuat data: $e')));
    }
  }

  Future<void> _spinWinner() async {
    if (customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak ada customer untuk di-spin')),
      );
      return;
    }

    setState(() {
      spinning = true;
      winner = null;
      winnerId = null;
    });

    try {
      // Pilih random mahasiswa dari top customers
      final random = customers..shuffle();
      final selected = random.first;
      final mahasiswaId = selected['id'];
      try {
        final result = await _pemenangSpinService.spinWinner(mahasiswaId);
        if (result != null) {
          setState(() {
            winner = result;
            winnerId = result['mahasiswa_id'] ?? result['id'];
          });
          // Cek apakah ini pemenang baru atau pemenang lama (409)
          String winnerName = '-';
          if (result['mahasiswa'] != null &&
              result['mahasiswa']['user'] != null) {
            winnerName = result['mahasiswa']['user']['name'] ?? '-';
          } else if (result['user'] != null) {
            winnerName = result['user']['name'] ?? '-';
          }
          if (winnerId == mahasiswaId) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Pemenang: $winnerName')));
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Sudah ada pemenang minggu ini: $winnerName'),
              ),
            );
          }
          await _refreshCustomers();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    } catch (e) {
      print('Error spinning winner: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() {
        spinning = false;
      });
    }
    // Setelah spin, reload winner dari server
    await _loadCurrentWinner();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF8BC34A),
        title: const Text('Top Pemesan', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon:
                spinning
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                    : const Icon(Icons.casino),
            tooltip: 'Spin Winner',
            onPressed: spinning ? null : _spinWinner,
          ),
        ],
      ),
      body: Column(
        children: [
          if (winner != null)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.emoji_events, color: Colors.amber, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Pemenang: ${winner == null ? '-' : (winner!['mahasiswa'] != null && winner!['mahasiswa']['user'] != null ? winner!['mahasiswa']['user']['name'] ?? '-' : (winner!['user'] != null ? winner!['user']['name'] ?? '-' : '-'))}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.green,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          Expanded(
            child:
                customers.isEmpty
                    ? const Center(
                      child: Text(
                        'Belum ada data customer',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                    : RefreshIndicator(
                      onRefresh: _refreshCustomers,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: customers.length,
                        itemBuilder: (context, index) {
                          final customer = customers[index];
                          final isWinner =
                              winnerId != null && customer['id'] == winnerId;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color:
                                  isWinner ? Colors.yellow[100] : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  isWinner
                                      ? Border.all(
                                        color: Colors.amber,
                                        width: 2,
                                      )
                                      : null,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Ranking number
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color:
                                        index < 3
                                            ? const Color(0xFF8BC34A)
                                            : Colors.grey[300],
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color:
                                            index < 3
                                                ? Colors.white
                                                : Colors.black87,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            customer['user']?['name'] ?? '-',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          if (isWinner)
                                            const Padding(
                                              padding: EdgeInsets.only(
                                                left: 8.0,
                                              ),
                                              child: Icon(
                                                Icons.emoji_events,
                                                color: Colors.amber,
                                                size: 20,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        customer['program_studi']?['nama'] ??
                                            '-',
                                        style: TextStyle(
                                          color: Colors.grey[600],
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF8BC34A,
                                    ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${customer['jumlah_pesanan'] ?? 0} Pesanan',
                                    style: const TextStyle(
                                      color: Color(0xFF8BC34A),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
          ),
        ],
      ),
    );
  }
}
