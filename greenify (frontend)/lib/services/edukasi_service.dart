import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../utils/secure_storage.dart';
import '../utils/constants.dart';

class EdukasiService {
  static const String baseUrl = ApiConstants.baseUrl;

  // Get authorization token
  static Future<String?> _getToken() async {
    return await SecureStorage.getToken();
  }

  // Get authorization headers
  static Future<Map<String, String>> _getHeaders({bool forImage = false, bool forMultipart = false}) async {
    final token = await _getToken();
    return {
      'Content-Type': forMultipart ? 'multipart/form-data' : 'application/json',
      'Accept': forImage ? '*/*' : 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
      'ngrok-skip-browser-warning': 'true',
    };
  }

  // Get all edukasi
  static Future<Map<String, dynamic>> getAllEdukasi() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/edukasi'),
        headers: headers,
      );

      print('Get all edukasi response: ${response.statusCode}');
      print('Response body length: ${response.body.length}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map &&
            data.containsKey('success') &&
            data.containsKey('data')) {
          
          // Log untuk debugging
          print('Success getting edukasi data');
          if (data['data'] is List) {
            final List edukasiList = data['data'];
            print('Total edukasi items: ${edukasiList.length}');
            
            // Log foto_url untuk setiap item
            for (var item in edukasiList) {
              if (item is Map && item.containsKey('foto_url')) {
                print('Foto URL: ${item['foto_url']}');
              }
            }
          }
          
          return Map<String, dynamic>.from(data);
        } else {
          return {
            'success': false,
            'message': 'Format data tidak sesuai',
            'data': [],
          };
        }
      } else {
        print('Error response: ${response.statusCode} - ${response.body}');
        return {
          'success': false,
          'message': 'HTTP Error: ${response.statusCode}',
          'data': [],
        };
      }
    } catch (e) {
      print('Exception in getAllEdukasi: $e');
      return {
        'success': false,
        'message': 'Error fetching edukasi: $e',
        'data': [],
      };
    }
  }

  // Get single edukasi by ID
  static Future<Map<String, dynamic>> getEdukasiById(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/edukasi/$id'),
        headers: headers,
      );

      print('Get edukasi by ID response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false, 
          'message': 'HTTP Error: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Exception in getEdukasiById: $e');
      return {'success': false, 'message': 'Error fetching edukasi: $e'};
    }
  }

  // Search edukasi
  static Future<Map<String, dynamic>> searchEdukasi(String query) async {
    try {
      final headers = await _getHeaders();
      final encodedQuery = Uri.encodeQueryComponent(query);
      final response = await http.get(
        Uri.parse('$baseUrl/api/edukasi/search?search=$encodedQuery'),
        headers: headers,
      );

      print('Search edukasi response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map &&
            data.containsKey('success') &&
            data.containsKey('data')) {
          return Map<String, dynamic>.from(data);
        } else {
          return {
            'success': false,
            'message': 'Format data tidak sesuai',
            'data': [],
          };
        }
      } else {
        return {
          'success': false,
          'message': 'HTTP Error: ${response.statusCode}',
          'data': [],
        };
      }
    } catch (e) {
      print('Exception in searchEdukasi: $e');
      return {
        'success': false,
        'message': 'Error searching edukasi: $e',
        'data': [],
      };
    }
  }

  // Create new edukasi
  static Future<Map<String, dynamic>> createEdukasi({
    required String judul,
    required String isi,
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    try {
      final token = await _getToken();

      var uri = Uri.parse('$baseUrl/api/edukasi');
      var request = http.MultipartRequest('POST', uri);

      // Add headers
      request.headers.addAll({
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
        'ngrok-skip-browser-warning': 'true',
      });

      // Add text fields
      request.fields['judul'] = judul;
      request.fields['isi'] = isi;

      // Add image file
      request.files.add(
        http.MultipartFile.fromBytes(
          'foto',
          imageBytes,
          filename: fileName,
          contentType: MediaType('image', 'jpeg'),
        ),
      );

      print('Sending multipart request...');
      var streamedResponse = await request.send();
      var responseBody = await streamedResponse.stream.bytesToString();

      print('Create edukasi response status: ${streamedResponse.statusCode}');
      print('Create edukasi response body: $responseBody');

      if (streamedResponse.statusCode == 200 || streamedResponse.statusCode == 201) {
        final data = jsonDecode(responseBody);
        return data;
      } else {
        return {
          'success': false,
          'message': 'HTTP Error: ${streamedResponse.statusCode}'
        };
      }
    } catch (e) {
      print('Exception in createEdukasi: $e');
      return {'success': false, 'message': 'Error creating edukasi: $e'};
    }
  }

  // Update edukasi
  static Future<Map<String, dynamic>> updateEdukasi({
    required int id,
    required String judul,
    required String isi,
    Uint8List? imageBytes,
    String? fileName,
  }) async {
    try {
      final token = await _getToken();
      final Map<String, dynamic> body = {
        '_method': 'PUT',
        'judul': judul,
        'isi': isi,
      };

      if (imageBytes != null && fileName != null) {
        body['foto'] = base64Encode(imageBytes);
        body['foto_name'] = fileName;
        body['foto_mime_type'] = 'image/jpeg';
      }

      final response = await http.post(
        Uri.parse('$baseUrl/api/edukasi/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
          'ngrok-skip-browser-warning': 'true',
        },
        body: jsonEncode(body),
      );

      print('Update edukasi response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          'success': false,
          'message': 'HTTP Error: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Exception in updateEdukasi: $e');
      return {'success': false, 'message': 'Error updating edukasi: $e'};
    }
  }

  // Delete edukasi
  static Future<Map<String, dynamic>> deleteEdukasi(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('$baseUrl/api/edukasi/$id'),
        headers: headers,
      );

      print('Delete edukasi response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        return {
          'success': false,
          'message': 'HTTP Error: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Exception in deleteEdukasi: $e');
      return {'success': false, 'message': 'Error deleting edukasi: $e'};
    }
  }

  // Get image URL for edukasi
  static String getImageUrl(int id) {
    return '$baseUrl/api/edukasi/$id/image';
  }

  // Get image as bytes for edukasi (improved with better headers)
  static Future<http.Response> getImageResponse(int id) async {
    try {
      final headers = await _getHeaders(forImage: true);
      print('Fetching image from: ${getImageUrl(id)}');
      print('Headers: $headers');
      
      final response = await http.get(
        Uri.parse(getImageUrl(id)),
        headers: headers,
      );
      
      print('Image response status: ${response.statusCode}');
      print('Image response content-type: ${response.headers['content-type']}');
      
      return response;
    } catch (e) {
      print('Exception in getImageResponse: $e');
      rethrow;
    }
  }

  // Get image as Uint8List (new method for better image handling)
  static Future<Uint8List?> getImageBytes(int id) async {
    try {
      final response = await getImageResponse(id);
      
      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        print('Failed to get image bytes: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Exception in getImageBytes: $e');
      return null;
    }
  }

  // Get base64 image data for edukasi
  static Future<String?> getImageBase64(int edukasiId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse('$baseUrl/api/edukasi/$edukasiId/image-base64'),
        headers: headers,
      );
      
      print('Get base64 image response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['image_data'];
      } else {
        print('Failed to get base64 image: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Exception in getImageBase64: $e');
      return null;
    }
  }

  // Check if image URL is valid (new utility method)
  static Future<bool> isImageUrlValid(String imageUrl) async {
    try {
      final headers = await _getHeaders(forImage: true);
      final response = await http.head(
        Uri.parse(imageUrl),
        headers: headers,
      );
      
      return response.statusCode == 200;
    } catch (e) {
      print('Exception in isImageUrlValid: $e');
      return false;
    }
  }
}