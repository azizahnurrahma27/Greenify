import 'package:flutter/material.dart';
import '../services/mahasiswa_service.dart';

class DetailPesananScreen extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final double total;

  const DetailPesananScreen({
    Key? key,
    required this.items,
    required this.total,
  }) : super(key: key);

  @override
  State<DetailPesananScreen> createState() => _DetailPesananScreenState();
}

class _DetailPesananScreenState extends State<DetailPesananScreen> {
  TimeOfDay _selectedTime = TimeOfDay.now();
  Map<int, String> _notes = {};
  String _selectedPaymentMethod = 'cash';
  Map<String, dynamic>? _mahasiswaData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMahasiswaData();
  }

  Future<void> _loadMahasiswaData() async {
    try {
      final data = await MahasiswaService().getMahasiswaProfile();
      setState(() {
        _mahasiswaData = data['data'];
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading mahasiswa data: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSufficientBalance =
        (() {
          final saldoRaw = _mahasiswaData?['jumlah_saldo'];
          final saldo =
              saldoRaw is num
                  ? saldoRaw.toDouble()
                  : double.tryParse(saldoRaw?.toString() ?? '0') ?? 0.0;
          return saldo >= widget.total;
        })();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Daftar Item
                        ...widget.items.asMap().entries.map((entry) {
                          final index = entry.key;
                          final item = entry.value;
                          final menuMakanan =
                              item['menu_harian']['menu_makanan'];
                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    menuMakanan['nama_makanan'],
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${item['jumlah']} x Rp ${menuMakanan['harga']}',
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    decoration: InputDecoration(
                                      hintText: 'Tambah catatan...',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                    ),
                                    onChanged: (value) {
                                      setState(() {
                                        if (value.isEmpty) {
                                          _notes.remove(index);
                                        } else {
                                          _notes[index] = value;
                                        }
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),

                        // Waktu Pengambilan
                        Card(
                          elevation: 2,
                          child: ListTile(
                            leading: const Icon(Icons.access_time),
                            title: const Text('Waktu Pengambilan'),
                            subtitle: Text(_selectedTime.format(context)),
                            trailing: TextButton(
                              onPressed: () async {
                                final TimeOfDay? time = await showTimePicker(
                                  context: context,
                                  initialTime: _selectedTime,
                                );
                                if (time != null) {
                                  setState(() => _selectedTime = time);
                                }
                              },
                              child: const Text('Ubah'),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Metode Pembayaran
                        Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Metode Pembayaran',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  value: _selectedPaymentMethod,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  items: [
                                    DropdownMenuItem(
                                      value: 'cash',
                                      child: Row(
                                        children: const [
                                          Icon(Icons.money),
                                          SizedBox(width: 8),
                                          Text('Tunai'),
                                        ],
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'qris',
                                      child: Row(
                                        children: const [
                                          Icon(Icons.qr_code),
                                          SizedBox(width: 8),
                                          Text('QRIS'),
                                        ],
                                      ),
                                    ),
                                    if (_mahasiswaData != null)
                                      DropdownMenuItem(
                                        value: 'saldo',
                                        enabled: hasSufficientBalance,
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.account_balance_wallet,
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Saldo (Rp ${_mahasiswaData!['jumlah_saldo']})',
                                              style: TextStyle(
                                                color:
                                                    hasSufficientBalance
                                                        ? null
                                                        : Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                  onChanged: (value) {
                                    setState(
                                      () => _selectedPaymentMethod = value!,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Total
                        Card(
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Pembayaran',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Rp ${widget.total.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF8BC34A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        backgroundColor: const Color(0xFF8BC34A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        final orderData = {
                          'waktu_pengambilan':
                              '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}:00',
                          'total_harga': widget.total,
                          'jumlah_pesanan': widget.items.length,
                          'metode_pembayaran': _selectedPaymentMethod,
                          'detail_pesanan':
                              widget.items
                                  .asMap()
                                  .entries
                                  .map(
                                    (entry) => {
                                      'menu_harian_id':
                                          entry.value['menu_harian']['id'],
                                      'jumlah': entry.value['jumlah'],
                                      'catatan': _notes[entry.key] ?? '',
                                    },
                                  )
                                  .toList(),
                        };
                        Navigator.pop(context, orderData);
                      },
                      child: const Text(
                        'Pesan Sekarang',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
