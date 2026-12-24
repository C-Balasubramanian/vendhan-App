import 'dart:typed_data';

// Domain models for the billing, inventory, client, and purchase modules.

class StockItem {
  final String id;
  final String sku;
  final String name;
  final String category;
  final String unit;
  final double purchasePrice;
  final double sellingPrice;
  final int quantity;
  final int minStockLevel;

  const StockItem({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.unit,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.quantity,
    this.minStockLevel = 10,
  });

  bool get isOutOfStock => quantity <= 0;
  bool get isLowStock => quantity > 0 && quantity <= minStockLevel;

  StockItem copyWith({
    String? sku,
    String? name,
    String? category,
    String? unit,
    double? purchasePrice,
    double? sellingPrice,
    int? quantity,
    int? minStockLevel,
  }) {
    return StockItem(
      id: id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      quantity: quantity ?? this.quantity,
      minStockLevel: minStockLevel ?? this.minStockLevel,
    );
  }
}

class Client {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String gstin;

  const Client({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.address = '',
    this.gstin = '',
  });

  Client copyWith({
    String? name,
    String? phone,
    String? email,
    String? address,
    String? gstin,
  }) {
    return Client(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      gstin: gstin ?? this.gstin,
    );
  }
}

class BillLineItem {
  final StockItem stockItem;
  final int quantity;
  final double unitPrice;
  final double taxPercent;

  const BillLineItem({
    required this.stockItem,
    required this.quantity,
    required this.unitPrice,
    this.taxPercent = 18.0,
  });

  double get subtotal => quantity * unitPrice;
  double get taxAmount => subtotal * (taxPercent / 100.0);
  double get lineTotal => subtotal + taxAmount;

  BillLineItem copyWith({
    int? quantity,
    double? unitPrice,
    double? taxPercent,
  }) {
    return BillLineItem(
      stockItem: stockItem,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      taxPercent: taxPercent ?? this.taxPercent,
    );
  }
}

class Invoice {
  final String id;
  final String invoiceNumber;
  final Client client;
  final List<BillLineItem> items;
  final double discount;
  final DateTime date;
  final String paymentMethod;

  const Invoice({
    required this.id,
    required this.invoiceNumber,
    required this.client,
    required this.items,
    this.discount = 0,
    required this.date,
    this.paymentMethod = 'Cash',
  });

  double get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);
  double get totalTax => items.fold(0, (sum, item) => sum + item.taxAmount);
  double get grandTotal => (subtotal + totalTax - discount).clamp(0, double.infinity);
}

class PurchaseEntry {
  final String id;
  final String referenceNo;
  final String supplierName;
  final String itemId;
  final String itemName;
  final int quantity;
  final double unitCost;
  final DateTime date;

  const PurchaseEntry({
    required this.id,
    required this.referenceNo,
    required this.supplierName,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unitCost,
    required this.date,
  });

  double get totalCost => quantity * unitCost;
}

class Supplier {
  final String id;
  final String name;
  final String shopName;
  final String phone;
  final String address;
  final String gstin;
  final String category;
  final Uint8List? visitingCardBytes;

  const Supplier({
    required this.id,
    required this.name,
    this.shopName = '',
    required this.phone,
    this.address = '',
    this.gstin = '',
    this.category = 'Apparel',
    this.visitingCardBytes,
  });

  Supplier copyWith({
    String? name,
    String? shopName,
    String? phone,
    String? address,
    String? gstin,
    String? category,
    Uint8List? visitingCardBytes,
    bool clearVisitingCard = false,
  }) {
    return Supplier(
      id: id,
      name: name ?? this.name,
      shopName: shopName ?? this.shopName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      gstin: gstin ?? this.gstin,
      category: category ?? this.category,
      visitingCardBytes: clearVisitingCard
          ? null
          : (visitingCardBytes ?? this.visitingCardBytes),
    );
  }
}

class BatchRecord {
  final String id;
  final String batchNo;
  final String stockSku;
  final String itemName;
  final String supplierName;
  final int quantity;
  final double unitCost;
  final DateTime receivedDate;

  const BatchRecord({
    required this.id,
    required this.batchNo,
    required this.stockSku,
    required this.itemName,
    required this.supplierName,
    required this.quantity,
    required this.unitCost,
    required this.receivedDate,
  });
}

class Employee {
  final String id;
  final String name;
  final String role;
  final String phone;
  final String shift;
  final bool isActive;

  const Employee({
    required this.id,
    required this.name,
    required this.role,
    required this.phone,
    this.shift = 'Morning',
    this.isActive = true,
  });

  Employee copyWith({
    String? name,
    String? role,
    String? phone,
    String? shift,
    bool? isActive,
  }) {
    return Employee(
      id: id,
      name: name ?? this.name,
      role: role ?? this.role,
      phone: phone ?? this.phone,
      shift: shift ?? this.shift,
      isActive: isActive ?? this.isActive,
    );
  }
}
