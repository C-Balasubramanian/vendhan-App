import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/billing_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/classic_widgets.dart';

class SuppliersScreen extends StatefulWidget {
  final AppState appState;

  const SuppliersScreen({super.key, required this.appState});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  String _search = '';
  final ImagePicker _picker = ImagePicker();

  void _openSupplierDialog({Supplier? existing}) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final shopNameCtrl = TextEditingController(text: existing?.shopName ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final addressCtrl = TextEditingController(text: existing?.address ?? '');
    final gstinCtrl = TextEditingController(text: existing?.gstin ?? '');
    final catCtrl =
        TextEditingController(text: existing?.category ?? 'Apparel');
    Uint8List? cardBytes = existing?.visitingCardBytes;
    bool clearedCard = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Supplier' : 'Edit Supplier'),
          content: SizedBox(
            width: 360,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Supplier Name'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: shopNameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Shop Name'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration:
                          const InputDecoration(labelText: 'Phone Number'),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: catCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Supplied Category'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(labelText: 'Location'),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: gstinCtrl,
                      decoration: const InputDecoration(labelText: 'GSTIN'),
                    ),
                    const SizedBox(height: 12),
                    if (cardBytes != null) ...[
                      Stack(
                        alignment: Alignment.topRight,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(
                              cardBytes!,
                              height: 110,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          IconButton(
                            icon: const CircleAvatar(
                              radius: 12,
                              backgroundColor: AppTheme.dangerRed,
                              child: Icon(Icons.close,
                                  size: 14, color: Colors.white),
                            ),
                            onPressed: () {
                              setDialogState(() {
                                cardBytes = null;
                                clearedCard = true;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final picked = await _picker.pickImage(
                            source: ImageSource.gallery,
                            imageQuality: 85,
                          );
                          if (picked == null) return;
                          final bytes = await picked.readAsBytes();
                          if (!ctx.mounted) return;
                          setDialogState(() {
                            cardBytes = bytes;
                            clearedCard = false;
                          });
                        },
                        icon: const Icon(Icons.credit_card_outlined, size: 18),
                        label: Text(
                          cardBytes == null
                              ? 'Upload Visiting Card (Optional)'
                              : 'Change Visiting Card',
                        ),
                      ),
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
                if (!formKey.currentState!.validate()) return;
                if (existing == null) {
                  widget.appState.addSupplier(
                    name: nameCtrl.text,
                    shopName: shopNameCtrl.text,
                    phone: phoneCtrl.text,
                    address: addressCtrl.text,
                    gstin: gstinCtrl.text,
                    category: catCtrl.text,
                    visitingCardBytes: cardBytes,
                  );
                } else {
                  widget.appState.updateSupplier(
                    existing.copyWith(
                      name: nameCtrl.text.trim(),
                      shopName: shopNameCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      address: addressCtrl.text.trim(),
                      gstin: gstinCtrl.text.trim(),
                      category: catCtrl.text.trim(),
                      visitingCardBytes: cardBytes,
                      clearVisitingCard: clearedCard,
                    ),
                  );
                }
                Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'SAVE' : 'UPDATE'),
            ),
          ],
        ),
      ),
    );
  }

  void _showVisitingCardPreview(Supplier supplier) {
    if (supplier.visitingCardBytes == null) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(supplier.shopName.isNotEmpty
            ? supplier.shopName
            : supplier.name),
        content: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.memory(
            supplier.visitingCardBytes!,
            fit: BoxFit.contain,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CLOSE'),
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
        final filtered = widget.appState.suppliers.where((s) {
          final q = _search.trim().toLowerCase();
          return q.isEmpty ||
              s.name.toLowerCase().contains(q) ||
              s.shopName.toLowerCase().contains(q) ||
              s.phone.toLowerCase().contains(q) ||
              s.category.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Suppliers')),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppTheme.primaryNavy,
            foregroundColor: Colors.white,
            onPressed: () => _openSupplierDialog(),
            icon: const Icon(Icons.add),
            label: const Text('Add Supplier'),
          ),
          bottomNavigationBar: VendhanBottomNavBar(
            appState: widget.appState,
            activeIndex: -1,
          ),
          body: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(14),
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText:
                        'Search supplier, shop name, phone, or category...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                child: filtered.isEmpty
                    ? const ClassicEmptyState(
                        icon: Icons.local_shipping_outlined,
                        message: 'No suppliers found.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final s = filtered[index];
                          return Card(
                            child: ListTile(
                              leading: s.visitingCardBytes != null
                                  ? InkWell(
                                      onTap: () => _showVisitingCardPreview(s),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.memory(
                                          s.visitingCardBytes!,
                                          width: 44,
                                          height: 44,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    )
                                  : CircleAvatar(
                                      backgroundColor: AppTheme.accentGold
                                          .withValues(alpha: 0.16),
                                      child: const Icon(
                                        Icons.local_shipping_rounded,
                                        color: AppTheme.primaryNavy,
                                      ),
                                    ),
                              title: Text(
                                s.shopName.isNotEmpty
                                    ? '${s.name} • ${s.shopName}'
                                    : s.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                              subtitle: Text(
                                '${s.phone} • ${s.category}'
                                '${s.address.isNotEmpty ? '\n${s.address}' : ''}'
                                '${s.gstin.isNotEmpty ? ' • GSTIN: ${s.gstin}' : ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                  height: 1.35,
                                ),
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    _openSupplierDialog(existing: s),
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
