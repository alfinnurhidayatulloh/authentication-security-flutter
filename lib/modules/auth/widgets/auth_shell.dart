import 'dart:ui';

import 'package:flutter/material.dart';

/// Palet warna Dark Premium (Obsidian, Charcoal, Electric Blue & Cyan)
/// untuk modul autentikasi InventoryPro.
class InventoryAuthPalette {
  InventoryAuthPalette._();

  static const Color obsidian = Color(0xFF050811);
  static const Color charcoal = Color(0xFF0B1120);
  static const Color surfaceGlass = Color(0xCC0F172A);
  static const Color inputFill = Color(0xFF0B1325);
  static const Color inputBorder = Color(0xFF1E293B);
  static const Color electricBlue = Color(0xFF2563EB);
  static const Color neonCyan = Color(0xFF06B6D4);
  static const Color cyanGlow = Color(0xFF22D3EE);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color errorSurface = Color(0x26EF4444);
  static const Color errorBorder = Color(0x80F87171);
  static const Color errorText = Color(0xFFFCA5A5);

  // Alias kompatibilitas dengan referensi lama.
  static const Color slateDark = obsidian;
  static const Color slateMid = charcoal;
  static const Color pageBackground = obsidian;
  static const Color accentAmber = cyanGlow;
  static const Color accentIndigo = cyanGlow;
}

/// Membangun dekorasi input form autentikasi dark-mode yang elegan dan responsif.
InputDecoration buildAuthInputDecoration({
  required String label,
  String? hint,
  required IconData prefixIcon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: const TextStyle(
      color: InventoryAuthPalette.textMuted,
      fontSize: 13.5,
      fontWeight: FontWeight.w500,
    ),
    floatingLabelStyle: const TextStyle(
      color: InventoryAuthPalette.cyanGlow,
      fontWeight: FontWeight.w600,
    ),
    hintStyle: TextStyle(
      color: InventoryAuthPalette.textMuted.withValues(alpha: 0.55),
      fontSize: 13.5,
    ),
    prefixIcon: Icon(
      prefixIcon,
      color: InventoryAuthPalette.cyanGlow.withValues(alpha: 0.85),
      size: 20,
    ),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: InventoryAuthPalette.inputFill,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: InventoryAuthPalette.inputBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: InventoryAuthPalette.inputBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(
        color: InventoryAuthPalette.cyanGlow,
        width: 1.6,
      ),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFEF4444)),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Color(0xFFF87171), width: 1.6),
    ),
    errorStyle: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12),
  );
}

/// Banner pesan kesalahan autentikasi di dalam form card.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({
    super.key,
    required this.message,
    this.onDismiss,
  });

  final String message;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: InventoryAuthPalette.errorSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: InventoryAuthPalette.errorBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.gpp_bad_outlined,
            color: InventoryAuthPalette.errorText,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: InventoryAuthPalette.errorText,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
          if (onDismiss != null) ...[
            const SizedBox(width: 6),
            InkWell(
              onTap: onDismiss,
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: InventoryAuthPalette.errorText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Tombol aksi utama dengan gradient Electric Blue -> Cyan dan animasi micro-interaction.
class AuthPrimaryButton extends StatefulWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
    this.icon = Icons.arrow_forward_rounded,
  });

  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;
  final IconData icon;

  @override
  State<AuthPrimaryButton> createState() => _AuthPrimaryButtonState();
}

class _AuthPrimaryButtonState extends State<AuthPrimaryButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.isLoading && widget.onPressed != null;

    return AnimatedScale(
      scale: _isPressed && enabled ? 0.985 : 1.0,
      duration: const Duration(milliseconds: 110),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: enabled
                ? const [
                    InventoryAuthPalette.electricBlue,
                    InventoryAuthPalette.neonCyan,
                  ]
                : [
                    InventoryAuthPalette.electricBlue.withValues(alpha: 0.45),
                    InventoryAuthPalette.neonCyan.withValues(alpha: 0.45),
                  ],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: InventoryAuthPalette.neonCyan.withValues(alpha: 0.28),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: enabled ? widget.onPressed : null,
            onHighlightChanged: (pressed) {
              if (mounted) {
                setState(() => _isPressed = pressed);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              child: Center(
                child: widget.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            widget.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(widget.icon, size: 18, color: Colors.white),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kerangka layout autentikasi responsif bertema Dark Premium — Futuristic.
class AuthShell extends StatefulWidget {
  const AuthShell({
    super.key,
    required this.formTitle,
    required this.formSubtitle,
    required this.formChild,
    this.showBackButton = false,
  });

  final String formTitle;
  final String formSubtitle;
  final Widget formChild;
  final bool showBackButton;

  @override
  State<AuthShell> createState() => _AuthShellState();
}

class _AuthShellState extends State<AuthShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        brightness: Brightness.dark,
        textTheme: Theme.of(context).textTheme.apply(
          bodyColor: InventoryAuthPalette.textPrimary,
          displayColor: InventoryAuthPalette.textPrimary,
        ),
        inputDecorationTheme: const InputDecorationTheme(
          labelStyle: TextStyle(color: InventoryAuthPalette.textMuted),
        ),
      ),
      child: Scaffold(
        backgroundColor: InventoryAuthPalette.obsidian,
        body: Stack(
          children: [
            const _FuturisticDarkBackdrop(),
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 880;
                      if (isWide) {
                        return _buildWideLayout(context);
                      }
                      return _buildMobileLayout(context);
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWideLayout(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: InventoryAuthPalette.surfaceGlass,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: InventoryAuthPalette.electricBlue.withValues(
                        alpha: 0.18,
                      ),
                      blurRadius: 42,
                      offset: const Offset(0, 18),
                    ),
                  ],
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Expanded(flex: 5, child: _BrandShowcasePanel()),
                      Expanded(
                        flex: 6,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 40,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (widget.showBackButton) ...[
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    style: TextButton.styleFrom(
                                      foregroundColor:
                                          InventoryAuthPalette.cyanGlow,
                                    ),
                                    icon: const Icon(
                                      Icons.arrow_back_rounded,
                                      size: 18,
                                    ),
                                    label: const Text('Kembali'),
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                              Text(
                                widget.formTitle,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: InventoryAuthPalette.textPrimary,
                                      letterSpacing: -0.2,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.formSubtitle,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: InventoryAuthPalette.textMuted,
                                    ),
                              ),
                              const SizedBox(height: 28),
                              widget.formChild,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.showBackButton)
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    color: InventoryAuthPalette.textPrimary,
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Kembali',
                  ),
                ),
              _MobileBrandHeader(compact: widget.showBackButton),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: InventoryAuthPalette.surfaceGlass,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.11),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: InventoryAuthPalette.electricBlue.withValues(
                            alpha: 0.16,
                          ),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.formTitle,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: InventoryAuthPalette.textPrimary,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.formSubtitle,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: InventoryAuthPalette.textMuted),
                        ),
                        const SizedBox(height: 16),
                        widget.formChild,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FuturisticDarkBackdrop extends StatelessWidget {
  const _FuturisticDarkBackdrop();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            InventoryAuthPalette.obsidian,
            InventoryAuthPalette.charcoal,
            Color(0xFF070D1D),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -110,
            left: -80,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    InventoryAuthPalette.electricBlue.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            right: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    InventoryAuthPalette.neonCyan.withValues(alpha: 0.20),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileBrandHeader extends StatelessWidget {
  const _MobileBrandHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: compact ? 48 : 56,
          height: compact ? 48 : 56,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                InventoryAuthPalette.electricBlue,
                InventoryAuthPalette.neonCyan,
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: InventoryAuthPalette.neonCyan.withValues(alpha: 0.35),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            Icons.inventory_2_rounded,
            size: compact ? 26 : 30,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        if (!compact) ...[
          Text(
            'InventoryPro',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: InventoryAuthPalette.textPrimary,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Manajemen Stok & Keamanan Gudang Terpadu',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: InventoryAuthPalette.textMuted,
              fontSize: 13,
            ),
          ),
        ],
      ],
    );
  }
}

class _BrandShowcasePanel extends StatelessWidget {
  const _BrandShowcasePanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0A1226),
            Color(0xFF0E1A36),
            Color(0xFF082032),
          ],
        ),
        border: Border(
          right: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: InventoryAuthPalette.neonCyan.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -30,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: InventoryAuthPalette.electricBlue.withValues(
                  alpha: 0.14,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            InventoryAuthPalette.electricBlue,
                            InventoryAuthPalette.neonCyan,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: InventoryAuthPalette.neonCyan.withValues(
                              alpha: 0.30,
                            ),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.inventory_2_rounded,
                        size: 32,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'InventoryPro',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: InventoryAuthPalette.textPrimary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Kendalikan stok barang, pantau batas minimum, dan kelola rak gudang secara aman & terenkripsi dalam satu sistem.',
                      style: TextStyle(
                        color: InventoryAuthPalette.textMuted,
                        height: 1.55,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const Column(
                  children: [
                    _FeatureHighlight(
                      icon: Icons.qr_code_scanner_rounded,
                      title: 'Pelacakan SKU & Rak',
                      subtitle: 'Cari barang cepat berdasarkan nama atau SKU.',
                    ),
                    SizedBox(height: 14),
                    _FeatureHighlight(
                      icon: Icons.warning_amber_rounded,
                      title: 'Deteksi Stok Menipis',
                      subtitle: 'Peringatan otomatis saat stok mendekati batas.',
                    ),
                    SizedBox(height: 14),
                    _FeatureHighlight(
                      icon: Icons.verified_user_outlined,
                      title: 'Enkripsi & Proteksi Sesi',
                      subtitle:
                          'Token tersimpan aman di Secure Storage & Supabase RLS.',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureHighlight extends StatelessWidget {
  const _FeatureHighlight({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: InventoryAuthPalette.neonCyan.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: InventoryAuthPalette.cyanGlow.withValues(alpha: 0.25),
            ),
          ),
          child: Icon(icon, size: 18, color: InventoryAuthPalette.cyanGlow),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: InventoryAuthPalette.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  color: InventoryAuthPalette.textMuted,
                  fontSize: 12.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
