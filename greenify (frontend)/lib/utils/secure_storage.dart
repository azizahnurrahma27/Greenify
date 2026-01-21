import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  static const _storage = FlutterSecureStorage();

  static Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }

  static Future<void> setToken(String token) async {
    await _storage.write(key: 'token', value: token);
  }

  static Future<void> deleteToken() async {
    await _storage.delete(key: 'token');
  }

  static Future<int?> getUserId() async {
    // Asumsi user id disimpan dengan key 'user_id'
    final idStr = await _storage.read(key: 'user_id');
    if (idStr == null) return null;
    return int.tryParse(idStr);
  }

  static Future<void> setUserId(String userId) async {
    await _storage.write(key: 'user_id', value: userId);
  }

  static Future<void> removeUserId() async {
    await _storage.delete(key: 'user_id');
  }
}
