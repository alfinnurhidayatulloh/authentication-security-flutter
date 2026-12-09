# PROGRESS NOTE — Checkpoint Pertemuan 11 — Authentication & Security

**Nama Milestone:** Checkpoint Pertemuan 11 — Authentication & Security  
**Aplikasi:** InventoryPro — Manajemen Stok Barang  
**Backend Autentikasi:** Supabase Auth (sudah tersedia pada proyek)  
**State Management & Navigasi:** GetX (`get`)  

---

## 1. Fitur yang Telah Dikerjakan

1. **Penyimpanan Token Terenkripsi (`SecureStorageService`)** dengan `flutter_secure_storage`.
2. **Layanan Autentikasi (`AuthService`)** yang menghubungkan Supabase Auth dengan `SecureStorageService`, dilengkapi timeout koneksi dan pemetaan error yang aman.
3. **Controller Autentikasi (`AuthController`)** dengan fungsi `login()`, `register()`, `logout()`, `getToken()`, `isLoggedIn()`, `clearToken()`, pencegahan double submit, state `Remember Me`, dan validasi input.
4. **Desain Ulang UI Autentikasi Dark Premium** pada `AuthShell`, `LoginPage`, dan `RegisterPage` (dominasi obsidian/charcoal, aksen electric blue & cyan, glassmorphism card, animasi transisi masuk, micro-interactions, dan banner pesan kesalahan).
5. **Proteksi Rute (`AuthMiddleware` & `GuestMiddleware`)** pada `AppPages` untuk melindungi halaman utama dan mencegah akses ulang ke halaman login saat sudah terautentikasi.
6. **Integrasi pada Halaman Utama (`DashboardPage`) & Profil (`ProfilePage`)** yang menampilkan identitas pengguna yang login serta tombol Logout dengan dialog konfirmasi, notifikasi berhasil, penghapusan token aman, dan pembersihan riwayat navigasi.

---

## 2. Penjelasan Implementasi Login dan Register

- **Login (`LoginPage` & `AuthController.login`):**
  - Memvalidasi format email dan panjang password minimal 6 karakter sebelum mengirim permintaan ke Supabase Auth melalui `AuthService.login()`.
  - Mendukung fitur show/hide password, checkbox **Remember Me** (hanya menyimpan preferensi dan email, **tidak pernah menyimpan password**), loading indicator, dan pencegahan double submit.
  - Saat login berhasil, `accessToken`, `refreshToken`, serta ringkasan non-sensitif pengguna (`userId`, `email`, `fullName`) disimpan ke `flutter_secure_storage`, lalu pengguna diarahkan ke `/dashboard` menggunakan `Get.offAllNamed(Routes.dashboard)`.
  - Saat login gagal (kredensial salah, email belum dikonfirmasi, atau timeout jaringan), pesan error ditampilkan melalui banner di dalam card form maupun snackbar tanpa menyebabkan crash.
- **Register (`RegisterPage` & `AuthController.register`):**
  - Memvalidasi nama lengkap (min. 2 karakter), format email, password (min. 6 karakter), dan kecocokan konfirmasi password.
  - Mengirim metadata `full_name` ke Supabase Auth `signUpWithEmail` dengan batas waktu (`requestTimeout = 15s`).
  - Jika sesi langsung aktif, token disimpan ke `flutter_secure_storage` dan diarahkan ke Dashboard; jika memerlukan verifikasi email, pengguna diberi notifikasi informatif dan diarahkan ke halaman Login.

---

## 3. Implementasi `flutter_secure_storage`

Diimplementasikan di [`lib/data/services/secure_storage_service.dart`](lib/data/services/secure_storage_service.dart) menggunakan package `flutter_secure_storage`:
- Menyimpan token autentikasi pada kunci `inventorypro_auth_access_token` dan `inventorypro_auth_refresh_token` menggunakan enkripsi platform (Android KeyStore / AES-GCM pada Android, Keychain pada iOS/macOS, Web Crypto pada Web).
- Tidak menggunakan `SharedPreferences` atau `GetStorage` untuk menyimpan token autentikasi maupun password.
- Menyediakan method `saveToken()`, `getToken()`, `clearToken()`, `hasToken()`, `saveSessionTokens()`, serta pengelolaan preferensi `Remember Me` tanpa menyimpan credential sensitif secara plaintext.

---

## 4. Implementasi Route Middleware

Diimplementasikan di [`lib/app/middlewares/auth_middleware.dart`](lib/app/middlewares/auth_middleware.dart) dan dipasang pada seluruh rute di [`lib/app/routes/app_pages.dart`](lib/app/routes/app_pages.dart):
- **`AuthMiddleware`:** Dipasang pada rute `/dashboard`, `/items`, `/items/form`, `/items/detail`, `/transactions`, `/transactions/history`, `/reports`, `/notifications`, dan `/profile`. Jika token pada `flutter_secure_storage` atau sesi aktif tidak ditemukan, pengguna otomatis diarahkan ke `/login`.
- **`GuestMiddleware`:** Dipasang pada `/login` dan `/register`. Jika pengguna sudah memiliki sesi dan token aktif, akses ke halaman login/register dialihkan ke `/dashboard`.
- **`verifyStartupSession()` di `main.dart`:** Memastikan halaman awal (`_initialRoute`) hanya membuka `/dashboard` apabila sesi Supabase dan token di `flutter_secure_storage` sama-sama valid.

---

## 5. Implementasi Logout

Diimplementasikan di `AuthController.logout()`, `AuthService.logout()`, dan `DashboardPage._confirmLogout()`:
1. Pengguna menekan tombol **Logout** pada AppBar `DashboardPage` (atau menu Logout di `ProfilePage`).
2. Aplikasi menampilkan dialog konfirmasi (`AlertDialog`) sebelum keluar.
3. Jika dikonfirmasi, `AuthService.logout()` memanggil `signOut()` pada Supabase Auth (dengan timeout) dan **selalu** menjalankan `SecureStorageService.clearToken()` untuk menghapus token dari `flutter_secure_storage`.
4. State memori seluruh controller (`AuthController`, `ItemController`, `NotificationController`, `StockTransactionController`, `SyncController`) dibersihkan.
5. Pengguna diarahkan ke `/login` menggunakan `Get.offAllNamed(Routes.login)` sehingga tombol **Back** tidak dapat kembali ke halaman utama, diikuti notifikasi **Logout Berhasil**.

---

## 6. Pembagian Pekerjaan Anggota Kelompok *(Dapat Diedit)*

| No | Nama Anggota & NIM | Peran / Tanggung Jawab | Status |
|---|---|---|---|
| 1 | `[Isi Nama Anggota 1 - NIM]` | Analisis & konfigurasi `SecureStorageService`, `AuthService`, keamanan token | `[Diisi Kelompok]` |
| 2 | `[Isi Nama Anggota 2 - NIM]` | Desain & implementasi UI Dark Premium `AuthShell`, `LoginPage`, `RegisterPage` | `[Diisi Kelompok]` |
| 3 | `[Isi Nama Anggota 3 - NIM]` | Integrasi `AuthController`, `AuthMiddleware`, `GuestMiddleware`, dan `DashboardPage` | `[Diisi Kelompok]` |
| 4 | `[Isi Nama Anggota 4 - NIM]` | Pengujian unit/widget test, dokumentasi `PROGRESS_NOTE.md`, dan verifikasi screenshot | `[Diisi Kelompok]` |

---

## 7. Kendala yang Ditemukan & Solusi yang Diterapkan

1. **Kendala:** Pada pengujian widget `LoginPage` berdimensi default (`800x600`), munculnya pesan validasi error mendorong link *"Daftar di sini"* sedikit melewati batas bawah viewport saat test mengetuk tombol tersebut.  
   **Solusi:** Menyesuaikan proporsi padding vertikal pada `AuthShell` dan `LoginPage` agar form lebih ringkas, serta memastikan scroll `ensureVisible` sebelum mengetuk link pada skenario viewport pendek.
2. **Kendala:** Pemanggilan `Get.reset()` setelah `Get.testMode = true` di test setup mereset `Get.testMode` kembali ke `false`, sehingga plugin platform channel `flutter_secure_storage` terpanggil saat unit test.  
   **Solusi:** Memastikan urutan `Get.reset(); Get.testMode = true;` serta memakai `FlutterSecureStorage.setMockInitialValues(...)` dalam pengujian unit/widget.
3. **Kendala:** Sinkronisasi antara sesi internal `supabase_flutter` dan token di `flutter_secure_storage` saat aplikasi dibuka ulang setelah logout atau migrasi.  
   **Solusi:** Menambahkan `AuthService.verifyStartupSession()` dan listener `authStateChanges` agar `flutter_secure_storage` selalu sinkron saat token diperbarui dan dibersihkan saat logout.

---

## 8. Status Pengujian Fitur

| Komponen / Skenario | Metode Pengujian | Status |
|---|---|---|
| `flutter pub get` | CLI Flutter (`3.47.7`) | **Lulus** |
| `flutter analyze` | Analisis statis seluruh kode Dart | **Lulus (0 issues)** |
| `SecureStorageService` (simpan, baca, hapus token, Remember Me tanpa simpan password) | Unit test (`test/auth_and_profile_test.dart`) | **Lulus** |
| `AuthService` & `AuthController` (login berhasil, login gagal, timeout, register, logout) | Unit test dengan mock backend (`test/auth_and_profile_test.dart`) | **Lulus** |
| `AuthMiddleware` & `GuestMiddleware` (proteksi rute & redirect) | Unit test (`test/auth_and_profile_test.dart`) | **Lulus** |
| UI Dark Premium `LoginPage` & `RegisterPage` (Remember Me, toggle password, banner error, validasi) | Widget test (`test/auth_and_profile_test.dart`, `test/widget_test.dart`) | **Lulus** |
| Fitur lama (Dashboard, Items, Kamera/Storage, Transaksi IN/OUT, Notifikasi, Laporan/PDF, SQLite Sync) | Unit & widget test (`29` test total) | **Lulus (29/29 passed)** |
| Pengujian manual langsung di perangkat Android / emulator dengan akun Supabase riil | Belum dijalankan pada environment ini (tidak ada Android SDK/emulator terhubung) | **Menunggu verifikasi manual & pengambilan 3 screenshot submission** |
