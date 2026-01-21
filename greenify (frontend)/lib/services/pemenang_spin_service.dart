import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PemenangSpinService {
  final _storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>?> getCurrentWinner() async {
    final token = await _storage.read(key: 'token');
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/api/pemenang-spin'),
      headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['winner'];
    }
    return null;
  }

  Future<Map<String, dynamic>?> spinWinner(int mahasiswaId) async {
    final token = await _storage.read(key: 'token');
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/api/pemenang-spin'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: json.encode({'mahasiswa_id': mahasiswaId}),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = json.decode(response.body);
      return data['winner'];
    } else if (response.statusCode == 409) {
      // Sudah ada pemenang minggu ini
      final data = json.decode(response.body);
      return data['winner'];
    } else {
      // Return error detail
      try {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Spin gagal');
      } catch (e) {
        throw Exception('Spin gagal (${response.statusCode})');
      }
    }
  }

  Future<Map<String, dynamic>?> claimWinner(int id) async {
    final token = await _storage.read(key: 'token');
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/api/pemenang-spin/$id/claim'),
      headers: {
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['winner'];
    } else if (response.statusCode == 409) {
      final data = json.decode(response.body);
      throw Exception(data['message'] ?? 'Sudah diklaim');
    } else {
      try {
        final data = json.decode(response.body);
        throw Exception(data['message'] ?? 'Klaim gagal');
      } catch (e) {
        throw Exception('Klaim gagal (${response.statusCode})');
      }
    }
  }
}
