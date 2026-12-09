import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

/// Service GetX untuk menyimpan token autentikasi dan data sesi sensitif
/// secara terenkripsi menggunakan `flutter_secure_storage`.
///
/// Tidak pernah menyimpan password atau credential plaintext.
class SecureStorageService extends GetxService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _tokenKey = 'inventorypro_auth_access_token';
  static const String _refreshTokenKey = 'inventorypro_auth_refresh_token';
  static const String _userIdKey = 'inventorypro_auth_user_id';
  static const String _userEmailKey = 'inventorypro_auth_user_email';
  static const String _userNameKey = 'inventorypro_auth_user_name';
  static const String _rememberMeKey = 'inventorypro_auth_remember_me';
  static const String _rememberedEmailKey = 'inventorypro_auth_remembered_email';

  static SecureStorageService get to => Get.find<SecureStorageService>();

  /// Menyimpan access token autentikasi ke secure storage.
  Future<void> saveToken(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;
    await _write(_tokenKey, trimmed);
  }

  /// Mengambil access token dari secure storage, atau `null` jika tidak ada.
  Future<String?> getToken() async {
    final value = await _read(_tokenKey);
    if (value == null || value.trim().isEmpty) return null;
    return value.trim();
  }

  /// Menghapus access token dan metadata sesi dari secure storage.
  Future<void> clearToken() async {
    await Future.wait([
      _delete(_tokenKey),
      _delete(_refreshTokenKey),
      _delete(_userIdKey),
      _delete(_userEmailKey),
      _delete(_userNameKey),
    ]);
  }

  /// Memeriksa apakah token tersimpan di secure storage.
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Menyimpan paket token dan identitas non-sensitif pengguna setelah login/register.
  Future<void> saveSessionTokens({
    required String accessToken,
    String? refreshToken,
    String? userId,
    String? email,
    String? fullName,
  }) async {
    await saveToken(accessToken);
    if (refreshToken != null && refreshToken.trim().isNotEmpty) {
      await _write(_refreshTokenKey, refreshToken.trim());
    }
    if (userId != null && userId.trim().isNotEmpty) {
      await _write(_userIdKey, userId.trim());
    }
    if (email != null && email.trim().isNotEmpty) {
      await _write(_userEmailKey, email.trim());
    }
    if (fullName != null && fullName.trim().isNotEmpty) {
      await _write(_userNameKey, fullName.trim());
    }
  }

  /// Mengambil ringkasan identitas pengguna yang tersimpan secara aman.
  Future<({String? userId, String? email, String? fullName})>
  getStoredUserSummary() async {
    final results = await Future.wait([
      _read(_userIdKey),
      _read(_userEmailKey),
      _read(_userNameKey),
    ]);
    return (userId: results[0], email: results[1], fullName: results[2]);
  }

  /// Menyimpan preferensi Remember Me dan email terakhir (tanpa password).
  Future<void> saveRememberMe({
    required bool enabled,
    String? email,
  }) async {
    await _write(_rememberMeKey, enabled ? 'true' : 'false');
    if (enabled && email != null && email.trim().isNotEmpty) {
      await _write(_rememberedEmailKey, email.trim());
    } else if (!enabled) {
      await _delete(_rememberedEmailKey);
    }
  }

  /// Memeriksa apakah fitur Remember Me diaktifkan.
  Future<bool> isRememberMeEnabled() async {
    final raw = await _read(_rememberMeKey);
    return raw == 'true';
  }

  /// Mengambil email yang disimpan oleh fitur Remember Me, atau `null`.
  Future<String?> getRememberedEmail() async {
    final enabled = await isRememberMeEnabled();
    if (!enabled) return null;
    final email = await _read(_rememberedEmailKey);
    if (email == null || email.trim().isEmpty) return null;
    return email.trim();
  }

  Future<void> _write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      debugPrint('[SecureStorageService] write error for $key: $e');
    }
  }

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      debugPrint('[SecureStorageService] read error for $key: $e');
      return null;
    }
  }

  Future<void> _delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      debugPrint('[SecureStorageService] delete error for $key: $e');
    }
  }
}
