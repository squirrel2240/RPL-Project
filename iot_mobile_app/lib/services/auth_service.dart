import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Penyimpanan token JWT terenkripsi (Android Keystore / iOS Keychain)
class AuthService {
  static const String _tokenKey = 'jwt_token';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
  }
}
