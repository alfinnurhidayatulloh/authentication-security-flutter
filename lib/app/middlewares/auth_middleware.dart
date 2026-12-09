import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../data/remote/supabase_service.dart';
import '../../modules/auth/controllers/auth_controller.dart';
import '../routes/app_routes.dart';

/// Middleware GetX untuk memproteksi halaman yang membutuhkan sesi login & token aman.
class AuthMiddleware extends GetMiddleware {
  AuthMiddleware({this.enforceInTestMode = false});

  final bool enforceInTestMode;

  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (!enforceInTestMode && (Get.testMode || !SupabaseService.isInitialized)) {
      return null;
    }

    if (!_isUserAuthenticated()) {
      return const RouteSettings(name: Routes.login);
    }
    return null;
  }

  bool _isUserAuthenticated() {
    final hasSupabaseSession =
        SupabaseService.isInitialized &&
        Get.isRegistered<SupabaseService>() &&
        SupabaseService.to.isAuthenticated;

    final hasAuthCtrl = Get.isRegistered<AuthController>();
    final authCtrl = hasAuthCtrl ? Get.find<AuthController>() : null;

    if (SupabaseService.isInitialized) {
      if (!hasSupabaseSession) return false;
      if (authCtrl != null) {
        return authCtrl.hasStoredToken.value || authCtrl.currentUser.value != null;
      }
      return true;
    }

    if (authCtrl != null) {
      return authCtrl.hasStoredToken.value || authCtrl.currentUser.value != null;
    }
    return false;
  }
}

/// Middleware GetX untuk mencegah pengguna yang sudah login membuka halaman Login/Register.
class GuestMiddleware extends GetMiddleware {
  GuestMiddleware({this.enforceInTestMode = false});

  final bool enforceInTestMode;

  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    if (!enforceInTestMode && (Get.testMode || !SupabaseService.isInitialized)) {
      return null;
    }

    final hasSupabaseSession =
        SupabaseService.isInitialized &&
        Get.isRegistered<SupabaseService>() &&
        SupabaseService.to.isAuthenticated;

    final authCtrl = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : null;

    final isAuth = SupabaseService.isInitialized
        ? (hasSupabaseSession &&
              (authCtrl == null ||
                  authCtrl.hasStoredToken.value ||
                  authCtrl.currentUser.value != null))
        : (authCtrl != null &&
              (authCtrl.hasStoredToken.value ||
                  authCtrl.currentUser.value != null));

    if (isAuth) {
      return const RouteSettings(name: Routes.dashboard);
    }
    return null;
  }
}
