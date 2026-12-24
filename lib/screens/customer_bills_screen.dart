import 'package:flutter/material.dart';
import '../models/billing_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/classic_widgets.dart';
import 'billing_screen.dart';

class CustomerBillsScreen extends StatefulWidget {
  final AppState appState;

  const CustomerBillsScreen({super.key, required this.appState});

  @override
  State<CustomerBillsScreen> createState() => _CustomerBillsScreenState();
}

class _CustomerBillsScreenState extends State<CustomerBillsScreen> {
  String _search = '';
  String _paymentFilter = 'All';

  void _showReceipt(Invoice inv) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(inv.invoiceNumber,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(formatDate(inv.date),
                style:
                    const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          ],
        ),
        content: SizedBox(
          width: 340,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Customer: ${inv.client.name}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('Phone: ${inv.client.phone}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textMuted)),
                Text('Payment: ${inv.paymentMethod}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textMuted)),
                const SizedBox(height: 10),
                const Divider(),
                ...inv.items.map(
                  (line) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${line.stockItem.name} × ${line.quantity}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(formatCurrency(line.lineTotal)),
                      ],
                    ),
                  ),
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Grand Total',
                        style: TextStyle(fontWeight: FontWeight.w800)),
                    Text(
                      formatCurrency(inv.grandTotal),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
        final filtered = widget.appState.invoices.where((inv) {
          final q = _search.trim().toLowerCase();
          final matchesSearch = q.isEmpty ||
              inv.invoiceNumber.toLowerCase().contains(q) ||
              inv.client.name.toLowerCase().contains(q);
          if (!matchesSearch) return false;
          if (_paymentFilter == 'All') return true;
          return inv.paymentMethod.toLowerCase() ==
              _paymentFilter.toLowerCase();
        }).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Customer Bills')),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppTheme.primaryNavy,
            foregroundColor: Colors.white,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BillingScreen(appState: widget.appState),
              ),
            ),
            icon: const Icon(Icons.add),
            label: const Text('New Bill'),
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
                child: Column(
                  children: [
                    TextField(
                      onChanged: (v) => setState(() => _search = v),
                      decoration: const InputDecoration(
                        hintText: 'Search bill no or customer name...',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', 'Cash', 'UPI', 'Card', 'Paid']
                            .map(
                              (mode) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(mode),
                                  selected: _paymentFilter == mode,
                                  onSelected: (_) =>
                                      setState(() => _paymentFilter = mode),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: filtered.isEmpty
                    ? const ClassicEmptyState(
                        icon: Icons.receipt_long_outlined,
                        message: 'No customer bills match your filter.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final inv = filtered[index];
                          return Card(
                            child: ListTile(
                              onTap: () => _showReceipt(inv),
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFFEFF4FF),
                                child: const Icon(
                                  Icons.receipt_long_rounded,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              title: Text(
                                '${inv.invoiceNumber} • ${inv.client.name}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                '${formatDate(inv.date)} • ${inv.items.length} item(s) • ${inv.paymentMethod}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              trailing: Text(
                                formatCurrency(inv.grandTotal),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                  color: AppTheme.primaryNavy,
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
