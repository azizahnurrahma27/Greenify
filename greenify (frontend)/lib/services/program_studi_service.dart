import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../utils/secure_storage.dart';

class ProgramStudiService {
  final String baseUrl = '${ApiConstants.baseUrl}/api/program-studi';

  Future<List<Map<String, dynamic>>> getProgramStudis() async {
    try {
      final token = await SecureStorage.getToken();
      if (token == null) throw Exception('No auth token found');

      final response = await http.get(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      // Debug log
      print('ProgramStudi GET status: ${response.statusCode}');
      print('ProgramStudi GET body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        if (jsonResponse['data'] is List) {
          return List<Map<String, dynamic>>.from(
            jsonResponse['data'].map((item) => Map<String, dynamic>.from(item)),
          );
        }
        throw Exception('Invalid data format from server');
      }
      throw Exception('Failed to load program studi: ${response.statusCode}');
    } catch (e) {
      print('Error in getProgramStudis: $e');
      throw Exception('Error getting program studi: $e');
    }
  }

  Future<Map<String, dynamic>> createProgramStudi(
    Map<String, dynamic> data,
  ) async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode(data),
      );

      print('Create ProgramStudi status: ${response.statusCode}');
      print('Create ProgramStudi body: ${response.body}');

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      throw Exception('Failed to create program studi: ${response.body}');
    } catch (e) {
      print('Error in createProgramStudi: $e');
      throw Exception('Failed to create program studi: $e');
    }
  }

  Future<Map<String, dynamic>> updateProgramStudi(
    int id,
    Map<String, dynamic> data,
  ) async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode(data),
      );

      print('Update ProgramStudi status: ${response.statusCode}');
      print('Update ProgramStudi body: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      throw Exception('Failed to update program studi: ${response.body}');
    } catch (e) {
      print('Error in updateProgramStudi: $e');
      throw Exception('Failed to update program studi: $e');
    }
  }

  Future<void> deleteProgramStudi(int id) async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.delete(
        Uri.parse('$baseUrl/$id'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      );

      print('Delete ProgramStudi status: ${response.statusCode}');
      print('Delete ProgramStudi body: ${response.body}');

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete program studi: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in deleteProgramStudi: $e');
      throw Exception('Failed to delete program studi: $e');
    }
  }
}
 