import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_shell.dart';

/// Halaman Login InventoryPro berkonsep Dark Premium dengan dukungan
/// Remember Me, validasi ketat, pesan error informatif, dan Secure Storage.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  Worker? _rememberedEmailWorker;

  AuthController get _authController => Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _authController.clearError();
    if (_authController.rememberedEmail.value.isNotEmpty) {
      _emailController.text = _authController.rememberedEmail.value;
    }
    _rememberedEmailWorker = ever<String>(
      _authController.rememberedEmail,
      (email) {
        if (mounted &&
            email.isNotEmpty &&
            _emailController.text.trim().isEmpty) {
          _emailController.text = email;
        }
      },
    );
  }

  @override
  void dispose() {
    _rememberedEmailWorker?.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    _authController.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      formTitle: 'Selamat Datang',
      formSubtitle: 'Masuk untuk mengakses sistem manajemen stok InventoryPro',
      formChild: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(() {
              final err = _authController.authErrorMessage.value;
              if (err == null || err.isEmpty) {
                return const SizedBox.shrink();
              }
              return AuthErrorBanner(
                message: err,
                onDismiss: _authController.clearError,
              );
            }),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              style: const TextStyle(color: InventoryAuthPalette.textPrimary),
              onChanged: (_) => _authController.clearError(),
              decoration: buildAuthInputDecoration(
                label: 'Email',
                hint: 'nama@perusahaan.com',
                prefixIcon: Icons.email_outlined,
              ),
              validator: _authController.validateEmail,
            ),
            const SizedBox(height: 12),
            Obx(
              () => TextFormField(
                controller: _passwordController,
                obscureText: _authController.obscureLoginPassword.value,
                textInputAction: TextInputAction.done,
                style: const TextStyle(color: InventoryAuthPalette.textPrimary),
                onChanged: (_) => _authController.clearError(),
                onFieldSubmitted: (_) => _submit(),
                decoration: buildAuthInputDecoration(
                  label: 'Password',
                  hint: 'Masukkan password Anda',
                  prefixIcon: Icons.lock_outline_rounded,
                  suffixIcon: IconButton(
                    tooltip: _authController.obscureLoginPassword.value
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    onPressed: () {
                      _authController.obscureLoginPassword.toggle();
                    },
                    icon: Icon(
                      _authController.obscureLoginPassword.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: InventoryAuthPalette.textMuted,
                    ),
                  ),
                ),
                validator: _authController.validatePassword,
              ),
            ),
            const SizedBox(height: 6),
            Obx(
              () => InkWell(
                onTap: _authController.isLoading.value
                    ? null
                    : () => _authController.rememberMe.toggle(),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: Checkbox(
                          value: _authController.rememberMe.value,
                          onChanged: _authController.isLoading.value
                              ? null
                              : (val) => _authController.rememberMe.value =
                                    val ?? false,
                          activeColor: InventoryAuthPalette.neonCyan,
                          checkColor: InventoryAuthPalette.obsidian,
                          side: const BorderSide(
                            color: InventoryAuthPalette.textMuted,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Remember Me (Ingat email saya)',
                          style: TextStyle(
                            color: InventoryAuthPalette.textMuted,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Obx(
              () => AuthPrimaryButton(
                label: 'Masuk',
                isLoading: _authController.isLoading.value,
                onPressed: _submit,
                icon: Icons.login_rounded,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Belum punya akun?',
                  style: TextStyle(color: InventoryAuthPalette.textMuted),
                ),
                TextButton(
                  onPressed: () {
                    _authController.clearError();
                    Get.toNamed(Routes.register);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: InventoryAuthPalette.cyanGlow,
                  ),
                  child: const Text(
                    'Daftar di sini',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
