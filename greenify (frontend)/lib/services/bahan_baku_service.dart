import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/bahan_baku.dart';
import '../utils/constants.dart';

class BahanBakuService {
  static const String baseUrl =
      '${ApiConstants.baseUrl}/api'; // No need to add /api in routes since Laravel handles it
  // static const String baseUrl = 'http://10.0.2.2:8000/api'; // Untuk Android emulator
  // static const String baseUrl = 'http://192.168.1.xxx:8000/api'; // Untuk device fisik (ganti xxx dengan IP komputer Anda)

  static Future<List<BahanBaku>> getAllBahanBaku() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/bahan-baku'),
        headers: {
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
      );

      print('GET All - URL: $baseUrl/bahan-baku');
      print('GET All - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
          final List<dynamic> data = jsonResponse['data'];
          return data.map((json) => BahanBaku.fromJson(json)).toList();
        }
      }
      throw Exception('Response: ${response.body}');
    } catch (e) {
      print('Error getAllBahanBaku: $e');
      rethrow;
    }
  }

  static Future<BahanBaku> createBahanBaku(BahanBaku bahanBaku) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/bahan-baku'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
        body: json.encode(bahanBaku.toJson()),
      );

      print('POST - URL: $baseUrl/bahan-baku');
      print('POST - Status: ${response.statusCode}');

      if (response.statusCode == 201) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          return BahanBaku.fromJson(jsonResponse['data']);
        }
      }
      throw Exception('Gagal menambahkan bahan baku');
    } catch (e) {
      print('Error createBahanBaku: $e');
      throw Exception('Error: $e');
    }
  }

  static Future<BahanBaku> updateBahanBaku(int id, BahanBaku bahanBaku) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/bahan-baku/$id'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
        body: json.encode(bahanBaku.toJson()),
      );

      print('PUT - URL: $baseUrl/bahan-baku/$id');
      print('PUT - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          return BahanBaku.fromJson(jsonResponse['data']);
        }
      }
      throw Exception('Gagal memperbarui bahan baku');
    } catch (e) {
      print('Error updateBahanBaku: $e');
      throw Exception('Error: $e');
    }
  }

  static Future<bool> deleteBahanBaku(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/bahan-baku/$id'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
      );

      print('DELETE - URL: $baseUrl/bahan-baku/$id');
      print('DELETE - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        return jsonResponse['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error deleteBahanBaku: $e');
      throw Exception('Error: $e');
    }
  }

  static Future<List<BahanBaku>> searchBahanBaku(String query) async {
    try {
      final searchUrl = '$baseUrl/bahan-baku/search?q=$query';
      print('Search URL: $searchUrl');

      final response = await http.get(
        Uri.parse(searchUrl),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
      );

      print('SEARCH - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          final List<dynamic> data = jsonResponse['data'];
          return data.map((json) => BahanBaku.fromJson(json)).toList();
        }
      }
      throw Exception('Gagal mencari bahan baku');
    } catch (e) {
      print('Error searchBahanBaku: $e');
      throw Exception('Error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getAll() async {
    // Ambil data dari backend API
    final response = await http.get(
      Uri.parse('$baseUrl/bahan-baku'),
      headers: {
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
    );
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
        final List<dynamic> data = jsonResponse['data'];
        // Pastikan setiap item dikonversi ke Map<String, dynamic>
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
    }
    throw Exception('Gagal memuat bahan baku');
  }
}
