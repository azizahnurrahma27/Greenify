import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../utils/secure_storage.dart';

class MassangeService {
  Future<List<dynamic>> getMessages(int pesananId) async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/messages?pesanan_id=$pesananId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to load messages');
    } catch (e) {
      print('Error getting messages: $e');
      rethrow;
    }
  }

  Future<dynamic> sendMessage(
    int pesananId,
    int receiverId,
    String message,
  ) async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/messages'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
        body: json.encode({
          'pesanan_id': pesananId,
          'receiver_id': receiverId,
          'message': message,
        }),
      );

      if (response.statusCode == 201) {
        return json.decode(response.body);
      }
      throw Exception('Failed to send message');
    } catch (e) {
      print('Error sending message: $e');
      rethrow;
    }
  }

  Future<void> markAsRead(int messageId) async {
    try {
      final token = await SecureStorage.getToken();
      await http.post(
        Uri.parse('${ApiConstants.baseUrl}/api/messages/$messageId/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
      );
    } catch (e) {
      print('Error marking message as read: $e');
      rethrow;
    }
  }

  Future<int> getUnreadCountForPesanan(int pesananId) async {
    try {
      final token = await SecureStorage.getToken();
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/messages?pesanan_id=$pesananId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true', // tambahkan ini
        },
      );
      if (response.statusCode == 200) {
        final List<dynamic> messages = json.decode(response.body);
        // Pesan yang belum dibaca: receiver_id == user login dan read_at == null
        final userId = await SecureStorage.getUserId();
        final unread =
            messages
                .where(
                  (msg) =>
                      msg['receiver_id'] == userId && msg['read_at'] == null,
                )
                .length;
        return unread;
      }
      return 0;
    } catch (e) {
      print('Error getting unread count: $e');
      return 0;
    }
  }
}
