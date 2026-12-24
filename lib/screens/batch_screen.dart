import 'package:flutter/material.dart';
import '../models/billing_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/classic_widgets.dart';

class BatchScreen extends StatefulWidget {
  final AppState appState;

  const BatchScreen({super.key, required this.appState});

  @override
  State<BatchScreen> createState() => _BatchScreenState();
}

class _BatchScreenState extends State<BatchScreen> {
  String _search = '';

  void _openAddBatchDialog() {
    final formKey = GlobalKey<FormState>();
    final batchCtrl = TextEditingController(
      text: 'BCH-2026-0${widget.appState.batches.length + 1}',
    );
    final qtyCtrl = TextEditingController(text: '20');
    final costCtrl = TextEditingController();
    StockItem? selectedItem = widget.appState.stockItems.isNotEmpty
        ? widget.appState.stockItems.first
        : null;
    if (selectedItem != null) {
      costCtrl.text = selectedItem.purchasePrice.toStringAsFixed(0);
    }
    String supplierName = widget.appState.suppliers.isNotEmpty
        ? widget.appState.suppliers.first.name
        : 'Default Supplier';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Stock Batch'),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: batchCtrl,
                      decoration: const InputDecoration(labelText: 'Batch No'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<StockItem>(
                      initialValue: selectedItem,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Product'),
                      items: widget.appState.stockItems
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text('${item.sku} • ${item.name}',
                                  overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setDialogState(() {
                          selectedItem = val;
                          if (val != null) {
                            costCtrl.text =
                                val.purchasePrice.toStringAsFixed(0);
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: supplierName,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Supplier'),
                      items: widget.appState.suppliers
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.name,
                              child: Text(s.name,
                                  overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() => supplierName = val);
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: qtyCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Batch Qty'),
                            validator: (v) {
                              final n = int.tryParse(v ?? '');
                              return (n == null || n <= 0) ? 'Invalid' : null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: costCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Unit Cost (₹)'),
                            validator: (v) {
                              final n = double.tryParse(v ?? '');
                              return (n == null || n <= 0) ? 'Invalid' : null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('CANCEL'),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate() || selectedItem == null) {
                  return;
                }
                widget.appState.addBatch(
                  batchNo: batchCtrl.text,
                  stockItem: selectedItem!,
                  supplierName: supplierName,
                  quantity: int.parse(qtyCtrl.text.trim()),
                  unitCost: double.parse(costCtrl.text.trim()),
                );
                Navigator.pop(ctx);
              },
              child: const Text('SAVE BATCH'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final filtered = widget.appState.batches.where((b) {
          final q = _search.trim().toLowerCase();
          return q.isEmpty ||
              b.batchNo.toLowerCase().contains(q) ||
              b.stockSku.toLowerCase().contains(q) ||
              b.itemName.toLowerCase().contains(q) ||
              b.supplierName.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Batch Management')),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppTheme.primaryNavy,
            foregroundColor: Colors.white,
            onPressed: _openAddBatchDialog,
            icon: const Icon(Icons.add),
            label: const Text('Add Batch'),
          ),
          bottomNavigationBar: VendhanBottomNavBar(
            appState: widget.appState,
            activeIndex: 2,
          ),
          body: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(14),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText: 'Search batch no, SKU, product, or supplier...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                child: filtered.isEmpty
                    ? const ClassicEmptyState(
                        icon: Icons.qr_code_2_outlined,
                        message: 'No batches found.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final b = filtered[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFEFF4FF),
                                child: const Icon(
                                  Icons.layers_rounded,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              title: Text(
                                '${b.batchNo} • ${b.itemName}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                'SKU: ${b.stockSku} • ${b.supplierName}\nReceived: ${formatDate(b.receivedDate)} • Cost: ${formatCurrency(b.unitCost)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                  height: 1.35,
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: AppTheme.successGreen
                                      .withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${b.quantity} pcs',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                    color: AppTheme.successGreen,
                                  ),
                                ),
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
