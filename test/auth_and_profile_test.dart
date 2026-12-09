import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:inventory_pro/app/middlewares/auth_middleware.dart';
import 'package:inventory_pro/app/routes/app_pages.dart';
import 'package:inventory_pro/app/routes/app_routes.dart';
import 'package:inventory_pro/data/local/local_inventory_store.dart';
import 'package:inventory_pro/data/local/web_local_store.dart';
import 'package:inventory_pro/data/models/sync_models.dart';
import 'package:inventory_pro/data/remote/supabase_service.dart';
import 'package:inventory_pro/data/repositories/item_repository.dart';
import 'package:inventory_pro/data/repositories/stock_transaction_repository.dart';
import 'package:inventory_pro/data/repositories/sync_repository.dart';
import 'package:inventory_pro/data/services/auth_service.dart';
import 'package:inventory_pro/data/services/connectivity_service.dart';
import 'package:inventory_pro/data/services/image_picker_service.dart';
import 'package:inventory_pro/data/services/secure_storage_service.dart';
import 'package:inventory_pro/modules/auth/controllers/auth_controller.dart';
import 'package:inventory_pro/modules/auth/views/login_page.dart';
import 'package:inventory_pro/modules/auth/views/register_page.dart';
import 'package:inventory_pro/modules/items/controllers/item_controller.dart';
import 'package:inventory_pro/modules/profile/views/profile_page.dart';
import 'package:inventory_pro/modules/sync/controllers/sync_controller.dart';
import 'package:inventory_pro/modules/transactions/controllers/stock_transaction_controller.dart';

class _MockAuthSupabaseService extends SupabaseService {
  _MockAuthSupabaseService({this.user});

  User? user;
  Session? session;
  bool shouldTimeout = false;
  bool requireEmailConfirmOnSignUp = false;
  int signInCalls = 0;

  @override
  User? get currentUser => user;

  @override
  Session? get currentSession => session;

  @override
  bool get isAuthenticated => session != null || user != null;

  @override
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    if (shouldTimeout) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    if (email.trim() == 'tester@inventorypro.id' && password == 'secret123') {
      const u = User(
        id: 'user-auth-1',
        appMetadata: {},
        userMetadata: {'full_name': 'Admin Gudang'},
        aud: 'authenticated',
        email: 'tester@inventorypro.id',
        createdAt: '2026-01-01T00:00:00Z',
      );
      final s = Session(
        accessToken: 'jwt-access-token-xyz',
        tokenType: 'bearer',
        user: u,
        refreshToken: 'refresh-token-abc',
      );
      user = u;
      session = s;
      return AuthResponse(session: s, user: u);
    }
    throw const AuthException('Invalid login credentials');
  }

  @override
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    if (email.trim() == 'exists@inventorypro.id') {
      throw const AuthException('User already registered');
    }
    final u = User(
      id: 'user-reg-1',
      appMetadata: {},
      userMetadata: data ?? const {},
      aud: 'authenticated',
      email: email.trim(),
      createdAt: '2026-01-01T00:00:00Z',
    );
    if (requireEmailConfirmOnSignUp) {
      return AuthResponse(session: null, user: u);
    }
    final s = Session(
      accessToken: 'jwt-register-token-123',
      tokenType: 'bearer',
      user: u,
      refreshToken: 'refresh-reg-123',
    );
    user = u;
    session = s;
    return AuthResponse(session: s, user: u);
  }

  @override
  Future<void> signOut() async {
    user = null;
    session = null;
  }
}

class _AlwaysOnlineDriver implements ConnectivityDriver {
  @override
  Future<bool> checkIsOnline() async => true;

  @override
  Stream<bool> get onConnectivityChanged => const Stream<bool>.empty();
}

class _CountingSyncRepository extends SyncRepository {
  _CountingSyncRepository({
    required super.supabaseService,
    required super.localStore,
    required super.itemRepository,
    required super.transactionRepository,
  });

  int syncCalls = 0;

  @override
  Future<SyncRunResult> syncAll({bool joinIfRunning = false}) async {
    syncCalls++;
    return SyncRunResult(
      phase: SyncStatePhase.success,
      successCount: 2,
      failedCount: 0,
      pulledCount: 1,
      uploadedPhotosCount: 1,
      conflicts: const [],
      errors: const [],
      finishedAt: DateTime.now(),
    );
  }
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    Get.reset();
    Get.testMode = true;
  });

  tearDown(() {
    Get.reset();
  });

  test('SecureStorageService stores and clears tokens & Remember Me email without storing password', () async {
    final storageMap = <String, String>{};
    FlutterSecureStorage.setMockInitialValues(storageMap);

    final secureStorage = SecureStorageService();
    expect(await secureStorage.getToken(), isNull);
    expect(await secureStorage.hasToken(), isFalse);

    await secureStorage.saveSessionTokens(
      accessToken: 'token-abc-123',
      refreshToken: 'refresh-xyz',
      userId: 'u-1',
      email: 'admin@inventorypro.id',
      fullName: 'Admin',
    );

    expect(await secureStorage.getToken(), 'token-abc-123');
    expect(await secureStorage.hasToken(), isTrue);

    await secureStorage.saveRememberMe(
      enabled: true,
      email: 'admin@inventorypro.id',
    );
    expect(await secureStorage.isRememberMeEnabled(), isTrue);
    expect(await secureStorage.getRememberedEmail(), 'admin@inventorypro.id');

    // Tidak ada password yang disimpan di storage
    expect(storageMap.values.any((v) => v.contains('secret')), isFalse);

    await secureStorage.clearToken();
    expect(await secureStorage.getToken(), isNull);
    expect(await secureStorage.hasToken(), isFalse);
    // Email Remember Me tetap tersedia jika diaktifkan, sementara token terhapus
    expect(await secureStorage.getRememberedEmail(), 'admin@inventorypro.id');
  });

  test('AuthService & AuthController handle login success, invalid credentials, timeout, register, and logout', () async {
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    final supabase = _MockAuthSupabaseService();
    final secureStorage = SecureStorageService();
    final authService = AuthService(
      supabaseService: supabase,
      secureStorageService: secureStorage,
      requestTimeout: const Duration(milliseconds: 50),
    );

    Get.put<SupabaseService>(supabase, permanent: true);
    Get.put<SecureStorageService>(secureStorage, permanent: true);
    Get.put<AuthService>(authService, permanent: true);
    final authController = Get.put<AuthController>(
      AuthController(
        supabaseService: supabase,
        secureStorageService: secureStorage,
        authService: authService,
      ),
      permanent: true,
    );

    // 1. Login gagal dengan kredensial salah -> error message informatif, token tetap null
    final failOk = await authController.login(
      email: 'tester@inventorypro.id',
      password: 'wrong-password',
    );
    expect(failOk, isFalse);
    expect(authController.authErrorMessage.value, 'Email atau password salah.');
    expect(await authController.getToken(), isNull);
    expect(await authController.isLoggedIn(), isFalse);

    // 2. Timeout -> pesan timeout informatif tanpa crash
    supabase.shouldTimeout = true;
    final timeoutOk = await authController.login(
      email: 'tester@inventorypro.id',
      password: 'secret123',
    );
    expect(timeoutOk, isFalse);
    expect(
      authController.authErrorMessage.value,
      contains('Waktu koneksi habis'),
    );
    supabase.shouldTimeout = false;

    // 3. Login berhasil -> token tersimpan di flutter_secure_storage & Remember Me aktif
    final loginOk = await authController.login(
      email: 'tester@inventorypro.id',
      password: 'secret123',
      rememberMeOverride: true,
    );
    expect(loginOk, isTrue);
    expect(authController.authErrorMessage.value, isNull);
    expect(await authController.getToken(), 'jwt-access-token-xyz');
    expect(await authController.isLoggedIn(), isTrue);
    expect(await secureStorage.getRememberedEmail(), 'tester@inventorypro.id');

    // 4. Logout -> token dihapus dari secure storage & state dibersihkan
    await authController.logout();
    expect(await authController.getToken(), isNull);
    expect(await authController.isLoggedIn(), isFalse);
    expect(authController.currentUser.value, isNull);
    expect(authController.hasStoredToken.value, isFalse);

    // 5. Register berhasil (dengan session langsung)
    final regOk = await authController.register(
      name: 'Budi Santoso',
      email: 'budi@inventorypro.id',
      password: 'password123',
    );
    expect(regOk, isTrue);
    expect(await authController.getToken(), 'jwt-register-token-123');
    expect(authController.displayName, 'Budi Santoso');

    // 6. Register email sudah terdaftar -> gagal dengan pesan jelas
    final regDup = await authController.register(
      name: 'Budi',
      email: 'exists@inventorypro.id',
      password: 'password123',
    );
    expect(regDup, isFalse);
    expect(
      authController.authErrorMessage.value,
      contains('Email sudah terdaftar'),
    );
  });

  test('AuthMiddleware protects routes when unauthenticated and GuestMiddleware redirects logged-in users', () {
    final supabase = _MockAuthSupabaseService(user: null);
    Get.put<SupabaseService>(supabase, permanent: true);
    final authController = Get.put<AuthController>(
      AuthController(),
      permanent: true,
    );

    final authMiddleware = AuthMiddleware(enforceInTestMode: true);
    final guestMiddleware = GuestMiddleware(enforceInTestMode: true);

    // Belum login -> akses /dashboard diarahkan ke /login
    expect(authMiddleware.redirect(Routes.dashboard)?.name, Routes.login);
    expect(guestMiddleware.redirect(Routes.login), isNull);

    // Sudah login -> /dashboard diizinkan, /login diarahkan ke /dashboard
    const mockUser = User(
      id: 'user-auth-1',
      appMetadata: {},
      userMetadata: {'full_name': 'Admin Gudang'},
      aud: 'authenticated',
      email: 'admin@inventorypro.id',
      createdAt: '2026-01-01T00:00:00Z',
    );
    authController.currentUser.value = mockUser;
    authController.hasStoredToken.value = true;
    supabase.user = mockUser;

    expect(authMiddleware.redirect(Routes.dashboard), isNull);
    expect(guestMiddleware.redirect(Routes.login)?.name, Routes.dashboard);
  });

  testWidgets('Dark Premium LoginPage shows Remember Me, password toggle, and error banner on failed login', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final supabase = _MockAuthSupabaseService();
    final secureStorage = SecureStorageService();
    final authService = AuthService(
      supabaseService: supabase,
      secureStorageService: secureStorage,
    );
    Get.put<SupabaseService>(supabase, permanent: true);
    Get.put<SecureStorageService>(secureStorage, permanent: true);
    Get.put<AuthService>(authService, permanent: true);
    Get.put<AuthController>(
      AuthController(
        supabaseService: supabase,
        secureStorageService: secureStorage,
        authService: authService,
      ),
      permanent: true,
    );

    await tester.pumpWidget(
      GetMaterialApp(initialRoute: Routes.login, getPages: AppPages.pages),
    );
    await tester.pumpAndSettle();

    expect(find.text('InventoryPro'), findsOneWidget);
    expect(find.text('Selamat Datang'), findsOneWidget);
    expect(find.text('Remember Me (Ingat email saya)'), findsOneWidget);

    // Toggle Remember Me
    await tester.tap(find.text('Remember Me (Ingat email saya)'));
    await tester.pump();
    expect(Get.find<AuthController>().rememberMe.value, isTrue);

    // Toggle visibility password
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(Get.find<AuthController>().obscureLoginPassword.value, isFalse);

    // Masukkan kredensial salah -> banner error muncul tanpa crash
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'tester@inventorypro.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'wrong123',
    );
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah.'), findsOneWidget);

    // Navigasi ke RegisterPage
    await tester.tap(find.text('Daftar di sini'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterPage), findsOneWidget);
    expect(find.text('Buat Akun InventoryPro'), findsOneWidget);

    // Kembali ke LoginPage
    await tester.tap(find.text('Masuk di sini'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('ProfilePage displays sync status, pending counts, conflicts, and triggers manual sync', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    const mockUser = User(
      id: 'user-profile-1',
      appMetadata: {},
      userMetadata: {'full_name': 'Alfin Nur'},
      aud: 'authenticated',
      email: 'alfin@inventorypro.id',
      createdAt: '2026-01-01T00:00:00Z',
    );

    final supabase = _MockAuthSupabaseService(user: mockUser);
    final localStore = WebLocalInventoryStore();
    await localStore.initialize();

    await localStore.addConflict(
      SyncConflictModel(
        id: 'conf-1',
        userId: mockUser.id,
        entityType: 'item',
        entityId: 'item-99',
        entityLabel: 'Kabel LAN (AKS-01)',
        conflictType: 'newer_remote_item',
        resolution: 'remote_wins',
        message: 'Data server lebih baru dipertahankan.',
        resolved: false,
        createdAt: DateTime.now().toUtc(),
      ),
    );

    Get.put<SupabaseService>(supabase, permanent: true);
    Get.put<LocalInventoryStore>(localStore, permanent: true);
    Get.put<ImagePickerService>(ImagePickerService(), permanent: true);
    final authCtrl = Get.put<AuthController>(AuthController(), permanent: true);
    authCtrl.currentUser.value = mockUser;
    authCtrl.hasStoredToken.value = true;

    final itemRepo = Get.put<ItemRepository>(
      ItemRepository(supabaseService: supabase, localStore: localStore),
      permanent: true,
    );
    await itemRepo.createCategory(name: 'Aksesoris', userId: mockUser.id);

    Get.put<ItemController>(
      ItemController(repository: itemRepo),
      permanent: true,
    );
    final txRepo = Get.put<StockTransactionRepository>(
      StockTransactionRepository(
        supabaseService: supabase,
        localStore: localStore,
      ),
      permanent: true,
    );
    Get.put<StockTransactionController>(
      StockTransactionController(repository: txRepo),
      permanent: true,
    );

    final connService = Get.put<ConnectivityService>(
      ConnectivityService(driver: _AlwaysOnlineDriver()),
      permanent: true,
    );
    await connService.initialize();

    final countingSyncRepo = _CountingSyncRepository(
      supabaseService: supabase,
      localStore: localStore,
      itemRepository: itemRepo,
      transactionRepository: txRepo,
    );
    Get.put<SyncRepository>(countingSyncRepo, permanent: true);

    final syncCtrl = Get.put<SyncController>(
      SyncController(
        syncRepository: countingSyncRepo,
        connectivityService: connService,
        supabaseService: supabase,
      ),
      permanent: true,
    );
    await syncCtrl.refreshPendingStatus(userId: mockUser.id);

    await tester.pumpWidget(const GetMaterialApp(home: ProfilePage()));
    await tester.pumpAndSettle();

    expect(find.text('Profil & Pengaturan'), findsOneWidget);
    expect(find.text('Alfin Nur'), findsOneWidget);
    expect(find.text('alfin@inventorypro.id'), findsOneWidget);
    expect(find.text('1 data'), findsOneWidget);
    expect(find.text('Kabel LAN (AKS-01)'), findsOneWidget);
    expect(find.text('Sinkronisasi Sekarang'), findsOneWidget);

    final initialCalls = countingSyncRepo.syncCalls;
    await tester.tap(find.text('Sinkronisasi Sekarang'));
    await tester.pumpAndSettle();

    expect(countingSyncRepo.syncCalls, initialCalls + 1);
    expect(find.text('Tersinkron'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
  });
}
