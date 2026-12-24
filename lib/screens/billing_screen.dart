import 'package:flutter/material.dart';
import '../models/billing_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/classic_widgets.dart';

class _DraftBill {
  final String label;
  final List<BillLineItem> items = [];
  String discountPct = '0';
  String givenAmount = '';
  String? finalAmountOverride;
  String gender = 'Male';
  bool replaceItem = false;

  _DraftBill(this.label);
}

class BillingScreen extends StatefulWidget {
  final AppState appState;

  const BillingScreen({super.key, required this.appState});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  Client? _selectedClient;
  final _customerNameCtrl = TextEditingController();
  final _customerPhoneCtrl = TextEditingController();
  final _customerLocationCtrl = TextEditingController();
  final _stockNameCtrl = TextEditingController();
  final _stockIdCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _discountPctCtrl = TextEditingController(text: '0');
  final _finalAmountCtrl = TextEditingController();
  final _givenAmountCtrl = TextEditingController();

  final List<_DraftBill> _bills = [_DraftBill('Bill-1')];
  int _activeBillIndex = 0;
  int _billCounter = 2;

  String _employeeName = 'Vendhan';
  String _paymentMethod = 'Cash';
  String _gender = 'Male';
  bool _replaceItem = false;
  StockItem? _matchedStockItem;

  List<BillLineItem> get _cart => _bills[_activeBillIndex].items;

  @override
  void initState() {
    super.initState();
    final clients = widget.appState.clients;
    if (clients.isNotEmpty) {
      _selectedClient = clients.lastWhere(
        (c) => c.name.toLowerCase().contains('walk-in'),
        orElse: () => clients.first,
      );
    }
    _syncSummaryFields();
  }

  @override
  void dispose() {
    _customerNameCtrl.dispose();
    _customerPhoneCtrl.dispose();
    _customerLocationCtrl.dispose();
    _stockNameCtrl.dispose();
    _stockIdCtrl.dispose();
    _qtyCtrl.dispose();
    _discountPctCtrl.dispose();
    _finalAmountCtrl.dispose();
    _givenAmountCtrl.dispose();
    super.dispose();
  }

  double get _subtotal => _cart.fold(0.0, (sum, item) => sum + item.subtotal);
  double get _discountPercent =>
      (double.tryParse(_discountPctCtrl.text.trim()) ?? 0.0).clamp(0.0, 100.0);
  double get _discountAmount => _subtotal * (_discountPercent / 100.0);
  double get _taxAmount => (_subtotal - _discountAmount) * 0.18;
  double get _netPayable =>
      (_subtotal - _discountAmount + _taxAmount).clamp(0.0, double.infinity);

  double get _finalAmount {
    final override = double.tryParse(_finalAmountCtrl.text.trim());
    if (_bills[_activeBillIndex].finalAmountOverride != null &&
        override != null) {
      return override.clamp(0.0, double.infinity);
    }
    return _netPayable;
  }

  double get _givenAmount =>
      double.tryParse(_givenAmountCtrl.text.trim()) ?? 0.0;

  double get _changeAmount =>
      (_givenAmount - _finalAmount).clamp(0.0, double.infinity);

  void _syncSummaryFields() {
    final draft = _bills[_activeBillIndex];
    _discountPctCtrl.text = draft.discountPct;
    _givenAmountCtrl.text = draft.givenAmount;
    _gender = draft.gender;
    _replaceItem = draft.replaceItem;
    if (draft.finalAmountOverride != null) {
      _finalAmountCtrl.text = draft.finalAmountOverride!;
    } else {
      _finalAmountCtrl.text = _netPayable.toStringAsFixed(2);
    }
  }

  void _switchBill(int index) {
    _saveDraftFields();
    setState(() {
      _activeBillIndex = index;
      _syncSummaryFields();
    });
  }

  void _saveDraftFields() {
    final draft = _bills[_activeBillIndex];
    draft.discountPct = _discountPctCtrl.text;
    draft.givenAmount = _givenAmountCtrl.text;
    draft.gender = _gender;
    draft.replaceItem = _replaceItem;
  }

  void _addNewBillTab() {
    _saveDraftFields();
    setState(() {
      _bills.add(_DraftBill('Bill-${_billCounter++}'));
      _activeBillIndex = _bills.length - 1;
      _syncSummaryFields();
    });
  }

  void _closeBillTab(int index) {
    if (_bills.length <= 1) {
      setState(() {
        _cart.clear();
        _bills[0].finalAmountOverride = null;
        _bills[0].discountPct = '0';
        _bills[0].givenAmount = '';
        _syncSummaryFields();
      });
      return;
    }
    setState(() {
      _bills.removeAt(index);
      if (_activeBillIndex >= _bills.length) {
        _activeBillIndex = _bills.length - 1;
      }
      _syncSummaryFields();
    });
  }

  void _onStockIdChanged(String value) {
    final q = value.trim().toLowerCase();
    if (q.isEmpty) {
      setState(() {
        _matchedStockItem = null;
        _stockNameCtrl.clear();
      });
      return;
    }
    StockItem? match;
    for (final item in widget.appState.stockItems) {
      if (item.sku.toLowerCase() == q || item.id.toLowerCase() == q) {
        match = item;
        break;
      }
    }
    setState(() {
      _matchedStockItem = match;
      _stockNameCtrl.text = match?.name ?? '';
    });
  }

  void _addMatchedStockById() {
    final item = _matchedStockItem;
    if (item == null) {
      _showMsg('Enter a valid Stock ID (e.g. MEN-SHRT-01).');
      return;
    }
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (qty <= 0) {
      _showMsg('Quantity must be at least 1.');
      return;
    }
    if (item.quantity <= 0) {
      _showMsg('${item.name} is out of stock.');
      return;
    }
    final existingIdx =
        _cart.indexWhere((line) => line.stockItem.id == item.id);
    final currentQty = existingIdx == -1 ? 0 : _cart[existingIdx].quantity;
    if (!_replaceItem && currentQty + qty > item.quantity) {
      _showMsg('Only ${item.quantity} ${item.unit} available in stock.');
      return;
    }
    setState(() {
      if (_replaceItem && _cart.isNotEmpty) {
        _cart[_cart.length - 1] = BillLineItem(
          stockItem: item,
          quantity: qty,
          unitPrice: item.sellingPrice,
        );
      } else if (existingIdx != -1) {
        _cart[existingIdx] =
            _cart[existingIdx].copyWith(quantity: currentQty + qty);
      } else {
        _cart.add(
          BillLineItem(
            stockItem: item,
            quantity: qty,
            unitPrice: item.sellingPrice,
          ),
        );
      }
      _bills[_activeBillIndex].finalAmountOverride = null;
      _stockIdCtrl.clear();
      _stockNameCtrl.clear();
      _qtyCtrl.text = '1';
      _matchedStockItem = null;
      _syncSummaryFields();
    });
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

  void _updateCartQty(int index, int delta) {
    final line = _cart[index];
    final nextQty = line.quantity + delta;
    if (nextQty <= 0) {
      setState(() {
        _cart.removeAt(index);
        _bills[_activeBillIndex].finalAmountOverride = null;
        _syncSummaryFields();
      });
      return;
    }
    if (nextQty > line.stockItem.quantity) {
      _showMsg('Maximum available stock is ${line.stockItem.quantity}.');
      return;
    }
    setState(() {
      _cart[index] = line.copyWith(quantity: nextQty);
      _bills[_activeBillIndex].finalAmountOverride = null;
      _syncSummaryFields();
    });
  }

  void _editAdjustedPrice(int index) {
    final line = _cart[index];
    final ctrl = TextEditingController(text: line.unitPrice.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Adj. Price • ${line.stockItem.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Adjusted Unit Price (₹)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text.trim());
              if (val != null && val >= 0) {
                setState(() {
                  _cart[index] = line.copyWith(unitPrice: val);
                  _bills[_activeBillIndex].finalAmountOverride = null;
                  _syncSummaryFields();
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('APPLY'),
          ),
        ],
      ),
    );
  }

  void _showPrintPreview() {
    if (_cart.isEmpty) {
      _showMsg('Add products before previewing the bill.');
      return;
    }
    final name = _customerNameCtrl.text.trim().isEmpty
        ? (_selectedClient?.name ?? 'Walk-in Customer')
        : _customerNameCtrl.text.trim();
    final phone = _customerPhoneCtrl.text.trim();
    final location = _customerLocationCtrl.text.trim();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Bill Preview • ${widget.appState.nextInvoiceNumber}'),
        content: SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Employee: $_employeeName'),
              Text('Customer: $name ($_gender)'),
              if (phone.isNotEmpty) Text('Mobile: $phone'),
              if (location.isNotEmpty) Text('Location: $location'),
              const SizedBox(height: 8),
              const Divider(),
              ..._cart.map(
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
                      Text(formatCurrency(line.subtotal)),
                    ],
                  ),
                ),
              ),
              const Divider(),
              _summaryRow('Subtotal', formatCurrency(_subtotal)),
              if (_discountAmount > 0)
                _summaryRow(
                  'Discount (${_discountPercent.toStringAsFixed(0)}%)',
                  '- ${formatCurrency(_discountAmount)}',
                ),
              _summaryRow('Tax (GST 18%)', formatCurrency(_taxAmount)),
              _summaryRow('Net Payable', formatCurrency(_netPayable)),
              const SizedBox(height: 4),
              _summaryRow('Final Amount', formatCurrency(_finalAmount),
                  bold: true),
              if (_givenAmount > 0) ...[
                _summaryRow('Given Amount', formatCurrency(_givenAmount)),
                _summaryRow('Change', formatCurrency(_changeAmount)),
              ],
            ],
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

  void _proceedToPayment() {
    if (_cart.isEmpty) {
      _showMsg('Add at least one product to proceed.');
      return;
    }
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Complete Payment • ${formatCurrency(_finalAmount)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: ['Cash', 'UPI', 'Card', 'Bank Transfer']
                      .map(
                        (mode) => ChoiceChip(
                          label: Text(mode),
                          selected: _paymentMethod == mode,
                          onSelected: (_) {
                            setSheetState(() => _paymentMethod = mode);
                            setState(() => _paymentMethod = mode);
                          },
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _finalizeInvoice();
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('CONFIRM & GENERATE BILL'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Client _resolveBillClient() {
    final name = _customerNameCtrl.text.trim();
    final phone = _customerPhoneCtrl.text.trim();
    final location = _customerLocationCtrl.text.trim();

    if (name.isEmpty) {
      return _selectedClient ?? widget.appState.clients.first;
    }

    final existing = widget.appState.clients.where(
      (c) => c.name.toLowerCase() == name.toLowerCase(),
    );
    if (existing.isNotEmpty) {
      final updated = existing.first.copyWith(
        phone: phone.isNotEmpty ? phone : existing.first.phone,
        address: location.isNotEmpty ? location : existing.first.address,
      );
      widget.appState.updateClient(updated);
      return updated;
    }

    widget.appState.addClient(
      name: name,
      phone: phone.isEmpty ? 'N/A' : phone,
      address: location,
    );
    return widget.appState.clients.first;
  }

  void _finalizeInvoice() {
    final client = _resolveBillClient();
    final invoice = widget.appState.createInvoice(
      client: client,
      items: List.from(_cart),
      discount: _discountAmount,
      paymentMethod: _paymentMethod,
    );

    setState(() {
      _cart.clear();
      _bills[_activeBillIndex].discountPct = '0';
      _bills[_activeBillIndex].givenAmount = '';
      _bills[_activeBillIndex].finalAmountOverride = null;
      _syncSummaryFields();
    });

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: AppTheme.successGreen),
            const SizedBox(width: 8),
            Text('Bill ${invoice.invoiceNumber} Saved'),
          ],
        ),
        content: Text(
          'Employee: $_employeeName\n'
          'Customer: ${invoice.client.name}\n'
          'Payment: ${invoice.paymentMethod}\n'
          'Final Amount: ${formatCurrency(invoice.grandTotal)}',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('DONE'),
          ),
        ],
      ),
    );
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppTheme.paperBackground,
          appBar: AppBar(
            backgroundColor: AppTheme.primaryNavy,
            titleSpacing: 0,
            title: Row(
              children: [
                const Icon(Icons.checkroom_rounded,
                    color: Colors.white, size: 24),
                const SizedBox(width: 8),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'VendhanGarms',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Dress Shop Billing',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFFCBD5E1),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.storefront_rounded,
                          size: 14, color: Colors.white),
                      SizedBox(width: 5),
                      Text(
                        'Main Store ⌄',
                        style: TextStyle(fontSize: 11, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              _buildNewBillBannerCard(),
              const SizedBox(height: 10),
              _buildBillTabsRow(),
              const SizedBox(height: 12),
              _buildCustomerDetailsCard(),
              const SizedBox(height: 12),
              _buildStockIdLookupCard(),
              const SizedBox(height: 14),
              _buildBillingItemsCard(),
              const SizedBox(height: 14),
              _buildTotalsCard(),
              const SizedBox(height: 12),
              _buildPaymentModeCard(),
              const SizedBox(height: 14),
              _buildActionButtons(),
            ],
          ),
          bottomNavigationBar: VendhanBottomNavBar(
            appState: widget.appState,
            activeIndex: -1,
          ),
        );
      },
    );
  }

  Widget _buildNewBillBannerCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppTheme.vibrantBlue,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_cart_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Customer Invoice',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'Add products and generate bill',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF4FF),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: Text(
                    'Bill # : ${widget.appState.nextInvoiceNumber}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: widget.appState.employees
                            .any((e) => e.name == _employeeName)
                        ? _employeeName
                        : (widget.appState.employees.isNotEmpty
                            ? widget.appState.employees.first.name
                            : _employeeName),
                    isDense: true,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textMuted,
                    ),
                    items: widget.appState.employees
                        .map(
                          (emp) => DropdownMenuItem(
                            value: emp.name,
                            child: Text('Emp: ${emp.name}'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _employeeName = v);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillTabsRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < _bills.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                onTap: () => _switchBill(i),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: i == _activeBillIndex
                        ? AppTheme.primaryNavy
                        : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.borderGray),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _bills[i].label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: i == _activeBillIndex
                              ? Colors.white
                              : AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => _closeBillTab(i),
                        child: Icon(
                          Icons.close,
                          size: 14,
                          color: i == _activeBillIndex
                              ? Colors.white70
                              : AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ElevatedButton.icon(
            onPressed: _addNewBillTab,
            icon: const Icon(Icons.add, size: 15),
            label: const Text('New Bill', style: TextStyle(fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.vibrantBlue,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.person_rounded,
                    size: 18, color: AppTheme.primaryNavy),
                SizedBox(width: 6),
                Text(
                  'Customer Details',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _customerNameCtrl,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline, size: 18),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customerPhoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Mobile Number',
                      prefixIcon: Icon(Icons.phone_outlined, size: 18),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _customerLocationCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Location',
                      prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text(
                  'Gender:',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(width: 10),
                for (final g in const ['Male', 'Female'])
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: InkWell(
                      onTap: () => setState(() => _gender = g),
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _gender == g
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 18,
                            color: _gender == g
                                ? AppTheme.primaryNavy
                                : AppTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            g,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: _gender == g
                                  ? FontWeight.w700
                                  : FontWeight.w500,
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
      ),
    );
  }

  Widget _buildStockIdLookupCard() {
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 1;
    final matched = _matchedStockItem;
    final unitPrice = matched?.sellingPrice ?? 0.0;
    final linePrice = unitPrice * (qty > 0 ? qty : 1);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.qr_code_scanner_rounded,
                    size: 18, color: AppTheme.primaryNavy),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Add Items (Stock ID)',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                const Text(
                  'Replace Item?',
                  style: TextStyle(fontSize: 11.5, color: AppTheme.textMuted),
                ),
                const SizedBox(width: 4),
                SizedBox(
                  height: 26,
                  child: Switch(
                    value: _replaceItem,
                    onChanged: (v) => setState(() => _replaceItem = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _stockNameCtrl,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Stock Name',
                hintText: 'Auto-filled from Stock ID',
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _stockIdCtrl,
                    textCapitalization: TextCapitalization.characters,
                    onChanged: _onStockIdChanged,
                    decoration: const InputDecoration(
                      labelText: 'Stock ID',
                      hintText: 'MEN-SHRT-01',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _qtyCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Qty',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _discountPctCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {
                      _bills[_activeBillIndex].finalAmountOverride = null;
                      _finalAmountCtrl.text = _netPayable.toStringAsFixed(2);
                    }),
                    decoration: const InputDecoration(
                      labelText: 'Disc %',
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: matched != null
                    ? const Color(0xFFEFF5FF)
                    : AppTheme.paperBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: matched != null
                      ? const Color(0xFFBFDBFE)
                      : AppTheme.borderGray,
                ),
              ),
              child: matched == null
                  ? Text(
                      _stockIdCtrl.text.trim().isEmpty
                          ? 'Item Description: Enter Stock ID (e.g. MEN-SHRT-01, WMN-DRS-02)'
                          : 'Item Description: No product found for "${_stockIdCtrl.text.trim()}"',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    )
                  : Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                matched.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${matched.category} • Stock: ${matched.quantity} ${matched.unit} • Unit Price (Qty 1): ${formatCurrency(unitPrice)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              formatCurrency(linePrice),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: AppTheme.primaryNavy,
                              ),
                            ),
                            const SizedBox(height: 4),
                            ElevatedButton(
                              onPressed: _addMatchedStockById,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('+ Add to Bill',
                                  style: TextStyle(fontSize: 11.5)),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentModeCard() {
    const modes = ['Cash', 'UPI', 'Card'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            const Text(
              'Payment Mode:',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Wrap(
                spacing: 6,
                children: modes.map((mode) {
                  final selected = _paymentMethod == mode;
                  return InkWell(
                    onTap: () => setState(() => _paymentMethod = mode),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected
                                ? Icons.check_box_rounded
                                : Icons.check_box_outline_blank_rounded,
                            size: 18,
                            color: selected
                                ? AppTheme.primaryNavy
                                : AppTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            mode,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? AppTheme.primaryNavy
                                  : AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillingItemsCard() {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            color: AppTheme.primaryNavy,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.shopping_bag_rounded,
                    color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Billing Items (${_cart.length})',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (_cart.isNotEmpty)
                  InkWell(
                    onTap: () => setState(() {
                      _cart.clear();
                      _bills[_activeBillIndex].finalAmountOverride = null;
                      _syncSummaryFields();
                    }),
                    child: const Row(
                      children: [
                        Icon(Icons.delete_outline,
                            color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Clear All',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          if (_cart.isEmpty)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No items added to the bill yet.',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _cart.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final line = _cart[index];
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          _assetForCategory(line.stockItem.category),
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${line.stockItem.sku} • ${line.stockItem.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                            InkWell(
                              onTap: () => _editAdjustedPrice(index),
                              child: Text(
                                'Unit: ₹${line.stockItem.sellingPrice.toStringAsFixed(0)} • Adj: ₹${line.unitPrice.toStringAsFixed(0)} (tap to edit)',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.vibrantBlue,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₹${line.subtotal.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _qtyButton(Icons.remove, () => _updateCartQty(index, -1)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text(
                          '${line.quantity}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      _qtyButton(Icons.add, () => _updateCartQty(index, 1)),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => setState(() {
                          _cart.removeAt(index);
                          _bills[_activeBillIndex].finalAmountOverride = null;
                          _syncSummaryFields();
                        }),
                        child: const CircleAvatar(
                          radius: 10,
                          backgroundColor: AppTheme.dangerRed,
                          child:
                              Icon(Icons.close, size: 12, color: Colors.white),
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
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 15, color: AppTheme.primaryNavy),
      ),
    );
  }

  Widget _buildTotalsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF5FF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDBEAFE)),
      ),
      child: Column(
        children: [
          _summaryRow('Subtotal', formatCurrency(_subtotal)),
          const SizedBox(height: 4),
          _summaryRow('Tax (GST 18%)', formatCurrency(_taxAmount)),
          const SizedBox(height: 4),
          _summaryRow('Net Payable', formatCurrency(_netPayable), bold: true),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _discountPctCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {
                    _bills[_activeBillIndex].finalAmountOverride = null;
                    _finalAmountCtrl.text = _netPayable.toStringAsFixed(2);
                  }),
                  decoration: const InputDecoration(
                    labelText: 'Discount %',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _finalAmountCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (v) => setState(() {
                    _bills[_activeBillIndex].finalAmountOverride = v;
                  }),
                  decoration: const InputDecoration(
                    labelText: 'Final Amount (₹)',
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _givenAmountCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Given Amount (₹)',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.borderGray),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Change',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      Text(
                        formatCurrency(_changeAmount),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.successGreen,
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

  Widget _summaryRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 15 : 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            color: bold ? AppTheme.textPrimary : AppTheme.textMuted,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 16 : 13,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _showPrintPreview,
            icon: const Icon(Icons.print_outlined, size: 18),
            label: const Text('Print Bill'),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _proceedToPayment,
            icon: const Icon(Icons.credit_card_rounded, size: 18),
            label: const Text('Proceed to Payment →'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryNavy,
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
        ),
      ],
    );
  }

}
