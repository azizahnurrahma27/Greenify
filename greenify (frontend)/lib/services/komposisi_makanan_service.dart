import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class KomposisiMakananService {
  final String baseUrl = '${ApiConstants.baseUrl}/api/komposisi-makanan';

  Future<Map<String, dynamic>> getAll({int? menuMakananId}) async {
    String url = baseUrl;
    if (menuMakananId != null) {
      url += '?menu_makanan_id=$menuMakananId';
    }
    final response = await http.get(
      Uri.parse(url),
      headers: {'ngrok-skip-browser-warning': 'true'},
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return {
          'list': List<Map<String, dynamic>>.from(data['data'] ?? []),
          'total': data['total'] ?? {},
        };
      }
      return {'list': [], 'total': {}};
    } else {
      throw Exception('Gagal memuat komposisi');
    }
  }

  Future<dynamic> getById(int id) async {
    final response = await http.get(
      Uri.parse('$baseUrl/$id'),
      headers: {'ngrok-skip-browser-warning': 'true'},
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Gagal memuat detail komposisi');
    }
  }

  Future<dynamic> create(Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
      body: json.encode(payload),
    );
    if (response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      throw Exception('Gagal menambah komposisi');
    }
  }

  Future<dynamic> update(int id, Map<String, dynamic> payload) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {
        'Content-Type': 'application/json',
        'ngrok-skip-browser-warning': 'true',
      },
      body: json.encode(payload),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Gagal mengupdate komposisi');
    }
  }

  Future<void> delete(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: {'ngrok-skip-browser-warning': 'true'},
    );
    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus komposisi');
    }
  }
}
