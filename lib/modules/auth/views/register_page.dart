import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../controllers/auth_controller.dart';
import '../widgets/auth_shell.dart';

/// Halaman Registrasi akun baru InventoryPro berkonsep Dark Premium.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  AuthController get _authController => Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _authController.clearError();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    FocusScope.of(context).unfocus();
    _authController.register(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      showBackButton: true,
      formTitle: 'Buat Akun InventoryPro',
      formSubtitle: 'Daftarkan akun untuk mulai mengelola inventaris Anda',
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
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              style: const TextStyle(color: InventoryAuthPalette.textPrimary),
              onChanged: (_) => _authController.clearError(),
              decoration: buildAuthInputDecoration(
                label: 'Nama Lengkap',
                hint: 'Masukkan nama Anda',
                prefixIcon: Icons.person_outline_rounded,
              ),
              validator: _authController.validateName,
            ),
            const SizedBox(height: 14),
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
            const SizedBox(height: 14),
            Obx(
              () => TextFormField(
                controller: _passwordController,
                obscureText: _authController.obscureRegisterPassword.value,
                textInputAction: TextInputAction.next,
                style: const TextStyle(color: InventoryAuthPalette.textPrimary),
                onChanged: (_) => _authController.clearError(),
                decoration: buildAuthInputDecoration(
                  label: 'Password',
                  hint: 'Minimal 6 karakter',
                  prefixIcon: Icons.lock_outline_rounded,
                  suffixIcon: IconButton(
                    tooltip: _authController.obscureRegisterPassword.value
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    onPressed: () {
                      _authController.obscureRegisterPassword.toggle();
                    },
                    icon: Icon(
                      _authController.obscureRegisterPassword.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: InventoryAuthPalette.textMuted,
                    ),
                  ),
                ),
                validator: _authController.validatePassword,
              ),
            ),
            const SizedBox(height: 14),
            Obx(
              () => TextFormField(
                controller: _confirmPasswordController,
                obscureText: _authController.obscureConfirmPassword.value,
                textInputAction: TextInputAction.done,
                style: const TextStyle(color: InventoryAuthPalette.textPrimary),
                onChanged: (_) => _authController.clearError(),
                onFieldSubmitted: (_) => _submit(),
                decoration: buildAuthInputDecoration(
                  label: 'Konfirmasi Password',
                  hint: 'Ulangi password Anda',
                  prefixIcon: Icons.lock_reset_outlined,
                  suffixIcon: IconButton(
                    tooltip: _authController.obscureConfirmPassword.value
                        ? 'Tampilkan password'
                        : 'Sembunyikan password',
                    onPressed: () {
                      _authController.obscureConfirmPassword.toggle();
                    },
                    icon: Icon(
                      _authController.obscureConfirmPassword.value
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: InventoryAuthPalette.textMuted,
                    ),
                  ),
                ),
                validator: (value) => _authController.validateConfirmPassword(
                  value,
                  _passwordController.text,
                ),
              ),
            ),
            const SizedBox(height: 22),
            Obx(
              () => AuthPrimaryButton(
                label: 'Daftar',
                isLoading: _authController.isLoading.value,
                onPressed: _submit,
                icon: Icons.person_add_alt_1_rounded,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Sudah punya akun?',
                  style: TextStyle(color: InventoryAuthPalette.textMuted),
                ),
                TextButton(
                  onPressed: () {
                    _authController.clearError();
                    Get.offNamed(Routes.login);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: InventoryAuthPalette.cyanGlow,
                  ),
                  child: const Text(
                    'Masuk di sini',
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
