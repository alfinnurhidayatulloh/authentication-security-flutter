import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/inventory_palette.dart';
import '../../../data/models/item_model.dart';
import '../../../data/models/stock_transaction_model.dart';
import '../../../widgets/item_image_box.dart';
import '../../transactions/controllers/stock_transaction_controller.dart';
import '../controllers/item_controller.dart';

/// Halaman Detail Barang dengan tampilan modern InventoryPro, ringkasan stok
/// menonjol, informasi terkelompok, aksi Edit/Hapus/Transaksi, dan riwayat mutasi.
class ItemDetailPage extends StatelessWidget {
  const ItemDetailPage({super.key});

  ItemController get _controller => Get.find<ItemController>();

  Future<void> _confirmDelete(BuildContext context, ItemModel item) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: InventoryPalette.accentRose,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Konfirmasi Hapus Barang',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
            ),
          ],
        ),
        content: Text(
          item.hasTransactions
              ? 'Barang "${item.name}" memiliki riwayat transaksi sehingga akan dinonaktifkan (soft delete). Lanjutkan?'
              : 'Apakah Anda yakin ingin menghapus "${item.name}"? Jika barang memiliki riwayat transaksi, barang akan dinonaktifkan otomatis.',
          style: const TextStyle(height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: InventoryPalette.accentRose,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Get.back(result: true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _controller.deleteItem(item);
      if (success) {
        Get.back();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final arg = Get.arguments;
    if (arg is! ItemModel) {
      return Scaffold(
        backgroundColor: InventoryPalette.pageBackground,
        appBar: AppBar(
          backgroundColor: InventoryPalette.slateDark,
          foregroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Detail Barang',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        body: Center(
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: InventoryPalette.cardBorder),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 48,
                  color: InventoryPalette.textMuted,
                ),
                SizedBox(height: 12),
                Text(
                  'Data barang tidak ditemukan.',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: InventoryPalette.slateDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Obx(() {
      final item = _controller.findById(arg.id) ?? arg;
      final isBusy = _controller.isSubmitting.value;

      return Scaffold(
        backgroundColor: InventoryPalette.pageBackground,
        appBar: AppBar(
          backgroundColor: InventoryPalette.slateDark,
          foregroundColor: Colors.white,
          elevation: 0,
          titleSpacing: 16,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: InventoryPalette.accentAmber,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.inventory_2_rounded,
                  size: 18,
                  color: InventoryPalette.slateDark,
                ),
              ),
              const SizedBox(width: 10),
              const Flexible(
                child: Text(
                  'Detail Barang',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'Edit Barang',
              onPressed: () => Get.toNamed(Routes.itemForm, arguments: item),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Hapus Barang',
              onPressed: isBusy ? null : () => _confirmDelete(context, item),
              icon: isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.delete_outline),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;
            final horizontalPadding = isWide ? 28.0 : 16.0;

            return ListView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 20,
              ),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _PhotoShowcaseCard(
                                      item: item,
                                      height: 270,
                                    ),
                                    const SizedBox(height: 16),
                                    _ActionPanelCard(
                                      item: item,
                                      isBusy: isBusy,
                                      onEdit: () => Get.toNamed(
                                        Routes.itemForm,
                                        arguments: item,
                                      ),
                                      onDelete: () =>
                                          _confirmDelete(context, item),
                                      onStockIn: () => Get.toNamed(
                                        Routes.stockTransaction,
                                        arguments: {
                                          'initialType':
                                              StockTransactionType.inType,
                                          'item': item,
                                        },
                                      ),
                                      onStockOut: () => Get.toNamed(
                                        Routes.stockTransaction,
                                        arguments: {
                                          'initialType':
                                              StockTransactionType.outType,
                                          'item': item,
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                flex: 7,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _IdentityHeaderCard(item: item),
                                    const SizedBox(height: 16),
                                    _StockHighlightCard(item: item),
                                    const SizedBox(height: 16),
                                    _GroupedDetailsCard(item: item),
                                    if (Get.isRegistered<
                                        StockTransactionController>()) ...[
                                      const SizedBox(height: 16),
                                      _ItemMutationHistoryCard(
                                        itemId: item.id,
                                        unit: item.unit,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _PhotoShowcaseCard(item: item, height: 220),
                              const SizedBox(height: 16),
                              _IdentityHeaderCard(item: item),
                              const SizedBox(height: 16),
                              _StockHighlightCard(item: item),
                              const SizedBox(height: 16),
                              _ActionPanelCard(
                                item: item,
                                isBusy: isBusy,
                                onEdit: () => Get.toNamed(
                                  Routes.itemForm,
                                  arguments: item,
                                ),
                                onDelete: () => _confirmDelete(context, item),
                                onStockIn: () => Get.toNamed(
                                  Routes.stockTransaction,
                                  arguments: {
                                    'initialType': StockTransactionType.inType,
                                    'item': item,
                                  },
                                ),
                                onStockOut: () => Get.toNamed(
                                  Routes.stockTransaction,
                                  arguments: {
                                    'initialType': StockTransactionType.outType,
                                    'item': item,
                                  },
                                ),
                              ),
                              const SizedBox(height: 16),
                              _GroupedDetailsCard(item: item),
                              if (Get.isRegistered<
                                  StockTransactionController>()) ...[
                                const SizedBox(height: 16),
                                _ItemMutationHistoryCard(
                                  itemId: item.id,
                                  unit: item.unit,
                                ),
                              ],
                            ],
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    });
  }
}

class _PhotoShowcaseCard extends StatelessWidget {
  const _PhotoShowcaseCard({required this.item, required this.height});

  final ItemModel item;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hasAnyPhoto =
        (item.imageUrl != null && item.imageUrl!.trim().isNotEmpty) ||
        item.hasPendingPhotoUpload;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: InventoryPalette.cardBorder),
        boxShadow: [
          BoxShadow(
            color: InventoryPalette.slateDark.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Stack(
        children: [
          ItemImageBox(
            imageUrl: item.imageUrl,
            localImagePath: item.localImagePath,
            height: height,
            width: double.infinity,
            borderRadius: 14,
            placeholderIconSize: 56,
            emptyLabel: 'Belum ada foto barang',
          ),
          if (hasAnyPhoto)
            Positioned(
              left: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: InventoryPalette.slateDark.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.hasPendingPhotoUpload
                          ? Icons.cloud_upload_outlined
                          : Icons.photo_camera_back_outlined,
                      size: 13.5,
                      color: item.hasPendingPhotoUpload
                          ? InventoryPalette.accentAmber
                          : Colors.white,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      item.hasPendingPhotoUpload
                          ? 'Foto Lokal (Menunggu Sync)'
                          : 'Foto Produk',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _IdentityHeaderCard extends StatelessWidget {
  const _IdentityHeaderCard({required this.item});

  final ItemModel item;

  @override
  Widget build(BuildContext context) {
    final isLow = item.isLowStock;
    final isOutOfStock = item.stock <= 0;
    final hasRack =
        item.rackLocation != null && item.rackLocation!.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            InventoryPalette.slateDark,
            InventoryPalette.slateMid,
            Color(0xFF1E1B4B),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: InventoryPalette.slateDark.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _StockStatusBadge(
                isLowStock: isLow,
                isOutOfStock: isOutOfStock,
                onDarkSurface: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HeaderPill(
                icon: Icons.qr_code_2_rounded,
                label: 'SKU: ${item.sku}',
                iconColor: InventoryPalette.accentAmber,
              ),
              _HeaderPill(
                icon: Icons.category_outlined,
                label: item.categoryName ?? 'Tanpa Kategori',
                iconColor: InventoryPalette.accentIndigo,
              ),
              if (hasRack)
                _HeaderPill(
                  icon: Icons.shelves,
                  label: item.rackLocation!.trim(),
                  iconColor: InventoryPalette.accentEmerald,
                ),
              if (!item.synced)
                const _HeaderPill(
                  icon: Icons.sync_problem_rounded,
                  label: 'Belum Sync',
                  iconColor: InventoryPalette.accentAmber,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({
    required this.icon,
    required this.label,
    required this.iconColor,
  });

  final IconData icon;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StockHighlightCard extends StatelessWidget {
  const _StockHighlightCard({required this.item});

  final ItemModel item;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern();
    final isLow = item.isLowStock;
    final isOutOfStock = item.stock <= 0;
    final stockAccent = isOutOfStock
        ? InventoryPalette.accentRose
        : (isLow ? InventoryPalette.accentAmber : InventoryPalette.accentEmerald);

    final shortage = item.minStock - item.stock;
    final targetScale = item.minStock > 0
        ? item.minStock * 2
        : (item.stock > 0 ? item.stock : 1);
    final progress = (item.stock / targetScale).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isOutOfStock
              ? InventoryPalette.accentRose.withValues(alpha: 0.35)
              : (isLow
                    ? InventoryPalette.accentAmber.withValues(alpha: 0.45)
                    : InventoryPalette.cardBorder),
        ),
        boxShadow: [
          BoxShadow(
            color: InventoryPalette.slateDark.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ringkasan Ketersediaan Stok',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: InventoryPalette.slateDark,
                ),
              ),
              _StockStatusBadge(
                isLowStock: isLow,
                isOutOfStock: isOutOfStock,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: stockAccent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: stockAccent.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stok Saat Ini',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: stockAccent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              fmt.format(item.stock),
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: isOutOfStock
                                    ? const Color(0xFF9F1239)
                                    : (isLow
                                          ? const Color(0xFF92400E)
                                          : const Color(0xFF065F46)),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item.unit,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: InventoryPalette.slateMid,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: InventoryPalette.inputFill,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: InventoryPalette.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Stok Minimum',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: InventoryPalette.textMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              fmt.format(item.minStock),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: InventoryPalette.slateDark,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              item.unit,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: InventoryPalette.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              color: stockAccent,
              backgroundColor: InventoryPalette.inputFill,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isOutOfStock
                ? 'Stok barang habis. Segera lakukan transaksi stok masuk (restock).'
                : (isLow
                      ? (shortage > 0
                            ? 'Perlu restock minimal ${fmt.format(shortage)} ${item.unit} agar kembali di atas batas minimum.'
                            : 'Stok berada tepat di batas minimum. Disarankan segera restock.')
                      : 'Ketersediaan stok berada di atas batas minimum.'),
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isOutOfStock
                  ? const Color(0xFF9F1239)
                  : (isLow
                        ? const Color(0xFF92400E)
                        : InventoryPalette.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupedDetailsCard extends StatelessWidget {
  const _GroupedDetailsCard({required this.item});

  final ItemModel item;

  @override
  Widget build(BuildContext context) {
    final hasRack =
        item.rackLocation != null && item.rackLocation!.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: InventoryPalette.cardBorder),
        boxShadow: [
          BoxShadow(
            color: InventoryPalette.slateDark.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Informasi Detail Barang',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: InventoryPalette.slateDark,
            ),
          ),
          const SizedBox(height: 14),
          const _DetailGroupLabel(
            icon: Icons.badge_outlined,
            title: 'Identitas Produk',
          ),
          const SizedBox(height: 8),
          _DetailGroupBox(
            children: [
              _DetailRow(label: 'SKU / Kode', value: item.sku),
              const Divider(height: 16, color: InventoryPalette.cardBorder),
              _DetailRow(
                label: 'Kategori',
                value: item.categoryName ?? 'Tanpa Kategori',
              ),
              const Divider(height: 16, color: InventoryPalette.cardBorder),
              _DetailRow(label: 'Satuan', value: item.unit),
            ],
          ),
          const SizedBox(height: 14),
          const _DetailGroupLabel(
            icon: Icons.warehouse_outlined,
            title: 'Penyimpanan & Status Data',
          ),
          const SizedBox(height: 8),
          _DetailGroupBox(
            children: [
              _DetailRow(
                label: 'Lokasi Rak',
                value: hasRack ? item.rackLocation!.trim() : '-',
              ),
              const Divider(height: 16, color: InventoryPalette.cardBorder),
              _DetailRow(
                label: 'Status Sinkronisasi',
                value: item.synced ? 'Tersinkron ke Cloud' : 'Menunggu Sync',
                valueColor: item.synced
                    ? const Color(0xFF065F46)
                    : const Color(0xFF92400E),
              ),
              if (item.updatedAt != null) ...[
                const Divider(height: 16, color: InventoryPalette.cardBorder),
                _DetailRow(
                  label: 'Terakhir Diperbarui',
                  value: DateFormat(
                    'dd MMM yyyy, HH:mm',
                  ).format(item.updatedAt!.toLocal()),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailGroupLabel extends StatelessWidget {
  const _DetailGroupLabel({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: InventoryPalette.accentIndigo),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: InventoryPalette.slateMid,
          ),
        ),
      ],
    );
  }
}

class _DetailGroupBox extends StatelessWidget {
  const _DetailGroupBox({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: InventoryPalette.inputFill,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: InventoryPalette.cardBorder),
      ),
      child: Column(children: children),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: InventoryPalette.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
              color: valueColor ?? InventoryPalette.slateDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionPanelCard extends StatelessWidget {
  const _ActionPanelCard({
    required this.item,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
    required this.onStockIn,
    required this.onStockOut,
  });

  final ItemModel item;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onStockIn;
  final VoidCallback onStockOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: InventoryPalette.cardBorder),
        boxShadow: [
          BoxShadow(
            color: InventoryPalette.slateDark.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Aksi Pengelolaan & Transaksi',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: InventoryPalette.slateDark,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: FilledButton.icon(
                  onPressed: onEdit,
                  style: FilledButton.styleFrom(
                    backgroundColor: InventoryPalette.slateDark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text(
                    'Edit Barang',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: isBusy ? null : onDelete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: InventoryPalette.accentRose,
                    backgroundColor: InventoryPalette.accentRose.withValues(
                      alpha: 0.06,
                    ),
                    side: BorderSide(
                      color: InventoryPalette.accentRose.withValues(
                        alpha: 0.35,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text(
                    'Hapus',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onStockIn,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF065F46),
                    backgroundColor: InventoryPalette.accentEmerald.withValues(
                      alpha: 0.08,
                    ),
                    side: BorderSide(
                      color: InventoryPalette.accentEmerald.withValues(
                        alpha: 0.35,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(
                    Icons.arrow_downward_rounded,
                    size: 18,
                    color: InventoryPalette.accentEmerald,
                  ),
                  label: const Text(
                    'Stok Masuk',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onStockOut,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF9F1239),
                    backgroundColor: InventoryPalette.accentRose.withValues(
                      alpha: 0.06,
                    ),
                    side: BorderSide(
                      color: InventoryPalette.accentRose.withValues(
                        alpha: 0.30,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(
                    Icons.arrow_upward_rounded,
                    size: 18,
                    color: InventoryPalette.accentRose,
                  ),
                  label: const Text(
                    'Stok Keluar',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StockStatusBadge extends StatelessWidget {
  const _StockStatusBadge({
    required this.isLowStock,
    required this.isOutOfStock,
    this.onDarkSurface = false,
  });

  final bool isLowStock;
  final bool isOutOfStock;
  final bool onDarkSurface;

  @override
  Widget build(BuildContext context) {
    final (bgColor, borderColor, textColor, label) = isOutOfStock
        ? (
            onDarkSurface
                ? InventoryPalette.accentRose.withValues(alpha: 0.24)
                : InventoryPalette.accentRose.withValues(alpha: 0.12),
            InventoryPalette.accentRose.withValues(alpha: 0.45),
            onDarkSurface ? const Color(0xFFFECDD3) : const Color(0xFF9F1239),
            'Stok Habis',
          )
        : isLowStock
        ? (
            onDarkSurface
                ? InventoryPalette.accentAmber.withValues(alpha: 0.24)
                : InventoryPalette.accentAmber.withValues(alpha: 0.14),
            InventoryPalette.accentAmber.withValues(alpha: 0.45),
            onDarkSurface ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
            'Stok Menipis',
          )
        : (
            onDarkSurface
                ? InventoryPalette.accentEmerald.withValues(alpha: 0.22)
                : InventoryPalette.accentEmerald.withValues(alpha: 0.12),
            InventoryPalette.accentEmerald.withValues(alpha: 0.40),
            onDarkSurface ? const Color(0xFFA7F3D0) : const Color(0xFF065F46),
            'Stok Aman',
          );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _ItemMutationHistoryCard extends StatelessWidget {
  const _ItemMutationHistoryCard({required this.itemId, required this.unit});

  final String itemId;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final txController = Get.find<StockTransactionController>();

    return Obx(() {
      final list = txController.transactionsForItem(itemId).take(10).toList();
      return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: InventoryPalette.cardBorder),
          boxShadow: [
            BoxShadow(
              color: InventoryPalette.slateDark.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: InventoryPalette.accentIndigo.withValues(
                      alpha: 0.10,
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.history_rounded,
                    size: 18,
                    color: InventoryPalette.accentIndigo,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Riwayat Mutasi Barang',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: InventoryPalette.slateDark,
                        ),
                      ),
                      Text(
                        list.isEmpty
                            ? 'Belum ada aktivitas mutasi'
                            : '${list.length} mutasi terbaru',
                        style: const TextStyle(
                          fontSize: 12,
                          color: InventoryPalette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => Get.toNamed(Routes.transactionHistory),
                  style: TextButton.styleFrom(
                    foregroundColor: InventoryPalette.accentIndigo,
                  ),
                  child: const Text(
                    'Lihat Semua',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (list.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 22,
                ),
                decoration: BoxDecoration(
                  color: InventoryPalette.inputFill,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: InventoryPalette.cardBorder),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.swap_vert_rounded,
                      size: 32,
                      color: InventoryPalette.textMuted,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Belum ada riwayat mutasi stok untuk barang ini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: InventoryPalette.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final tx = list[index];
                  final isIn = tx.isStockIn;
                  final accent = isIn
                      ? InventoryPalette.accentEmerald
                      : InventoryPalette.accentRose;
                  final qtyText = NumberFormat.decimalPattern().format(
                    tx.jumlah,
                  );

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: InventoryPalette.inputFill,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: InventoryPalette.cardBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isIn
                                ? Icons.arrow_downward_rounded
                                : Icons.arrow_upward_rounded,
                            size: 18,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      isIn ? 'Stok Masuk' : 'Stok Keluar',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: InventoryPalette.slateDark,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${isIn ? '+' : '-'}$qtyText $unit (${tx.tipe.code})',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: isIn
                                            ? const Color(0xFF065F46)
                                            : const Color(0xFF9F1239),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat(
                                  'dd MMM yyyy, HH:mm',
                                ).format(tx.tanggal.toLocal()),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: InventoryPalette.textMuted,
                                ),
                              ),
                              if (tx.catatan != null &&
                                  tx.catatan!.trim().isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  tx.catatan!,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: InventoryPalette.slateMid,
                                  ),
                                ),
                              ],
                              if (!tx.synced) ...[
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: InventoryPalette.accentAmber
                                        .withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: InventoryPalette.accentAmber
                                          .withValues(alpha: 0.45),
                                    ),
                                  ),
                                  child: const Text(
                                    'Belum Sync',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF92400E),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      );
    });
  }
}
