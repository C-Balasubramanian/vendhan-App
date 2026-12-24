import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendhan_billing/main.dart';
import 'package:vendhan_billing/models/billing_models.dart';
import 'package:vendhan_billing/screens/billing_screen.dart';
import 'package:vendhan_billing/state/app_state.dart';

void main() {
  test('AppState billing deducts stock and purchase increments stock', () {
    final state = AppState();
    final item = state.stockItems.first;
    final initialQty = item.quantity;
    final client = state.clients.first;

    final invoice = state.createInvoice(
      client: client,
      items: [
        BillLineItem(stockItem: item, quantity: 3, unitPrice: item.sellingPrice),
      ],
      discount: 10,
    );

    expect(invoice.invoiceNumber, '#BIL-1003');
    expect(state.stockItems.firstWhere((s) => s.id == item.id).quantity,
        initialQty - 3);

    state.recordPurchase(
      stockItem: item,
      supplierName: 'Test Supplier',
      quantity: 5,
      unitCost: 200,
    );

    expect(state.stockItems.firstWhere((s) => s.id == item.id).quantity,
        initialQty + 2);
  });

  testWidgets('Splash screen transitions to Login and StyleMart Home screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const VendhanBillingApp());
    expect(find.text('PRESTIGE GARMENTS'), findsOneWidget);
    expect(find.text('Loading...'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login  →'), findsOneWidget);

    await tester.tap(find.text('Login  →'));
    await tester.pumpAndSettle();

    expect(find.text('Dress Shop Billing'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Customer Bill'), findsOneWidget);
    expect(find.text('Supplier'), findsOneWidget);
    expect(find.text('Batch'), findsOneWidget);
    expect(find.text('Employees'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Categories'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Categories'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Recent Billing'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Recent Billing'), findsOneWidget);
  });

  testWidgets('BillingScreen Stock ID lookup shows item description and qty 1 price',
      (WidgetTester tester) async {
    final state = AppState();
    await tester.pumpWidget(
      MaterialApp(home: BillingScreen(appState: state)),
    );

    expect(find.widgetWithText(TextField, 'Full Name'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Mobile Number'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Location'), findsOneWidget);
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('Replace Item?'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Stock Name'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Stock ID'),
      'MEN-SHRT-01',
    );
    await tester.pump();

    expect(find.text('Classic Oxford Formal Shirt'), findsWidgets);
    expect(find.textContaining('Unit Price (Qty 1): ₹1250.00'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Payment Mode:'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.widgetWithText(TextField, 'Final Amount (₹)'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Given Amount (₹)'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('UPI'), findsOneWidget);
    expect(find.text('Card'), findsOneWidget);
  });
}
