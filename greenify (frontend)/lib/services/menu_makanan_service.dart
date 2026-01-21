import 'dart:convert';
import 'package:http/http.dart' as http;

class MenuMakananService {
  // Ganti IP di bawah ini dengan IP address laptop teman kamu di jaringan lokal
  static const String baseUrl = 'https://grand-discrete-marten.ngrok-free.app';

  // Headers untuk ngrok
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'ngrok-skip-browser-warning': 'true', // Skip ngrok browser warning
  };

  Map<String, String> get _multipartHeaders => {
    'Accept': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };

  Future<List<Map<String, dynamic>>> getMenuMakanan() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/menu-makanan'),
        headers: _headers,
      );
      
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      throw Exception('Failed to load menu makanan: ${response.statusCode}');
    } catch (e) {
      print('Error in getMenuMakanan: $e');
      throw Exception('Failed to load menu makanan: $e');
    }
  }

  Future<Map<String, dynamic>> createMenuMakanan(
    Map<String, dynamic> data,
  ) async {
    try {
      var uri = Uri.parse('$baseUrl/api/menu-makanan');
      var request = http.MultipartRequest('POST', uri);

      // Add headers
      request.headers.addAll(_multipartHeaders);

      // Add text fields
      request.fields.addAll({
        'nama_makanan': data['nama_makanan'].toString(),
        'harga': data['harga'].toString(),
        'deskripsi': data['deskripsi']?.toString() ?? '',
        'status_sehat': (data['status_sehat'] == true).toString(),
      });

      if (data['nama_kategori'] != null) {
        request.fields['nama_kategori'] = data['nama_kategori'].toString();
      }
      if (data['kategori_makanan_id'] != null) {
        request.fields['kategori_makanan_id'] = data['kategori_makanan_id'].toString();
      }

      // Handle image bytes
      if (data['foto'] != null) {
        List<int> imageBytes = data['foto'];
        request.files.add(
          http.MultipartFile.fromBytes(
            'foto',
            imageBytes,
            filename: data['foto_name'] ?? 'image.jpg',
          ),
        );
      }

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      print('Create response status: ${response.statusCode}');
      print('Create response body: $responseBody');

      if (response.statusCode == 201) {
        return json.decode(responseBody);
      }
      throw Exception('Failed to create menu makanan: ${responseBody}');
    } catch (e) {
      print('Error in createMenuMakanan: $e');
      throw Exception('Failed to create menu makanan: $e');
    }
  }

  Future<Map<String, dynamic>> updateMenuMakanan(
    int id,
    Map<String, dynamic> data,
  ) async {
    try {
      var uri = Uri.parse('$baseUrl/api/menu-makanan/$id');
      var request = http.MultipartRequest('POST', uri);
      
      // Add header
      request.headers.addAll(_multipartHeaders);
      
      // Laravel method spoofing for PUT
      request.fields['_method'] = 'PUT';

      // Add text fields
      if (data['nama_makanan'] != null)
        request.fields['nama_makanan'] = data['nama_makanan'].toString();
      if (data['harga'] != null)
        request.fields['harga'] = data['harga'].toString();
      if (data['deskripsi'] != null)
        request.fields['deskripsi'] = data['deskripsi'].toString();
      if (data['nama_kategori'] != null)
        request.fields['nama_kategori'] = data['nama_kategori'].toString();
      if (data['kategori_makanan_id'] != null)
        request.fields['kategori_makanan_id'] = data['kategori_makanan_id'].toString();
      if (data['status_sehat'] != null)
        request.fields['status_sehat'] = (data['status_sehat'] == true).toString();

      // Handle image bytes
      if (data['foto'] != null) {
        List<int> imageBytes = data['foto'];
        request.files.add(
          http.MultipartFile.fromBytes(
            'foto',
            imageBytes,
            filename: data['foto_name'] ?? 'image.jpg',
          ),
        );
      }
      
      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      print('Update response status: ${response.statusCode}');
      print('Update response body: $responseBody');

      if (response.statusCode == 200) {
        return json.decode(responseBody);
      }
      throw Exception('Failed to update menu makanan: ${responseBody}');
    } catch (e) {
      print('Error in updateMenuMakanan: $e');
      throw Exception('Failed to update menu makanan: $e');
    }
  }

  Future<void> deleteMenuMakanan(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/menu-makanan/$id'),
        headers: _headers,
      );
      
      print('Delete response status: ${response.statusCode}');
      print('Delete response body: ${response.body}');
      
      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete menu makanan: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in deleteMenuMakanan: $e');
      throw Exception('Failed to delete menu makanan: $e');
    }
  }

  Future<List<Map<String, dynamic>>> searchMenuMakanan(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/menu-makanan/search?search=$query'),
        headers: _headers,
      );
      
      print('Search response status: ${response.statusCode}');
      print('Search response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      throw Exception('Failed to search menu makanan: ${response.statusCode}');
    } catch (e) {
      print('Error in searchMenuMakanan: $e');
      throw Exception('Failed to search menu makanan: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getKategoriMakanan() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/kategori-makanan'),
        headers: _headers,
      );
      
      print('Kategori response status: ${response.statusCode}');
      print('Kategori response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      }
      throw Exception('Failed to load kategori makanan: ${response.statusCode}');
    } catch (e) {
      print('Error in getKategoriMakanan: $e');
      throw Exception('Failed to load kategori makanan: $e');
    }
  }

  // Method to get image as bytes from URL
  Future<List<int>?> getImageBytes(String imageUrl) async {
    try {
      final response = await http.get(
        Uri.parse(imageUrl),
        headers: _multipartHeaders,
      );
      if (response.statusCode == 200) {
        return response.bodyBytes;
      }
      return null;
    } catch (e) {
      print('Error getting image bytes: $e');
      return null;
    }
  }

  // Method to get base64 image data
  Future<String?> getImageBase64(int menuId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/menu-makanan/$menuId/image-base64'),
        headers: _headers,
      );
      
      print('Image base64 response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['image_data'];
      }
      return null;
    } catch (e) {
      print('Error getting base64 image: $e');
      return null;
    }
  }

  Future<List<dynamic>> getAll() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/menu-makanan'),
        headers: _headers,
      );
      
      print('GetAll response status: ${response.statusCode}');
      print('GetAll response body: ${response.body}');
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Gagal memuat menu makanan: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getAll: $e');
      throw Exception('Gagal memuat menu makanan: $e');
    }
  }

  Future<Map<String, dynamic>> toggleMenuHarian({
    required int menuMakananId,
    required bool aktif,
    int? kuotaTersedia,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/api/menu-makanan/$menuMakananId/toggle-harian');
      final body = {
        'action': aktif ? 'aktifkan' : 'nonaktifkan',
        if (aktif && kuotaTersedia != null)
          'kuota_tersedia': kuotaTersedia.toString(),
      };
      
      final response = await http.post(
        uri, 
        body: body,
        headers: _multipartHeaders,
      );
      
      print('Toggle response status: ${response.statusCode}');
      print('Toggle response body: ${response.body}');
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Gagal toggle menu harian: ${response.body}');
    } catch (e) {
      print('Error in toggleMenuHarian: $e');
      throw Exception('Gagal toggle menu harian: $e');
    }
  }

  Future<List<dynamic>> getMenuHarianAktif({
    bool includeAllStatus = false,
  }) async {
    try {
      final url = includeAllStatus
          ? '$baseUrl/api/menu-harian?all_status=1'
          : '$baseUrl/api/menu-harian';
      
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );
      
      print('Menu harian response status: ${response.statusCode}');
      print('Menu harian response body: ${response.body}');
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Gagal memuat menu harian: ${response.statusCode}');
    } catch (e) {
      print('Error in getMenuHarianAktif: $e');
      throw Exception('Gagal memuat menu harian: $e');
    }
  }
}