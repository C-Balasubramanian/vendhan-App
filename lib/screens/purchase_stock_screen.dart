import 'package:flutter/material.dart';
import '../models/billing_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/classic_widgets.dart';

class PurchaseStockScreen extends StatefulWidget {
  final AppState appState;

  const PurchaseStockScreen({super.key, required this.appState});

  @override
  State<PurchaseStockScreen> createState() => _PurchaseStockScreenState();
}

class _PurchaseStockScreenState extends State<PurchaseStockScreen> {
  final _formKey = GlobalKey<FormState>();
  StockItem? _selectedItem;
  final _supplierCtrl = TextEditingController();
  final _refCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '10');
  final _costCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.appState.stockItems.isNotEmpty) {
      _selectedItem = widget.appState.stockItems.first;
      _costCtrl.text = _selectedItem!.purchasePrice.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _supplierCtrl.dispose();
    _refCtrl.dispose();
    _qtyCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  void _recordPurchase() {
    if (!_formKey.currentState!.validate() || _selectedItem == null) return;

    final qty = int.parse(_qtyCtrl.text.trim());
    final cost = double.parse(_costCtrl.text.trim());

    final entry = widget.appState.recordPurchase(
      stockItem: _selectedItem!,
      supplierName: _supplierCtrl.text,
      quantity: qty,
      unitCost: cost,
      referenceNo: _refCtrl.text,
    );

    _supplierCtrl.clear();
    _refCtrl.clear();
    _qtyCtrl.text = '10';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Recorded ${entry.referenceNo}: +$qty ${entry.itemName} added to stock.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final items = widget.appState.stockItems;
        final purchases = widget.appState.purchases;

        return Scaffold(
          appBar: AppBar(title: const Text('Purchase Stock')),
          bottomNavigationBar: VendhanBottomNavBar(
            appState: widget.appState,
            activeIndex: -1,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const ClassicSectionHeader(
                title: 'Record Supplier Purchase',
                subtitle: 'Adds received stock directly to inventory',
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        DropdownButtonFormField<StockItem>(
                          initialValue: items.contains(_selectedItem)
                              ? _selectedItem
                              : (items.isNotEmpty ? items.first : null),
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Select Stock Product',
                            prefixIcon: Icon(Icons.inventory_2_outlined),
                          ),
                          items: items
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(
                                    '${item.name} (In Stock: ${item.quantity})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedItem = val;
                              if (val != null) {
                                _costCtrl.text =
                                    val.purchasePrice.toStringAsFixed(0);
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _supplierCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Supplier / Vendor Name',
                            prefixIcon: Icon(Icons.local_shipping_outlined),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty)
                                  ? 'Enter supplier name'
                                  : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _qtyCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Purchased Qty',
                                ),
                                validator: (v) {
                                  final n = int.tryParse(v ?? '');
                                  return (n == null || n <= 0)
                                      ? 'Invalid qty'
                                      : null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _costCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Unit Cost (₹)',
                                ),
                                validator: (v) {
                                  final n = double.tryParse(v ?? '');
                                  return (n == null || n <= 0)
                                      ? 'Invalid cost'
                                      : null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _refCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Purchase Order / Bill Ref (Optional)',
                            prefixIcon: Icon(Icons.tag),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: items.isEmpty ? null : _recordPurchase,
                            icon: const Icon(Icons.add_shopping_cart_rounded),
                            label: const Text('RECORD PURCHASE & UPDATE STOCK'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ClassicSectionHeader(
                title: 'Purchase Ledger (${purchases.length})',
                subtitle: 'Recent inward stock entries',
              ),
              const SizedBox(height: 8),
              if (purchases.isEmpty)
                const ClassicEmptyState(
                  icon: Icons.receipt_outlined,
                  message: 'No purchase records yet.',
                )
              else
                Card(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: purchases.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final entry = purchases[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.successGreen.withValues(alpha: 0.12),
                          child: const Icon(
                            Icons.arrow_downward_rounded,
                            color: AppTheme.successGreen,
                            size: 18,
                          ),
                        ),
                        title: Text(
                          '${entry.referenceNo} • ${entry.itemName}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          '${entry.supplierName} • ${formatDate(entry.date)}\n+${entry.quantity} units @ ${formatCurrency(entry.unitCost)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                            height: 1.4,
                          ),
                        ),
                        trailing: Text(
                          formatCurrency(entry.totalCost),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: AppTheme.textPrimary,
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
