import 'dart:async';

import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../remote/supabase_service.dart';
import 'secure_storage_service.dart';

/// Hasil operasi autentikasi (login / register).
class AuthOperationResult {
  const AuthOperationResult({
    required this.success,
    this.user,
    this.session,
    this.requiresEmailConfirmation = false,
    this.errorMessage,
  });

  final bool success;
  final User? user;
  final Session? session;
  final bool requiresEmailConfirmation;
  final String? errorMessage;
}

/// Service GetX untuk mengelola proses autentikasi terhadap Supabase Auth
/// serta persistensi token yang aman melalui [SecureStorageService].
class AuthService extends GetxService {
  AuthService({
    SupabaseService? supabaseService,
    SecureStorageService? secureStorageService,
    this.requestTimeout = const Duration(seconds: 15),
  }) : _supabaseService = supabaseService ?? SupabaseService.to,
       _secureStorage = secureStorageService ?? SecureStorageService.to;

  final SupabaseService _supabaseService;
  final SecureStorageService _secureStorage;
  final Duration requestTimeout;

  static AuthService get to => Get.find<AuthService>();

  /// Melakukan login menggunakan email dan password dengan batas waktu koneksi.
  Future<AuthOperationResult> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final response = await _supabaseService
          .signInWithEmail(email: email, password: password)
          .timeout(requestTimeout);

      final session = response.session;
      final user = response.user;
      if (session == null || session.accessToken.trim().isEmpty) {
        return const AuthOperationResult(
          success: false,
          errorMessage: 'Sesi login tidak ditemukan. Silakan coba lagi.',
        );
      }

      await _secureStorage.saveSessionTokens(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken,
        userId: user?.id,
        email: user?.email ?? email.trim(),
        fullName: user?.userMetadata?['full_name']?.toString(),
      );
      await _secureStorage.saveRememberMe(
        enabled: rememberMe,
        email: email.trim(),
      );

      return AuthOperationResult(
        success: true,
        user: user,
        session: session,
      );
    } on TimeoutException {
      return const AuthOperationResult(
        success: false,
        errorMessage:
            'Waktu koneksi habis saat menghubungi server. Periksa internet Anda dan coba lagi.',
      );
    } on AuthException catch (e) {
      return AuthOperationResult(
        success: false,
        errorMessage: mapAuthError(e.message),
      );
    } catch (_) {
      return const AuthOperationResult(
        success: false,
        errorMessage:
            'Terjadi kesalahan saat login. Periksa koneksi internet Anda.',
      );
    }
  }

  /// Melakukan registrasi akun baru menggunakan nama lengkap, email, dan password.
  Future<AuthOperationResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final trimmedName = name.trim();
      final response = await _supabaseService
          .signUpWithEmail(
            email: email,
            password: password,
            data: {'full_name': trimmedName},
          )
          .timeout(requestTimeout);

      final session = response.session;
      final user = response.user;
      if (session != null && session.accessToken.trim().isNotEmpty) {
        await _secureStorage.saveSessionTokens(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken,
          userId: user?.id,
          email: user?.email ?? email.trim(),
          fullName: trimmedName,
        );
        return AuthOperationResult(
          success: true,
          user: user,
          session: session,
        );
      }

      if (user != null) {
        return AuthOperationResult(
          success: true,
          user: user,
          requiresEmailConfirmation: true,
        );
      }

      return const AuthOperationResult(
        success: false,
        errorMessage: 'Tidak dapat memproses pendaftaran. Silakan coba lagi.',
      );
    } on TimeoutException {
      return const AuthOperationResult(
        success: false,
        errorMessage:
            'Waktu koneksi habis saat mendaftar. Periksa internet Anda dan coba lagi.',
      );
    } on AuthException catch (e) {
      return AuthOperationResult(
        success: false,
        errorMessage: mapAuthError(e.message),
      );
    } catch (_) {
      return const AuthOperationResult(
        success: false,
        errorMessage:
            'Terjadi kesalahan saat registrasi. Periksa koneksi internet Anda.',
      );
    }
  }

  /// Melakukan logout dari Supabase Auth dan menghapus token dari secure storage.
  Future<void> logout() async {
    try {
      if (SupabaseService.isInitialized && _supabaseService.isAuthenticated) {
        await _supabaseService.signOut().timeout(requestTimeout);
      }
    } finally {
      await clearToken();
    }
  }

  /// Mengambil token autentikasi dari `flutter_secure_storage`.
  Future<String?> getToken() {
    return _secureStorage.getToken();
  }

  /// Menghapus token autentikasi dari `flutter_secure_storage`.
  Future<void> clearToken() {
    return _secureStorage.clearToken();
  }

  /// Memeriksa apakah pengguna terautentikasi dengan token aman yang valid.
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      return false;
    }
    if (SupabaseService.isInitialized) {
      return _supabaseService.isAuthenticated;
    }
    return true;
  }

  /// Menyinkronkan token terbaru ke secure storage ketika sesi Supabase diperbarui.
  Future<void> syncTokenFromSession(Session? session) async {
    if (session == null || session.accessToken.trim().isEmpty) {
      await clearToken();
      return;
    }
    await _secureStorage.saveSessionTokens(
      accessToken: session.accessToken,
      refreshToken: session.refreshToken,
      userId: session.user.id,
      email: session.user.email,
      fullName: session.user.userMetadata?['full_name']?.toString(),
    );
  }

  /// Memastikan sesi startup konsisten dengan token di secure storage.
  Future<bool> verifyStartupSession() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      if (SupabaseService.isInitialized && _supabaseService.isAuthenticated) {
        // Jika sesi Supabase ada tetapi token secure storage tidak ditemukan,
        // sinkronkan hanya jika bukan hasil logout eksplisit, atau paksa login ulang.
        await _supabaseService.signOut().catchError((_) {});
      }
      return false;
    }
    return _supabaseService.isAuthenticated;
  }

  String mapAuthError(String rawMessage) {
    final lower = rawMessage.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Email belum diverifikasi. Silakan cek kotak masuk email Anda.';
    }
    if (lower.contains('user already registered')) {
      return 'Email sudah terdaftar. Silakan gunakan email lain atau login.';
    }
    if (lower.contains('password should be at least')) {
      return 'Password minimal 6 karakter.';
    }
    if (lower.contains('rate limit') || lower.contains('too many requests')) {
      return 'Terlalu banyak percobaan. Silakan tunggu beberapa saat.';
    }
    return rawMessage;
  }
}
