import 'package:flutter/material.dart';

class DetailPesananView extends StatelessWidget {
  final Map<String, dynamic> pesanan;

  const DetailPesananView({Key? key, required this.pesanan}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Pesanan #${pesanan['id']}',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card dengan Header
            _buildSectionHeader('Status Pesanan', Icons.assignment_outlined),
            const SizedBox(height: 12),
            _buildStatusCard(),

            const SizedBox(height: 28),

            // Detail Pesanan
            _buildSectionHeader('Detail Pesanan', Icons.restaurant_menu),
            const SizedBox(height: 12),
            _buildItemsCard(),

            const SizedBox(height: 28),

            // Informasi Pembayaran
            _buildSectionHeader('Informasi Pembayaran', Icons.receipt_long),
            const SizedBox(height: 12),
            _buildPaymentCard(),

            const SizedBox(height: 28),

            // Timeline Status (Optional Enhancement)
            _buildSectionHeader('Timeline', Icons.timeline),
            const SizedBox(height: 12),
            _buildTimelineCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF8BC34A).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: const Color(0xFF8BC34A), size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    return Container(
      width: double.infinity,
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Status Badge dengan Icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getStatusColor(pesanan['status']).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Icon(
                    _getStatusIcon(pesanan['status']),
                    color: _getStatusColor(pesanan['status']),
                    size: 32,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(pesanan['status']),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _formatStatus(pesanan['status']),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _getStatusDescription(pesanan['status']),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsCard() {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...List.generate(pesanan['detail_pesanans'].length, (i) {
              final detail = pesanan['detail_pesanans'][i];
              final isLast = i == pesanan['detail_pesanans'].length - 1;

              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quantity Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF8BC34A).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${detail['jumlah']}x',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Color(0xFF8BC34A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // Menu Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detail['menu_harian']['menu_makanan']['nama_makanan'],
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),

                            // Catatan jika ada
                            if (detail['catatan'] != null &&
                                detail['catatan'].toString().isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.amber.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.note_alt_outlined,
                                      size: 16,
                                      color: Colors.amber[700],
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Catatan: ${detail['catatan']}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.amber[800],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!isLast) ...[
                    const SizedBox(height: 20),
                    Divider(color: Colors.grey[200], thickness: 1),
                    const SizedBox(height: 20),
                  ],
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard() {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Total Pembayaran dengan Background Gradient
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF8BC34A).withOpacity(0.1),
                    const Color(0xFF8BC34A).withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'Rp ${pesanan['total_harga']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                      color: Color(0xFF8BC34A),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Payment Details
            Row(
              children: [
                Expanded(
                  child: _buildInfoTile(
                    'Pembayaran',
                    _formatPaymentMethod(pesanan['metode_pembayaran']),
                    _getPaymentIcon(pesanan['metode_pembayaran']),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildInfoTile(
                    'Pengambilan',
                    pesanan['waktu_pengambilan'],
                    Icons.access_time,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Perbaiki overflow di sini:
          Row(
            children: [
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineCard() {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildTimelineItem(
              'Pesanan Dibuat',
              'Pesanan berhasil dibuat',
              Icons.shopping_cart,
              true,
              true,
            ),
            _buildTimelineItem(
              'Menunggu Pembayaran',
              'Silakan lakukan pembayaran',
              Icons.payment,
              pesanan['status'] != 'menunggu_pembayaran',
              pesanan['status'] == 'menunggu_pembayaran',
            ),
            _buildTimelineItem(
              'Diproses',
              'Pesanan sedang diproses',
              Icons.kitchen,
              _isStatusCompleted('diproses'),
              pesanan['status'] == 'diproses',
            ),
            _buildTimelineItem(
              'Siap Diambil',
              'Pesanan siap untuk diambil',
              Icons.check_circle_outline,
              _isStatusCompleted('siap_diambil'),
              pesanan['status'] == 'siap_diambil',
            ),
            _buildTimelineItem(
              'Selesai',
              'Pesanan telah selesai',
              Icons.done_all,
              pesanan['status'] == 'selesai',
              false,
              isLast: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(
    String title,
    String subtitle,
    IconData icon,
    bool isCompleted,
    bool isActive, {
    bool isLast = false,
  }) {
    return Row(
      children: [
        Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color:
                    isCompleted || isActive
                        ? const Color(0xFF8BC34A)
                        : Colors.grey[300],
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color:
                    isCompleted || isActive ? Colors.white : Colors.grey[600],
                size: 20,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isCompleted ? const Color(0xFF8BC34A) : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color:
                        isCompleted || isActive
                            ? Colors.black87
                            : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  bool _isStatusCompleted(String targetStatus) {
    const statusOrder = [
      'menunggu_pembayaran',
      'diproses',
      'siap_diambil',
      'selesai',
    ];

    final currentIndex = statusOrder.indexOf(pesanan['status']);
    final targetIndex = statusOrder.indexOf(targetStatus);

    return currentIndex > targetIndex;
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

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'menunggu_pembayaran':
        return Icons.payment;
      case 'diproses':
        return Icons.kitchen;
      case 'siap_diambil':
        return Icons.check_circle_outline;
      case 'selesai':
        return Icons.done_all;
      case 'dibatalkan':
        return Icons.cancel_outlined;
      default:
        return Icons.help_outline;
    }
  }

  String _getStatusDescription(String status) {
    switch (status) {
      case 'menunggu_pembayaran':
        return 'Pesanan Anda menunggu pembayaran. Silakan lakukan pembayaran untuk melanjutkan proses pesanan.';
      case 'diproses':
        return 'Pesanan Anda sedang diproses oleh dapur. Mohon tunggu hingga pesanan siap diambil.';
      case 'siap_diambil':
        return 'Pesanan Anda sudah siap! Silakan datang untuk mengambil pesanan sesuai waktu yang telah ditentukan.';
      case 'selesai':
        return 'Pesanan telah selesai dan berhasil diambil. Terima kasih atas kepercayaan Anda!';
      case 'dibatalkan':
        return 'Pesanan telah dibatalkan. Jika ada pertanyaan, silakan hubungi customer service.';
      default:
        return 'Status pesanan tidak diketahui.';
    }
  }

  String _formatStatus(String status) {
    switch (status) {
      case 'menunggu_pembayaran':
        return 'Menunggu Pembayaran';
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
}
