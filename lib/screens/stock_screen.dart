import 'package:flutter/material.dart';
import '../models/billing_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/classic_widgets.dart';

class StockScreen extends StatefulWidget {
  final AppState appState;
  final String? initialCategory;

  const StockScreen({
    super.key,
    required this.appState,
    this.initialCategory,
  });

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  String _searchQuery = '';
  String _filter = 'All';
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  String _assetForCategory(String category) {
    switch (category.toLowerCase()) {
      case "men's wear":
        return 'assets/images/cat_mens_wear.jpg';
      case "women's wear":
        return 'assets/images/cat_womens_wear.jpg';
      case 'kids wear':
        return 'assets/images/cat_kids_wear.jpg';
      case 'denim':
        return 'assets/images/cat_denim.jpg';
      case 'jeans':
        return 'assets/images/cat_jeans.jpg';
      case 'sweatshirts':
        return 'assets/images/cat_sweatshirts.jpg';
      case 'suits':
        return 'assets/images/cat_suits.jpg';
      case 'traditional':
        return 'assets/images/cat_traditional.jpg';
      default:
        return 'assets/images/cat_mens_wear.jpg';
    }
  }

  void _openStockDialog({StockItem? existing}) {
    final formKey = GlobalKey<FormState>();
    final skuCtrl = TextEditingController(text: existing?.sku ?? '');
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final categoryCtrl = TextEditingController(
        text: existing?.category ?? _selectedCategory ?? "Men's Wear");
    final unitCtrl = TextEditingController(text: existing?.unit ?? 'Pcs');
    final purchaseCtrl = TextEditingController(
        text: existing != null ? existing.purchasePrice.toStringAsFixed(0) : '');
    final sellingCtrl = TextEditingController(
        text: existing != null ? existing.sellingPrice.toStringAsFixed(0) : '');
    final qtyCtrl = TextEditingController(
        text: existing != null ? '${existing.quantity}' : '0');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add New Stock Item' : 'Edit Stock Item'),
        content: SizedBox(
          width: 380,
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: skuCtrl,
                    decoration: const InputDecoration(labelText: 'SKU / Code'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Product Name'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: categoryCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Category'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: unitCtrl,
                          decoration: const InputDecoration(labelText: 'Unit'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: purchaseCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Cost (₹)'),
                          validator: (v) =>
                              double.tryParse(v ?? '') == null ? 'Invalid' : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: sellingCtrl,
                          keyboardType: TextInputType.number,
                          decoration:
                              const InputDecoration(labelText: 'Sell Price (₹)'),
                          validator: (v) =>
                              double.tryParse(v ?? '') == null ? 'Invalid' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Opening / Current Qty'),
                    validator: (v) =>
                        int.tryParse(v ?? '') == null ? 'Invalid' : null,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              if (existing == null) {
                widget.appState.addStockItem(
                  sku: skuCtrl.text,
                  name: nameCtrl.text,
                  category: categoryCtrl.text,
                  unit: unitCtrl.text,
                  purchasePrice: double.parse(purchaseCtrl.text),
                  sellingPrice: double.parse(sellingCtrl.text),
                  quantity: int.parse(qtyCtrl.text),
                );
              } else {
                widget.appState.updateStockItem(
                  existing.copyWith(
                    sku: skuCtrl.text.trim(),
                    name: nameCtrl.text.trim(),
                    category: categoryCtrl.text.trim(),
                    unit: unitCtrl.text.trim(),
                    purchasePrice: double.parse(purchaseCtrl.text),
                    sellingPrice: double.parse(sellingCtrl.text),
                    quantity: int.parse(qtyCtrl.text),
                  ),
                );
              }
              Navigator.of(ctx).pop();
            },
            child: Text(existing == null ? 'SAVE ITEM' : 'UPDATE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final filtered = widget.appState.stockItems.where((item) {
          if (_selectedCategory != null &&
              item.category.toLowerCase() !=
                  _selectedCategory!.toLowerCase()) {
            return false;
          }
          final matchesQuery = _searchQuery.isEmpty ||
              item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              item.sku.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              item.category.toLowerCase().contains(_searchQuery.toLowerCase());
          if (!matchesQuery) return false;
          if (_filter == 'Low Stock') return item.isLowStock;
          if (_filter == 'Out of Stock') return item.isOutOfStock;
          return true;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(
              _selectedCategory != null
                  ? 'Stock • $_selectedCategory'
                  : 'Stock Inventory',
            ),
            actions: [
              if (_selectedCategory != null)
                TextButton(
                  onPressed: () => setState(() => _selectedCategory = null),
                  child: const Text(
                    'Show All',
                    style: TextStyle(color: AppTheme.accentGold),
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppTheme.primaryNavy,
            foregroundColor: Colors.white,
            onPressed: () => _openStockDialog(),
            icon: const Icon(Icons.add),
            label: const Text('Add Stock'),
          ),
          bottomNavigationBar: VendhanBottomNavBar(
            appState: widget.appState,
            activeIndex: 1,
          ),
          body: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  children: [
                    TextField(
                      onChanged: (v) => setState(() => _searchQuery = v),
                      decoration: const InputDecoration(
                        hintText: 'Search by product name, SKU, or category...',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final label in const ['All', 'Low Stock', 'Out of Stock'])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: _filter == label,
                              onSelected: (_) => setState(() => _filter = label),
                            ),
                          ),
                        const Spacer(),
                        Text(
                          'Val: ${formatCurrency(widget.appState.totalInventoryValue)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: filtered.isEmpty
                    ? const ClassicEmptyState(
                        icon: Icons.inventory_2_outlined,
                        message: 'No stock items match your filter.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final statusColor = item.isOutOfStock
                              ? AppTheme.dangerRed
                              : (item.isLowStock
                                  ? AppTheme.warningAmber
                                  : AppTheme.successGreen);
                          final statusText = item.isOutOfStock
                              ? 'Out of Stock'
                              : (item.isLowStock ? 'Low Stock' : 'In Stock');

                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  _assetForCategory(item.category),
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      '$statusText (${item.quantity} ${item.unit})',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  'SKU: ${item.sku} • ${item.category}\nCost: ${formatCurrency(item.purchasePrice)}  |  Sell: ${formatCurrency(item.sellingPrice)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textMuted,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    _openStockDialog(existing: item),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
