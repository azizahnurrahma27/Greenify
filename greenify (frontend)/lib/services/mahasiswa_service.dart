import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../utils/secure_storage.dart';

class MahasiswaService {
  final String baseUrl = '${ApiConstants.baseUrl}/api/mahasiswa';

  Future<Map<String, dynamic>> createMahasiswa(
    Map<String, dynamic> data,
  ) async {
    try {
      final token = await SecureStorage.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode(data),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return responseData;
      } else {
        throw Exception(
          responseData['message'] ?? 'Failed to create mahasiswa',
        );
      }
    } catch (e) {
      throw Exception('Error creating mahasiswa: ${e.toString()}');
    }
  }

  Future<bool> checkProfileExists() async {
    try {
      final token = await SecureStorage.getToken();
      final userId = await SecureStorage.getUserId();

      if (userId == null) return false;

      final response = await http.get(
        Uri.parse('$baseUrl/by-user/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 404) return false;

      final data = jsonDecode(response.body);
      return data['success'] == true && data['data'] != null;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>> getMahasiswaProfile() async {
    final token = await SecureStorage.getToken();
    final userId = await SecureStorage.getUserId();

    if (userId == null) throw Exception('User ID not found');

    final response = await http.get(
      Uri.parse('$baseUrl/by-user/$userId'),
      headers: {
        'Authorization': 'Bearer $token',
        'ngrok-skip-browser-warning': 'true',
      },
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data;
    } else {
      throw Exception(data['message'] ?? 'Failed to get profile');
    }
  }

  Future<List<dynamic>> getTopCustomers() async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/mahasiswa/top-customers'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      print('Debug - Response status: ${response.statusCode}');
      print('Debug - Response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return data['data'] ?? [];
      }
      throw Exception('Failed to get top customers');
    } catch (e) {
      print('Error getting top customers: $e');
      rethrow;
    }
  }

  Future<int> getPendingOrdersCount() async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/pesanan/pending-count'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      print('Debug - Pending count raw response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final count = data['count'] ?? 0;
        print('Debug - Parsed count value: $count');
        return count;
      }
      return 0;
    } catch (e) {
      print('Error getting pending orders count: $e');
      return 0;
    }
  }

  Future<int> getPendingOrdersCountWithNgrok() async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/pesanan/pending-count'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      print('Debug - Pending count raw response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final count = data['count'] ?? 0;
        print('Debug - Parsed count value: $count');
        return count;
      }
      return 0;
    } catch (e) {
      print('Error getting pending orders count: $e');
      return 0;
    }
  }

  Future<bool> updateCoin() async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/mahasiswa/update-coin'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] ?? false;
      }
      return false;
    } catch (e) {
      print('Error updating coin: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> spinWinner() async {
    try {
      final token = await SecureStorage.getToken();
      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      print('Debug - Spinning winner...');

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/mahasiswa/spin-winner'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      print('Debug - Spin response status: ${response.statusCode}');
      print('Debug - Spin response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['winner'];
        } else {
          throw Exception(data['message'] ?? 'Spin gagal');
        }
      } else {
        final errorData = json.decode(response.body);
        throw Exception(
          errorData['message'] ?? 'HTTP Error: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Error spinning winner: $e');
      rethrow; // Lempar ulang error agar bisa ditangani di UI
    }
  }
}
