import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/routes/app_routes.dart';
import '../../../data/remote/supabase_service.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/secure_storage_service.dart';
import '../../items/controllers/item_controller.dart';
import '../../notifications/controllers/notification_controller.dart';
import '../../sync/controllers/sync_controller.dart';
import '../../transactions/controllers/stock_transaction_controller.dart';

/// Controller GetX untuk mengelola autentikasi pengguna (Login, Register, Logout,
/// token secure storage, Remember Me, dan manajemen sesi).
class AuthController extends GetxController {
  AuthController({
    SupabaseService? supabaseService,
    SecureStorageService? secureStorageService,
    AuthService? authService,
  }) : _supabaseService = supabaseService ?? SupabaseService.to,
       _secureStorage =
           secureStorageService ??
           (Get.isRegistered<SecureStorageService>()
               ? Get.find<SecureStorageService>()
               : SecureStorageService()),
       _authService =
           authService ??
           (Get.isRegistered<AuthService>()
               ? Get.find<AuthService>()
               : AuthService(
                   supabaseService: supabaseService ?? SupabaseService.to,
                   secureStorageService:
                       secureStorageService ??
                       (Get.isRegistered<SecureStorageService>()
                           ? Get.find<SecureStorageService>()
                           : SecureStorageService()),
                 ));

  final SupabaseService _supabaseService;
  final SecureStorageService _secureStorage;
  final AuthService _authService;

  final RxBool isLoading = false.obs;
  final RxBool obscureLoginPassword = true.obs;
  final RxBool obscureRegisterPassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;
  final RxBool rememberMe = false.obs;
  final RxBool hasStoredToken = false.obs;
  final RxString rememberedEmail = ''.obs;
  final RxnString authErrorMessage = RxnString();
  final Rxn<User> currentUser = Rxn<User>();

  StreamSubscription<AuthState>? _authSubscription;

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  @override
  void onInit() {
    super.onInit();
    currentUser.value = _supabaseService.currentUser;
    _restoreAuthPreferences();

    if (SupabaseService.isInitialized) {
      _authSubscription = _supabaseService.authStateChanges.listen((authState) {
        currentUser.value = authState.session?.user;
        if (authState.event == AuthChangeEvent.tokenRefreshed ||
            authState.event == AuthChangeEvent.signedIn) {
          _authService.syncTokenFromSession(authState.session);
          hasStoredToken.value =
              authState.session?.accessToken.isNotEmpty ?? false;
        } else if (authState.event == AuthChangeEvent.signedOut) {
          hasStoredToken.value = false;
        }
      });
    }
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }

  Future<void> _restoreAuthPreferences() async {
    if (Get.testMode) return;
    final enabled = await _secureStorage.isRememberMeEnabled();
    rememberMe.value = enabled;
    if (enabled) {
      final email = await _secureStorage.getRememberedEmail();
      if (email != null) {
        rememberedEmail.value = email;
      }
    }
    hasStoredToken.value = await _secureStorage.hasToken();
  }

  /// Nama pengguna yang sedang login (dari metadata `full_name` atau email).
  String get displayName {
    final user = currentUser.value;
    if (user == null) return 'Pengguna';
    final fullName = user.userMetadata?['full_name']?.toString().trim();
    if (fullName != null && fullName.isNotEmpty) {
      return fullName;
    }
    return user.email ?? 'Pengguna';
  }

  /// Email pengguna yang sedang login.
  String get userEmail => currentUser.value?.email ?? '-';

  /// Membersihkan pesan error autentikasi di layar.
  void clearError() {
    authErrorMessage.value = null;
  }

  /// Mengambil token autentikasi tersimpan dari `flutter_secure_storage`.
  Future<String?> getToken() => _authService.getToken();

  /// Memeriksa status login aktif berdasarkan token secure storage & sesi.
  Future<bool> isLoggedIn() async {
    final loggedIn = await _authService.isLoggedIn();
    hasStoredToken.value = loggedIn;
    return loggedIn;
  }

  /// Menghapus token autentikasi dari `flutter_secure_storage`.
  Future<void> clearToken() async {
    await _authService.clearToken();
    hasStoredToken.value = false;
  }

  /// Validasi input nama lengkap.
  String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Nama lengkap wajib diisi.';
    }
    if (trimmed.length < 2) {
      return 'Nama lengkap minimal 2 karakter.';
    }
    return null;
  }

  /// Validasi input email.
  String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email wajib diisi.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Format email tidak valid.';
    }
    return null;
  }

  /// Validasi input password.
  String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Password wajib diisi.';
    }
    if (password.length < 6) {
      return 'Password minimal 6 karakter.';
    }
    return null;
  }

  /// Validasi konfirmasi password agar sama dengan password.
  String? validateConfirmPassword(String? value, String password) {
    final confirm = value ?? '';
    if (confirm.isEmpty) {
      return 'Konfirmasi password wajib diisi.';
    }
    if (confirm != password) {
      return 'Konfirmasi password tidak cocok.';
    }
    return null;
  }

  /// Login dengan email dan password, simpan token secara aman, lalu arahkan ke Dashboard.
  Future<bool> login({
    required String email,
    required String password,
    bool? rememberMeOverride,
  }) async {
    if (isLoading.value) return false;
    isLoading.value = true;
    authErrorMessage.value = null;

    final shouldRemember = rememberMeOverride ?? rememberMe.value;

    try {
      final result = await _authService.login(
        email: email,
        password: password,
        rememberMe: shouldRemember,
      );

      if (result.success && result.session != null) {
        currentUser.value = result.user;
        hasStoredToken.value = true;
        if (shouldRemember) {
          rememberedEmail.value = email.trim();
        } else {
          rememberedEmail.value = '';
        }

        if (Get.isRegistered<SyncController>()) {
          await Get.find<SyncController>().initializeForAuthenticatedUser(
            triggerSync: true,
          );
        }
        if (Get.isRegistered<ItemController>()) {
          await Get.find<ItemController>().loadFromLocalOnly();
        }
        if (Get.isRegistered<StockTransactionController>()) {
          await Get.find<StockTransactionController>().loadFromLocalOnly();
        }

        _showMessage(
          title: 'Login Berhasil',
          message: 'Selamat datang kembali, $displayName.',
        );
        Get.offAllNamed(Routes.dashboard);
        return true;
      }

      final errorMsg =
          result.errorMessage ?? 'Sesi tidak ditemukan. Silakan coba lagi.';
      authErrorMessage.value = errorMsg;
      _showMessage(
        title: 'Login Gagal',
        message: errorMsg,
        isError: true,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Registrasi akun baru menggunakan nama, email, dan password.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (isLoading.value) return false;
    isLoading.value = true;
    authErrorMessage.value = null;

    try {
      final result = await _authService.register(
        name: name,
        email: email,
        password: password,
      );

      if (result.success && result.session != null) {
        currentUser.value = result.user;
        hasStoredToken.value = true;
        if (Get.isRegistered<SyncController>()) {
          await Get.find<SyncController>().initializeForAuthenticatedUser(
            triggerSync: true,
          );
        }
        _showMessage(
          title: 'Registrasi Berhasil',
          message: 'Akun berhasil dibuat. Selamat datang di InventoryPro!',
        );
        Get.offAllNamed(Routes.dashboard);
        return true;
      }

      if (result.success && result.requiresEmailConfirmation) {
        _showMessage(
          title: 'Registrasi Berhasil',
          message:
              'Akun berhasil dibuat. Silakan cek email Anda untuk verifikasi sebelum login.',
        );
        Get.offAllNamed(Routes.login);
        return true;
      }

      final errorMsg =
          result.errorMessage ??
          'Tidak dapat memproses pendaftaran. Silakan coba lagi.';
      authErrorMessage.value = errorMsg;
      _showMessage(
        title: 'Registrasi Gagal',
        message: errorMsg,
        isError: true,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// Logout dari session aktif, hapus token secure storage, bersihkan state,
  /// dan arahkan kembali ke halaman Login tanpa riwayat navigasi sebelumnya.
  Future<void> logout() async {
    if (isLoading.value) return;
    isLoading.value = true;
    try {
      await _authService.logout();
      currentUser.value = null;
      hasStoredToken.value = false;
      authErrorMessage.value = null;

      if (Get.isRegistered<ItemController>()) {
        Get.find<ItemController>().clearLocalState();
      }
      if (Get.isRegistered<NotificationController>()) {
        Get.find<NotificationController>().clearLocalState();
      }
      if (Get.isRegistered<StockTransactionController>()) {
        Get.find<StockTransactionController>().clearLocalState();
      }
      if (Get.isRegistered<SyncController>()) {
        Get.find<SyncController>().clearLocalState();
      }

      _showMessage(
        title: 'Logout Berhasil',
        message: 'Anda telah keluar dari akun.',
      );
      Get.offAllNamed(Routes.login);
    } catch (_) {
      _showMessage(
        title: 'Logout Gagal',
        message: 'Gagal keluar dari akun. Silakan coba lagi.',
        isError: true,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _showMessage({
    required String title,
    required String message,
    bool isError = false,
  }) {
    if (Get.testMode || Get.overlayContext == null) return;
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      backgroundColor: isError
          ? const Color(0xFF991B1B)
          : const Color(0xFF065F46),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
}
