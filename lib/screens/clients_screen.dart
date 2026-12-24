import 'package:flutter/material.dart';
import '../models/billing_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/classic_widgets.dart';

class ClientsScreen extends StatefulWidget {
  final AppState appState;

  const ClientsScreen({super.key, required this.appState});

  @override
  State<ClientsScreen> createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  String _searchQuery = '';

  void _openClientDialog({Client? existing}) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final addressCtrl = TextEditingController(text: existing?.address ?? '');
    final gstinCtrl = TextEditingController(text: existing?.gstin ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add New Client' : 'Edit Client'),
        content: SizedBox(
          width: 380,
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Client / Company Name'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Phone Number'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email (Optional)'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: addressCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Address (Optional)'),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: gstinCtrl,
                    decoration:
                        const InputDecoration(labelText: 'GSTIN (Optional)'),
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
                widget.appState.addClient(
                  name: nameCtrl.text,
                  phone: phoneCtrl.text,
                  email: emailCtrl.text,
                  address: addressCtrl.text,
                  gstin: gstinCtrl.text,
                );
              } else {
                widget.appState.updateClient(
                  existing.copyWith(
                    name: nameCtrl.text.trim(),
                    phone: phoneCtrl.text.trim(),
                    email: emailCtrl.text.trim(),
                    address: addressCtrl.text.trim(),
                    gstin: gstinCtrl.text.trim(),
                  ),
                );
              }
              Navigator.of(ctx).pop();
            },
            child: Text(existing == null ? 'SAVE CLIENT' : 'UPDATE'),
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
        final filtered = widget.appState.clients.where((c) {
          if (_searchQuery.isEmpty) return true;
          final q = _searchQuery.toLowerCase();
          return c.name.toLowerCase().contains(q) ||
              c.phone.toLowerCase().contains(q) ||
              c.gstin.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Client Name List')),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppTheme.primaryNavy,
            foregroundColor: Colors.white,
            onPressed: () => _openClientDialog(),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add Client'),
          ),
          bottomNavigationBar: VendhanBottomNavBar(
            appState: widget.appState,
            activeIndex: -1,
          ),
          body: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: const InputDecoration(
                    hintText: 'Search client name, phone, or GSTIN...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                child: filtered.isEmpty
                    ? const ClassicEmptyState(
                        icon: Icons.people_outline,
                        message: 'No clients found.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final client = filtered[index];
                          final billed =
                              widget.appState.totalBilledForClient(client.id);
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              leading: CircleAvatar(
                                backgroundColor:
                                    AppTheme.primaryNavy.withValues(alpha: 0.1),
                                child: Text(
                                  client.name.isNotEmpty
                                      ? client.name[0].toUpperCase()
                                      : 'C',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primaryNavy,
                                  ),
                                ),
                              ),
                              title: Text(
                                client.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  '${client.phone}'
                                  '${client.address.isNotEmpty ? ' • ${client.address}' : ''}'
                                  '${client.gstin.isNotEmpty ? '\nGSTIN: ${client.gstin}' : ''}'
                                  '\nTotal Billed: ${formatCurrency(billed)}',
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
                                    _openClientDialog(existing: client),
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
