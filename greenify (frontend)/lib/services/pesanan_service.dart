import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../utils/secure_storage.dart';

class PesananService {
  Future<List<Map<String, dynamic>>> getPesanan() async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/pesanan'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
      );

      print('Pesanan response status: ${response.statusCode}');
      print('Pesanan response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List) {
          return data.cast<Map<String, dynamic>>();
        }
        if (data is Map && data.containsKey('data') && data['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
        throw Exception('Invalid data format from server');
      }
      throw Exception('Failed to load pesanan: ${response.statusCode}');
    } catch (e) {
      print('Error getting pesanan: $e');
      throw Exception('Failed to load pesanan: $e');
    }
  }

  Future<dynamic> createPesanan(Map<String, dynamic> data) async {
    try {
      final token = await SecureStorage.getToken();
      print('Sending pesanan data: ${json.encode(data)}'); // Debug print

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/pesanan'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
        body: json.encode(data),
      );

      print('Response status: ${response.statusCode}'); // Debug print
      print('Response body: ${response.body}'); // Debug print

      if (response.statusCode == 201) {
        return json.decode(response.body);
      }

      throw Exception(
        'Failed to create pesanan: ${response.statusCode}\n${response.body}',
      );
    } catch (e) {
      print('Error creating pesanan: $e'); // Debug print
      rethrow;
    }
  }

  Future<dynamic> updateStatus(int pesananId, String status) async {
    try {
      final token = await SecureStorage.getToken();

      print('Updating status for pesanan $pesananId to $status');

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/pesanan/$pesananId/status'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
        body: json.encode({'status': status}),
      );

      print('Update status response: ${response.statusCode}');
      print('Update status body: ${response.body}');

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
          'Failed to update status: ${response.statusCode}\n${response.body}',
        );
      }
    } catch (e) {
      print('Error updating status: $e');
      rethrow;
    }
  }

  Future<double> getTotalKeuangan() async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/pesanan/laporan-keuangan'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
      );
      print('Laporan keuangan status: ${response.statusCode}');
      print('Laporan keuangan body: ${response.body}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map &&
            data['success'] == true &&
            data.containsKey('total_keuangan')) {
          final totalKeuangan = data['total_keuangan'];
          if (totalKeuangan == null) return 0.0;
          if (totalKeuangan is num) return totalKeuangan.toDouble();
          if (totalKeuangan is String)
            return double.tryParse(totalKeuangan) ?? 0.0;
          return 0.0;
        } else {
          throw Exception(
            data['message'] ?? 'Gagal mengambil laporan keuangan',
          );
        }
      } else {
        // Print error detail
        print('Laporan keuangan error status: ${response.statusCode}');
        print('Laporan keuangan error body: ${response.body}');
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Gagal mengambil laporan keuangan');
      }
    } catch (e) {
      print('Error getTotalKeuangan: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getLaporanKeuangan({String? filter}) async {
    try {
      final token = await SecureStorage.getToken();
      final url =
          filter == null || filter == 'semua'
              ? '${ApiConstants.baseUrl}/api/pesanan/laporan-keuangan'
              : '${ApiConstants.baseUrl}/api/pesanan/laporan-keuangan?filter=$filter';
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
      );
      print('Laporan keuangan status: ${response.statusCode}');
      print('Laporan keuangan body: ${response.body}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Laporan keuangan parsed: $data'); // Debug log
        if (data is Map && data['success'] == true) {
          // Fallback jika field tidak ada
          return {
            'total_keuangan': data['total_keuangan'] ?? 0.0,
            'total_keseluruhan': data['total_keseluruhan'] ?? 0.0,
            'transaksi': data['transaksi'] ?? [],
          };
        } else {
          throw Exception(
            data['message'] ?? 'Gagal mengambil laporan keuangan',
          );
        }
      } else {
        final data = json.decode(response.body);
        // Tangani error "No query results" dengan mengembalikan data kosong
        if (data is Map &&
            data['message'] != null &&
            data['message'].toString().contains('No query results')) {
          print('No query results, returning empty laporan keuangan');
          return {
            'total_keuangan': 0.0,
            'total_keseluruhan': 0.0,
            'transaksi': [],
          };
        }
        throw Exception(data['message'] ?? 'Gagal mengambil laporan keuangan');
      }
    } catch (e) {
      print('Error getLaporanKeuangan: $e');
      // Jika error karena "No query results", kembalikan data kosong
      if (e.toString().contains('No query results')) {
        print(
          'Exception contains No query results, returning empty laporan keuangan',
        );
        return {
          'total_keuangan': 0.0,
          'total_keseluruhan': 0.0,
          'transaksi': [],
        };
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getTotalPenjualanHariIni({
    DateTime? date,
  }) async {
    final token = await SecureStorage.getToken();
    String url = '${ApiConstants.baseUrl}/api/pesanan/total-penjualan-hari-ini';
    if (date != null) {
      final dateStr =
          '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      url += '?date=$dateStr';
    }
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      // Pastikan total_penjualan_hari_ini bertipe int
      int total = 0;
      final raw = data['total_penjualan_hari_ini'];
      if (raw is int) {
        total = raw;
      } else if (raw is String) {
        total = int.tryParse(raw) ?? 0;
      } else if (raw is double) {
        total = raw.toInt();
      }
      // makanan_laku: pastikan jumlah_terjual juga int
      List<dynamic> makananLaku = [];
      if (data['makanan_laku'] is List) {
        makananLaku =
            (data['makanan_laku'] as List).map((item) {
              final jumlah = item['jumlah_terjual'];
              return {
                ...item,
                'jumlah_terjual':
                    (jumlah is int)
                        ? jumlah
                        : (jumlah is String)
                        ? int.tryParse(jumlah) ?? 0
                        : (jumlah is double)
                        ? jumlah.toInt()
                        : 0,
              };
            }).toList();
      }
      return {'total_penjualan_hari_ini': total, 'makanan_laku': makananLaku};
    }
    throw Exception('Failed to load total penjualan hari ini');
  }
}
