import 'package:flutter/foundation.dart';
import '../models/billing_models.dart';

/// Central in-memory state store for StyleMart Dress Shop Billing.
class AppState extends ChangeNotifier {
  String? _loggedInUser;
  int _nextInvoiceSeq = 1003;
  int _nextPurchaseSeq = 5003;

  final List<StockItem> _stockItems = [
    const StockItem(
      id: 'stk-1',
      sku: 'MEN-SHRT-01',
      name: 'Classic Oxford Formal Shirt',
      category: "Men's Wear",
      unit: 'Pcs',
      purchasePrice: 650,
      sellingPrice: 1250,
      quantity: 32,
      minStockLevel: 10,
    ),
    const StockItem(
      id: 'stk-2',
      sku: 'WMN-DRS-02',
      name: 'Floral Midi Party Dress',
      category: "Women's Wear",
      unit: 'Pcs',
      purchasePrice: 950,
      sellingPrice: 1850,
      quantity: 14,
      minStockLevel: 8,
    ),
    const StockItem(
      id: 'stk-3',
      sku: 'KID-TEE-03',
      name: 'Kids Graphic Cotton Tee',
      category: 'Kids Wear',
      unit: 'Pcs',
      purchasePrice: 240,
      sellingPrice: 499,
      quantity: 28,
      minStockLevel: 10,
    ),
    const StockItem(
      id: 'stk-4',
      sku: 'DNM-JKT-04',
      name: 'Washed Indigo Denim Jacket',
      category: 'Denim',
      unit: 'Pcs',
      purchasePrice: 1100,
      sellingPrice: 2150,
      quantity: 7,
      minStockLevel: 10,
    ),
    const StockItem(
      id: 'stk-5',
      sku: 'JNS-SLM-05',
      name: 'Stretch Slim Fit Blue Jeans',
      category: 'Jeans',
      unit: 'Pcs',
      purchasePrice: 780,
      sellingPrice: 1490,
      quantity: 24,
      minStockLevel: 10,
    ),
    const StockItem(
      id: 'stk-6',
      sku: 'SWT-HD-06',
      name: 'Olive Fleece Pullover Hoodie',
      category: 'Sweatshirts',
      unit: 'Pcs',
      purchasePrice: 620,
      sellingPrice: 1190,
      quantity: 18,
      minStockLevel: 8,
    ),
    const StockItem(
      id: 'stk-7',
      sku: 'SUT-NVY-07',
      name: 'Tailored Navy Two-Piece Suit',
      category: 'Suits',
      unit: 'Set',
      purchasePrice: 2800,
      sellingPrice: 4990,
      quantity: 5,
      minStockLevel: 6,
    ),
    const StockItem(
      id: 'stk-8',
      sku: 'TRD-SAR-08',
      name: 'Kanchipuram Silk Festive Saree',
      category: 'Traditional',
      unit: 'Pcs',
      purchasePrice: 2100,
      sellingPrice: 3650,
      quantity: 0,
      minStockLevel: 4,
    ),
  ];

  final List<Client> _clients = [
    const Client(
      id: 'cli-1',
      name: 'Ananya Boutique & Silks',
      phone: '+91 98401 11223',
      email: 'orders@ananyaboutique.in',
      address: '42 Pondy Bazaar, Chennai',
      gstin: '33AABCU9603R1ZM',
    ),
    const Client(
      id: 'cli-2',
      name: 'Karthik Apparel House',
      phone: '+91 94432 55678',
      email: 'billing@karthikapparel.com',
      address: '18 Cross Cut Road, Coimbatore',
      gstin: '33AADFK4421E1Z5',
    ),
    const Client(
      id: 'cli-3',
      name: 'Meenakshi Fashion Point',
      phone: '+91 97890 33445',
      email: 'accounts@meenakshi.in',
      address: '7 West Masi Street, Madurai',
      gstin: '33AAFCB1289L1Z2',
    ),
    const Client(
      id: 'cli-4',
      name: 'Walk-in Retail Customer',
      phone: 'N/A',
      address: 'Counter Sale',
    ),
  ];

  late final List<Invoice> _invoices = [
    Invoice(
      id: 'inv-1001',
      invoiceNumber: '#BIL-1001',
      client: _clients[0],
      items: [
        BillLineItem(
          stockItem: _stockItems[0],
          quantity: 1,
          unitPrice: 1250,
          taxPercent: 0,
        ),
        BillLineItem(
          stockItem: _stockItems[4],
          quantity: 1,
          unitPrice: 1600,
          taxPercent: 0,
        ),
      ],
      discount: 0,
      date: DateTime.now().subtract(const Duration(hours: 2)),
      paymentMethod: 'Paid',
    ),
    Invoice(
      id: 'inv-1002',
      invoiceNumber: '#BIL-1002',
      client: _clients[1],
      items: [
        BillLineItem(stockItem: _stockItems[1], quantity: 2, unitPrice: 1850),
      ],
      discount: 100,
      date: DateTime.now().subtract(const Duration(days: 1)),
      paymentMethod: 'UPI',
    ),
  ];

  final List<PurchaseEntry> _purchases = [
    PurchaseEntry(
      id: 'pur-5001',
      referenceNo: 'PO-5001',
      supplierName: 'Raymond Textile Mills',
      itemId: 'stk-1',
      itemName: 'Classic Oxford Formal Shirt',
      quantity: 25,
      unitCost: 650,
      date: DateTime.now().subtract(const Duration(days: 2)),
    ),
    PurchaseEntry(
      id: 'pur-5002',
      referenceNo: 'PO-5002',
      supplierName: 'Surat Silk House',
      itemId: 'stk-2',
      itemName: 'Floral Midi Party Dress',
      quantity: 12,
      unitCost: 950,
      date: DateTime.now().subtract(const Duration(days: 4)),
    ),
  ];

  final List<Supplier> _suppliers = [
    const Supplier(
      id: 'sup-1',
      name: 'Raymond Textile Mills',
      shopName: 'Raymond Wholesale Mart',
      phone: '+91 98201 44556',
      address: 'Mumbai, Maharashtra',
      gstin: '27AAACR5055K1Z1',
      category: "Men's Wear & Suits",
    ),
    const Supplier(
      id: 'sup-2',
      name: 'Surat Silk House',
      shopName: 'Surat Zari Emporium',
      phone: '+91 98980 77889',
      address: 'Ring Road, Surat',
      gstin: '24AABCS1429B1Z4',
      category: "Women's Wear & Traditional",
    ),
    const Supplier(
      id: 'sup-3',
      name: 'Tiruppur Knitwear Exports',
      shopName: 'Tiruppur Apparel Hub',
      phone: '+91 94421 33221',
      address: 'Avinashi Road, Tiruppur',
      gstin: '33AAACT4912D1Z9',
      category: 'Kids Wear & Sweatshirts',
    ),
  ];

  final List<BatchRecord> _batches = [
    BatchRecord(
      id: 'bat-1',
      batchNo: 'BCH-2026-01',
      stockSku: 'MEN-SHRT-01',
      itemName: 'Classic Oxford Formal Shirt',
      supplierName: 'Raymond Textile Mills',
      quantity: 32,
      unitCost: 650,
      receivedDate: DateTime.now().subtract(const Duration(days: 5)),
    ),
    BatchRecord(
      id: 'bat-2',
      batchNo: 'BCH-2026-02',
      stockSku: 'WMN-DRS-02',
      itemName: 'Floral Midi Party Dress',
      supplierName: 'Surat Silk House',
      quantity: 14,
      unitCost: 950,
      receivedDate: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  final List<Employee> _employees = [
    const Employee(
      id: 'emp-1',
      name: 'Vendhan',
      role: 'Store Manager',
      phone: '+91 98400 10001',
      shift: 'Full Day',
    ),
    const Employee(
      id: 'emp-2',
      name: 'Karthik',
      role: 'Billing Cashier',
      phone: '+91 98400 10002',
      shift: 'Morning',
    ),
    const Employee(
      id: 'emp-3',
      name: 'Priya',
      role: 'Sales Executive',
      phone: '+91 98400 10003',
      shift: 'Evening',
    ),
  ];

  String? get loggedInUser => _loggedInUser;
  String get nextInvoiceNumber => '#BIL-$_nextInvoiceSeq';
  List<StockItem> get stockItems => List.unmodifiable(_stockItems);
  List<Client> get clients => List.unmodifiable(_clients);
  List<Invoice> get invoices => List.unmodifiable(_invoices);
  List<PurchaseEntry> get purchases => List.unmodifiable(_purchases);
  List<Supplier> get suppliers => List.unmodifiable(_suppliers);
  List<BatchRecord> get batches => List.unmodifiable(_batches);
  List<Employee> get employees => List.unmodifiable(_employees);

  double get todaySales {
    final now = DateTime.now();
    return _invoices
        .where((inv) =>
            inv.date.year == now.year &&
            inv.date.month == now.month &&
            inv.date.day == now.day)
        .fold(0.0, (sum, inv) => sum + inv.grandTotal);
  }

  int get lowStockCount =>
      _stockItems.where((item) => item.isLowStock || item.isOutOfStock).length;

  double get totalInventoryValue => _stockItems.fold(
      0.0, (sum, item) => sum + (item.purchasePrice * item.quantity));

  bool login(String username, String password) {
    if (username.trim().isEmpty || password.trim().isEmpty) return false;
    _loggedInUser = username.trim();
    notifyListeners();
    return true;
  }

  void logout() {
    _loggedInUser = null;
    notifyListeners();
  }

  void addStockItem({
    required String sku,
    required String name,
    required String category,
    required String unit,
    required double purchasePrice,
    required double sellingPrice,
    required int quantity,
    int minStockLevel = 10,
  }) {
    final item = StockItem(
      id: 'stk-${DateTime.now().microsecondsSinceEpoch}',
      sku: sku.trim(),
      name: name.trim(),
      category: category.trim(),
      unit: unit.trim(),
      purchasePrice: purchasePrice,
      sellingPrice: sellingPrice,
      quantity: quantity,
      minStockLevel: minStockLevel,
    );
    _stockItems.insert(0, item);
    notifyListeners();
  }

  void updateStockItem(StockItem updated) {
    final index = _stockItems.indexWhere((e) => e.id == updated.id);
    if (index == -1) return;
    _stockItems[index] = updated;
    notifyListeners();
  }

  void addClient({
    required String name,
    required String phone,
    String email = '',
    String address = '',
    String gstin = '',
  }) {
    final client = Client(
      id: 'cli-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
      address: address.trim(),
      gstin: gstin.trim(),
    );
    _clients.insert(0, client);
    notifyListeners();
  }

  void updateClient(Client updated) {
    final index = _clients.indexWhere((e) => e.id == updated.id);
    if (index == -1) return;
    _clients[index] = updated;
    notifyListeners();
  }

  /// Creates an invoice and deducts billed quantities from stock.
  Invoice createInvoice({
    required Client client,
    required List<BillLineItem> items,
    double discount = 0,
    String paymentMethod = 'Cash',
  }) {
    for (final line in items) {
      final idx = _stockItems.indexWhere((s) => s.id == line.stockItem.id);
      if (idx != -1) {
        final current = _stockItems[idx];
        final remaining = (current.quantity - line.quantity).clamp(0, 999999);
        _stockItems[idx] = current.copyWith(quantity: remaining);
      }
    }

    final invoice = Invoice(
      id: 'inv-${DateTime.now().microsecondsSinceEpoch}',
      invoiceNumber: '#BIL-${_nextInvoiceSeq++}',
      client: client,
      items: List.unmodifiable(items),
      discount: discount,
      date: DateTime.now(),
      paymentMethod: paymentMethod,
    );
    _invoices.insert(0, invoice);
    notifyListeners();
    return invoice;
  }

  /// Records a stock purchase from a supplier and increments inventory.
  PurchaseEntry recordPurchase({
    required StockItem stockItem,
    required String supplierName,
    required int quantity,
    required double unitCost,
    String? referenceNo,
  }) {
    final idx = _stockItems.indexWhere((s) => s.id == stockItem.id);
    if (idx != -1) {
      final current = _stockItems[idx];
      _stockItems[idx] = current.copyWith(
        quantity: current.quantity + quantity,
        purchasePrice: unitCost,
      );
    }

    final ref = (referenceNo != null && referenceNo.trim().isNotEmpty)
        ? referenceNo.trim()
        : 'PO-${_nextPurchaseSeq++}';

    final entry = PurchaseEntry(
      id: 'pur-${DateTime.now().microsecondsSinceEpoch}',
      referenceNo: ref,
      supplierName: supplierName.trim(),
      itemId: stockItem.id,
      itemName: stockItem.name,
      quantity: quantity,
      unitCost: unitCost,
      date: DateTime.now(),
    );
    _purchases.insert(0, entry);
    notifyListeners();
    return entry;
  }

  double totalBilledForClient(String clientId) {
    return _invoices
        .where((inv) => inv.client.id == clientId)
        .fold(0.0, (sum, inv) => sum + inv.grandTotal);
  }

  void addSupplier({
    required String name,
    String shopName = '',
    required String phone,
    String address = '',
    String gstin = '',
    String category = 'Apparel',
    Uint8List? visitingCardBytes,
  }) {
    _suppliers.insert(
      0,
      Supplier(
        id: 'sup-${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        shopName: shopName.trim(),
        phone: phone.trim(),
        address: address.trim(),
        gstin: gstin.trim(),
        category: category.trim(),
        visitingCardBytes: visitingCardBytes,
      ),
    );
    notifyListeners();
  }

  void updateSupplier(Supplier updated) {
    final idx = _suppliers.indexWhere((s) => s.id == updated.id);
    if (idx == -1) return;
    _suppliers[idx] = updated;
    notifyListeners();
  }

  void addBatch({
    required String batchNo,
    required StockItem stockItem,
    required String supplierName,
    required int quantity,
    required double unitCost,
  }) {
    _batches.insert(
      0,
      BatchRecord(
        id: 'bat-${DateTime.now().microsecondsSinceEpoch}',
        batchNo: batchNo.trim(),
        stockSku: stockItem.sku,
        itemName: stockItem.name,
        supplierName: supplierName.trim(),
        quantity: quantity,
        unitCost: unitCost,
        receivedDate: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void addEmployee({
    required String name,
    required String role,
    required String phone,
    String shift = 'Morning',
  }) {
    _employees.insert(
      0,
      Employee(
        id: 'emp-${DateTime.now().microsecondsSinceEpoch}',
        name: name.trim(),
        role: role.trim(),
        phone: phone.trim(),
        shift: shift.trim(),
      ),
    );
    notifyListeners();
  }

  void updateEmployee(Employee updated) {
    final idx = _employees.indexWhere((e) => e.id == updated.id);
    if (idx == -1) return;
    _employees[idx] = updated;
    notifyListeners();
  }
}
