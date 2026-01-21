import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/secure_storage.dart';
import '../utils/constants.dart';

class DosenService {
  static const String baseUrl = '${ApiConstants.baseUrl}/api';

  Future<Map<String, dynamic>> createDosenProfile({
    required String nama,
    required String nidn,
    required String status,
  }) async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.post(
        Uri.parse('$baseUrl/dosen'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode({'nama': nama, 'NIDN': nidn, 'status': status}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to create profile',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<Map<String, dynamic>> getDosenProfile() async {
    try {
      final token = await SecureStorage.getToken();
      final userId = await SecureStorage.getUserId();

      if (userId == null) {
        return {'success': false, 'message': 'User ID not found'};
      }

      final response = await http.get(
        Uri.parse('$baseUrl/dosen/by-user/$userId'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to load profile',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  Future<bool> checkProfileExists() async {
    try {
      final token = await SecureStorage.getToken();
      final userId = await SecureStorage.getUserId();

      if (userId == null) return false;

      final response = await http.get(
        Uri.parse('$baseUrl/dosen/by-user/$userId'), // Fix the endpoint URL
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
      print('Error checking dosen profile: $e');
      return false;
    }
  }
}
