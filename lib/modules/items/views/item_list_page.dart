import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/inventory_palette.dart';
import '../../../data/models/category_model.dart';
import '../../../data/models/item_model.dart';
import '../../../widgets/item_image_box.dart';
import '../controllers/item_controller.dart';

/// Halaman Daftar Barang dengan desain modern InventoryPro, pencarian,
/// filter kategori, filter status stok, dan kartu barang informatif.
class ItemListPage extends StatefulWidget {
  const ItemListPage({super.key});

  @override
  State<ItemListPage> createState() => _ItemListPageState();
}

class _ItemListPageState extends State<ItemListPage> {
  final TextEditingController _searchController = TextEditingController();

  ItemController get _controller => Get.find<ItemController>();

  @override
  void initState() {
    super.initState();
    _searchController.text = _controller.searchQuery.value;
    if (_controller.items.isEmpty && !_controller.isLoading.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _controller.loadInitialData();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetAllFilters() {
    _searchController.clear();
    _controller.searchQuery.value = '';
    _controller.selectedCategoryId.value = null;
    _controller.stockStatusFilter.value = ItemStockStatusFilter.all;
  }

  void _openAddItem() {
    Get.toNamed(Routes.itemForm);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final isDesktop = constraints.maxWidth >= 1080;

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
                    'Daftar Barang',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                ),
              ],
            ),
            actions: [
              Obx(() {
                final busy = _controller.isLoading.value;
                return IconButton(
                  tooltip: 'Muat Ulang',
                  onPressed: busy ? null : _controller.loadInitialData,
                  icon: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.refresh_rounded),
                );
              }),
              const SizedBox(width: 4),
            ],
          ),
          floatingActionButton: isWide
              ? null
              : FloatingActionButton.extended(
                  onPressed: _openAddItem,
                  backgroundColor: InventoryPalette.accentAmber,
                  foregroundColor: InventoryPalette.slateDark,
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Tambah Barang',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
          body: Obx(() {
            final isLoading = _controller.isLoading.value;
            final allItems = _controller.items.toList();
            final categories = _controller.categories.toList();
            final filtered = _controller.filteredItems;
            final errorMessage = _controller.errorMessage.value;
            final hasFilter =
                _controller.searchQuery.value.trim().isNotEmpty ||
                _controller.selectedCategoryId.value != null ||
                _controller.stockStatusFilter.value !=
                    ItemStockStatusFilter.all;

            final columnCount = isDesktop ? 3 : (isWide ? 2 : 1);
            final horizontalPadding = isWide ? 28.0 : 16.0;

            return RefreshIndicator(
              onRefresh: _controller.loadInitialData,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  18,
                  horizontalPadding,
                  isWide ? 36 : 96,
                ),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1160),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _InventoryHeaderCard(
                            totalProducts: _controller.totalProducts,
                            totalStock: _controller.totalAvailableStock,
                            lowStockCount: _controller.lowStockCount,
                            isWide: isWide,
                            onAddItem: _openAddItem,
                          ),
                          const SizedBox(height: 16),
                          _SearchAndFilterPanel(
                            searchController: _searchController,
                            searchQuery: _controller.searchQuery.value,
                            onSearchChanged: (value) =>
                                _controller.searchQuery.value = value,
                            onClearSearch: () {
                              _searchController.clear();
                              _controller.searchQuery.value = '';
                            },
                            categories: categories,
                            selectedCategoryId:
                                _controller.selectedCategoryId.value,
                            onCategorySelected: (id) =>
                                _controller.selectedCategoryId.value = id,
                            selectedStatus: _controller.stockStatusFilter.value,
                            lowStockCount: _controller.lowStockCount,
                            onStatusSelected: (status) =>
                                _controller.stockStatusFilter.value = status,
                            totalCount: allItems.length,
                            filteredCount: filtered.length,
                            hasActiveFilter: hasFilter,
                            onResetFilters: _resetAllFilters,
                          ),
                          if (isLoading && allItems.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: const LinearProgressIndicator(
                                minHeight: 3,
                                color: InventoryPalette.accentIndigo,
                                backgroundColor: InventoryPalette.cardBorder,
                              ),
                            ),
                          ],
                          if (errorMessage != null &&
                              errorMessage.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            _ErrorBanner(
                              message: errorMessage,
                              onRetry: _controller.loadInitialData,
                            ),
                          ],
                          const SizedBox(height: 16),
                          if (isLoading && allItems.isEmpty)
                            const _LoadingStateCard()
                          else if (filtered.isEmpty)
                            _EmptyItemsState(
                              hasFilter: hasFilter,
                              hasError:
                                  errorMessage != null &&
                                  errorMessage.isNotEmpty,
                              onResetFilter: _resetAllFilters,
                              onAddItem: _openAddItem,
                              onRetry: _controller.loadInitialData,
                            )
                          else
                            _ResponsiveItemGrid(
                              items: filtered,
                              columnCount: columnCount,
                              onItemTap: (item) =>
                                  Get.toNamed(Routes.itemDetail, arguments: item),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }
}

class _InventoryHeaderCard extends StatelessWidget {
  const _InventoryHeaderCard({
    required this.totalProducts,
    required this.totalStock,
    required this.lowStockCount,
    required this.isWide,
    required this.onAddItem,
  });

  final int totalProducts;
  final int totalStock;
  final int lowStockCount;
  final bool isWide;
  final VoidCallback onAddItem;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.decimalPattern();

    final summaryContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Katalog & Stok Gudang',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Kelola data barang, kode SKU, kategori, lokasi rak, dan pantau batas stok minimum.',
          style: TextStyle(
            color: Color(0xFFCBD5E1),
            fontSize: 13,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _HeaderMetricChip(
              icon: Icons.inventory_2_outlined,
              label: '${fmt.format(totalProducts)} Produk',
              accent: InventoryPalette.accentIndigo,
            ),
            _HeaderMetricChip(
              icon: Icons.layers_outlined,
              label: '${fmt.format(totalStock)} Total Stok',
              accent: InventoryPalette.accentEmerald,
            ),
            _HeaderMetricChip(
              icon: Icons.warning_amber_rounded,
              label: lowStockCount > 0
                  ? '${fmt.format(lowStockCount)} Stok Menipis'
                  : 'Semua Stok Aman',
              accent: lowStockCount > 0
                  ? InventoryPalette.accentAmber
                  : InventoryPalette.accentEmerald,
            ),
          ],
        ),
      ],
    );

    final addButton = FilledButton.icon(
      onPressed: onAddItem,
      style: FilledButton.styleFrom(
        backgroundColor: InventoryPalette.accentAmber,
        foregroundColor: InventoryPalette.slateDark,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: const Icon(Icons.add_rounded, size: 20),
      label: const Text(
        'Tambah Barang',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    );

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
      padding: EdgeInsets.all(isWide ? 22 : 16),
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: summaryContent),
                const SizedBox(width: 20),
                addButton,
              ],
            )
          : summaryContent,
    );
  }
}

class _HeaderMetricChip extends StatelessWidget {
  const _HeaderMetricChip({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;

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
          Icon(icon, size: 14, color: accent),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchAndFilterPanel extends StatelessWidget {
  const _SearchAndFilterPanel({
    required this.searchController,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
    required this.selectedStatus,
    required this.lowStockCount,
    required this.onStatusSelected,
    required this.totalCount,
    required this.filteredCount,
    required this.hasActiveFilter,
    required this.onResetFilters,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final List<CategoryModel> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onCategorySelected;
  final ItemStockStatusFilter selectedStatus;
  final int lowStockCount;
  final ValueChanged<ItemStockStatusFilter> onStatusSelected;
  final int totalCount;
  final int filteredCount;
  final bool hasActiveFilter;
  final VoidCallback onResetFilters;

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
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari nama barang atau SKU...',
              hintStyle: const TextStyle(
                color: InventoryPalette.textMuted,
                fontSize: 14,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 22,
                color: InventoryPalette.accentIndigo,
              ),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: onClearSearch,
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: InventoryPalette.textMuted,
                      ),
                    )
                  : null,
              filled: true,
              fillColor: InventoryPalette.inputFill,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: InventoryPalette.cardBorder,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: InventoryPalette.cardBorder,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(
                  color: InventoryPalette.accentIndigo,
                  width: 1.6,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Kategori',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: InventoryPalette.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _FilterPill(
                    label: 'Semua',
                    isSelected: selectedCategoryId == null,
                    activeBackground: InventoryPalette.slateDark,
                    activeForeground: Colors.white,
                    onTap: () => onCategorySelected(null),
                  ),
                ),
                ...categories.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterPill(
                      label: category.name,
                      isSelected: selectedCategoryId == category.id,
                      activeBackground: InventoryPalette.accentIndigo,
                      activeForeground: Colors.white,
                      onTap: () => onCategorySelected(
                        selectedCategoryId == category.id ? null : category.id,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Status Stok',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: InventoryPalette.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: ItemStockStatusFilter.values.map((status) {
                final isSelected = selectedStatus == status;
                final (dotColor, activeBg, activeFg) = switch (status) {
                  ItemStockStatusFilter.all => (
                    InventoryPalette.accentIndigo,
                    InventoryPalette.slateDark,
                    Colors.white,
                  ),
                  ItemStockStatusFilter.safe => (
                    InventoryPalette.accentEmerald,
                    InventoryPalette.accentEmerald,
                    Colors.white,
                  ),
                  ItemStockStatusFilter.low => (
                    InventoryPalette.accentAmber,
                    InventoryPalette.accentAmber,
                    InventoryPalette.slateDark,
                  ),
                };

                final label =
                    status == ItemStockStatusFilter.low && lowStockCount > 0
                    ? '${status.label} ($lowStockCount)'
                    : status.label;

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _FilterPill(
                    label: label,
                    dotColor: isSelected ? activeFg : dotColor,
                    isSelected: isSelected,
                    activeBackground: activeBg,
                    activeForeground: activeFg,
                    onTap: () => onStatusSelected(status),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: InventoryPalette.cardBorder),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                hasActiveFilter
                    ? 'Menampilkan $filteredCount dari $totalCount barang'
                    : 'Total $totalCount barang aktif',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: InventoryPalette.slateMid,
                ),
              ),
              if (hasActiveFilter)
                InkWell(
                  onTap: onResetFilters,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.filter_alt_off_outlined,
                          size: 14,
                          color: InventoryPalette.accentRose,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Reset Filter',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: InventoryPalette.accentRose,
                          ),
                        ),
                      ],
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.activeBackground,
    required this.activeForeground,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool isSelected;
  final Color activeBackground;
  final Color activeForeground;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? activeBackground : InventoryPalette.inputFill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? activeBackground : InventoryPalette.cardBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dotColor != null) ...[
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected
                      ? activeForeground
                      : InventoryPalette.slateMid,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResponsiveItemGrid extends StatelessWidget {
  const _ResponsiveItemGrid({
    required this.items,
    required this.columnCount,
    required this.onItemTap,
  });

  final List<ItemModel> items;
  final int columnCount;
  final ValueChanged<ItemModel> onItemTap;

  @override
  Widget build(BuildContext context) {
    if (columnCount <= 1) {
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return _ItemCard(item: item, onTap: () => onItemTap(item));
        },
      );
    }

    final rowCount = (items.length / columnCount).ceil();
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rowCount,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, rowIndex) {
        final start = rowIndex * columnCount;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var col = 0; col < columnCount; col++) ...[
              if (col > 0) const SizedBox(width: 12),
              Expanded(
                child: (start + col) < items.length
                    ? _ItemCard(
                        item: items[start + col],
                        onTap: () => onItemTap(items[start + col]),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.onTap});

  final ItemModel item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isLow = item.isLowStock;
    final isOutOfStock = item.stock <= 0;
    final stockAccent = isOutOfStock
        ? InventoryPalette.accentRose
        : (isLow ? InventoryPalette.accentAmber : InventoryPalette.accentEmerald);

    final fmt = NumberFormat.decimalPattern();
    final hasRack =
        item.rackLocation != null && item.rackLocation!.trim().isNotEmpty;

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
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ItemImageBox(
                      imageUrl: item.imageUrl,
                      localImagePath: item.localImagePath,
                      width: 68,
                      height: 68,
                      borderRadius: 14,
                      placeholderIconSize: 28,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    color: InventoryPalette.slateDark,
                                    height: 1.25,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _StockStatusBadge(
                                isLowStock: isLow,
                                isOutOfStock: isOutOfStock,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              _MetadataTag(
                                icon: Icons.qr_code_2_rounded,
                                label: item.sku,
                              ),
                              _MetadataTag(
                                icon: Icons.category_outlined,
                                label: item.categoryName ?? 'Tanpa Kategori',
                              ),
                              if (hasRack)
                                _MetadataTag(
                                  icon: Icons.shelves,
                                  label: item.rackLocation!.trim(),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: InventoryPalette.inputFill,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: InventoryPalette.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: stockAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Stok: ${fmt.format(item.stock)} ${item.unit}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: InventoryPalette.slateDark,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'Min: ${fmt.format(item.minStock)} ${item.unit}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: InventoryPalette.textMuted,
                              ),
                            ),
                            if (!item.synced)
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
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: InventoryPalette.textMuted,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetadataTag extends StatelessWidget {
  const _MetadataTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: InventoryPalette.inputFill,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: InventoryPalette.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: InventoryPalette.textMuted),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: InventoryPalette.slateMid,
              ),
            ),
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
  });

  final bool isLowStock;
  final bool isOutOfStock;

  @override
  Widget build(BuildContext context) {
    final (bgColor, borderColor, textColor, label) = isOutOfStock
        ? (
            InventoryPalette.accentRose.withValues(alpha: 0.12),
            InventoryPalette.accentRose.withValues(alpha: 0.30),
            const Color(0xFF9F1239),
            'Stok Habis',
          )
        : isLowStock
        ? (
            InventoryPalette.accentAmber.withValues(alpha: 0.14),
            InventoryPalette.accentAmber.withValues(alpha: 0.35),
            const Color(0xFF92400E),
            'Stok Menipis',
          )
        : (
            InventoryPalette.accentEmerald.withValues(alpha: 0.12),
            InventoryPalette.accentEmerald.withValues(alpha: 0.30),
            const Color(0xFF065F46),
            'Stok Aman',
          );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: InventoryPalette.accentRose.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: InventoryPalette.accentRose.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: InventoryPalette.accentRose,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF9F1239),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: InventoryPalette.accentRose,
            ),
            child: const Text(
              'Coba Lagi',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingStateCard extends StatelessWidget {
  const _LoadingStateCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: InventoryPalette.cardBorder),
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: InventoryPalette.accentIndigo),
          SizedBox(height: 16),
          Text(
            'Memuat daftar barang...',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: InventoryPalette.slateDark,
              fontSize: 15,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Mengambil data barang dari penyimpanan lokal dan sinkronisasi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: InventoryPalette.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _EmptyItemsState extends StatelessWidget {
  const _EmptyItemsState({
    required this.hasFilter,
    required this.hasError,
    required this.onResetFilter,
    required this.onAddItem,
    required this.onRetry,
  });

  final bool hasFilter;
  final bool hasError;
  final VoidCallback onResetFilter;
  final VoidCallback onAddItem;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: InventoryPalette.cardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: InventoryPalette.inputFill,
              shape: BoxShape.circle,
              border: Border.all(color: InventoryPalette.cardBorder),
            ),
            child: Icon(
              hasFilter
                  ? Icons.search_off_rounded
                  : (hasError
                        ? Icons.cloud_off_rounded
                        : Icons.inventory_2_outlined),
              size: 42,
              color: hasError
                  ? InventoryPalette.accentRose
                  : InventoryPalette.accentIndigo,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            hasFilter ? 'Barang tidak ditemukan' : 'Belum ada barang',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16.5,
              color: InventoryPalette.slateDark,
            ),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Text(
              hasFilter
                  ? 'Coba ubah kata kunci pencarian, kategori, atau filter status stok.'
                  : 'Tambahkan barang pertama Anda untuk mulai memantau stok gudang.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: InventoryPalette.textMuted,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 10,
            children: [
              if (hasFilter)
                OutlinedButton.icon(
                  onPressed: onResetFilter,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: InventoryPalette.slateDark,
                    side: const BorderSide(color: InventoryPalette.inputBorder),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.filter_alt_off_outlined),
                  label: const Text('Reset Filter'),
                )
              else
                FilledButton.icon(
                  onPressed: onAddItem,
                  style: FilledButton.styleFrom(
                    backgroundColor: InventoryPalette.slateDark,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Tambah Barang'),
                ),
              if (hasError)
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Muat Ulang'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
