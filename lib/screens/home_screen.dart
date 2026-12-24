import 'package:flutter/material.dart';
import '../models/billing_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/classic_widgets.dart';
import 'billing_screen.dart';
import 'clients_screen.dart';
import 'customer_bills_screen.dart';
import 'login_screen.dart';
import 'purchase_stock_screen.dart';
import 'stock_screen.dart';
import 'suppliers_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppState appState;

  const HomeScreen({super.key, required this.appState});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<_CategorySpec> _categories = [
    _CategorySpec("Men's Wear", 'assets/images/cat_mens_wear.jpg'),
    _CategorySpec("Women's Wear", 'assets/images/cat_womens_wear.jpg'),
    _CategorySpec('Kids Wear', 'assets/images/cat_kids_wear.jpg'),
    _CategorySpec('Denim', 'assets/images/cat_denim.jpg'),
    _CategorySpec('Jeans', 'assets/images/cat_jeans.jpg'),
    _CategorySpec('Sweatshirts', 'assets/images/cat_sweatshirts.jpg'),
    _CategorySpec('Suits', 'assets/images/cat_suits.jpg'),
    _CategorySpec('Traditional', 'assets/images/cat_traditional.jpg'),
  ];

  void _openScreen(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _logout() {
    widget.appState.logout();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
          builder: (_) => LoginScreen(appState: widget.appState)),
      (route) => false,
    );
  }

  void _showMoreMenu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.add_shopping_cart_rounded,
                    color: AppTheme.primaryNavy),
                title: const Text('Purchase Stock'),
                subtitle: const Text('Record supplier stock inward'),
                onTap: () {
                  Navigator.pop(ctx);
                  _openScreen(PurchaseStockScreen(appState: widget.appState));
                },
              ),
              ListTile(
                leading: const Icon(Icons.people_alt_rounded,
                    color: AppTheme.vibrantBlue),
                title: const Text('Client Name List'),
                subtitle: const Text('Manage customer accounts & GSTIN'),
                onTap: () {
                  Navigator.pop(ctx);
                  _openScreen(ClientsScreen(appState: widget.appState));
                },
              ),
              ListTile(
                leading: const Icon(Icons.inventory_2_rounded,
                    color: AppTheme.successGreen),
                title: const Text('Stock Inventory'),
                subtitle: Text(
                    '${widget.appState.lowStockCount} low/out of stock alerts'),
                onTap: () {
                  Navigator.pop(ctx);
                  _openScreen(StockScreen(appState: widget.appState));
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout_rounded,
                    color: AppTheme.dangerRed),
                title: const Text(
                  'Sign Out',
                  style: TextStyle(color: AppTheme.dangerRed),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _logout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showInvoiceReceipt(Invoice invoice) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Bill No: ${invoice.invoiceNumber}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            Text(
              formatDate(invoice.date),
              style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
            ),
          ],
        ),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Client: ${invoice.client.name}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  'Status: ${invoice.paymentMethod}',
                  style:
                      const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                ...invoice.items.map(
                  (line) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${line.stockItem.name} × ${line.quantity}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        Text(
                          formatCurrency(line.lineTotal),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Grand Total',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    Text(
                      formatCurrency(invoice.grandTotal),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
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
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  String _formatInvoiceTimestamp(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final min = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year} • ${hour.toString().padLeft(2, '0')}:$min $period';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.appState,
      builder: (context, _) {
        final recentInvoices = widget.appState.invoices;
        return Scaffold(
          backgroundColor: AppTheme.paperBackground,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                _buildTopHeader(),
                const SizedBox(height: 16),
                _buildHeroBanner(),
                const SizedBox(height: 16),
                _buildQuickActionRow(),
                const SizedBox(height: 22),
                _buildSectionTitle(
                  title: 'Categories',
                  actionText: 'View All →',
                  onAction: () => _openScreen(
                    StockScreen(appState: widget.appState),
                  ),
                ),
                const SizedBox(height: 12),
                _buildCategoriesGrid(),
                const SizedBox(height: 22),
                _buildSectionTitle(
                  title: 'Recent Billing',
                  actionText: 'View All →',
                  onAction: () => _openScreen(
                    BillingScreen(appState: widget.appState),
                  ),
                ),
                const SizedBox(height: 10),
                if (recentInvoices.isEmpty)
                  const Card(
                    child: ClassicEmptyState(
                      icon: Icons.receipt_long_outlined,
                      message: 'No bills recorded yet.',
                    ),
                  )
                else
                  ...recentInvoices.take(3).map(
                        (inv) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildRecentBillCard(inv),
                        ),
                      ),
              ],
            ),
          ),
          bottomNavigationBar: VendhanBottomNavBar(
            appState: widget.appState,
            activeIndex: 0,
          ),
        );
      },
    );
  }

  Widget _buildTopHeader() {
    return Row(
      children: [
        const Icon(
          Icons.checkroom_rounded,
          size: 36,
          color: AppTheme.primaryNavy,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: const TextSpan(
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                  children: [
                    TextSpan(
                      text: 'Vendhan',
                      style: TextStyle(color: AppTheme.primaryNavy),
                    ),
                    TextSpan(
                      text: 'Garms',
                      style: TextStyle(color: AppTheme.vibrantBlue),
                    ),
                  ],
                ),
              ),
              const Text(
                'Dress Shop Billing',
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '${widget.appState.lowStockCount} item(s) need restocking.',
                    ),
                  ),
                );
              },
              icon: const Icon(
                Icons.notifications_none_rounded,
                size: 26,
                color: AppTheme.textPrimary,
              ),
            ),
            if (widget.appState.lowStockCount > 0)
              Positioned(
                right: 6,
                top: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: const BoxDecoration(
                    color: AppTheme.dangerRed,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${widget.appState.lowStockCount}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 4),
        InkWell(
          onTap: _showMoreMenu,
          borderRadius: BorderRadius.circular(20),
          child: const CircleAvatar(
            radius: 19,
            backgroundColor: Color(0xFFE2E8F0),
            child: Icon(
              Icons.person_rounded,
              color: AppTheme.primaryNavy,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroBanner() {
    return Container(
      constraints: const BoxConstraints(minHeight: 174),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF0A1F5C), Color(0xFF173D91)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryNavy.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/hero_banner.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF0A1F5C).withValues(alpha: 0.96),
                      const Color(0xFF0A1F5C).withValues(alpha: 0.78),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.45, 0.85],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Trendy Fashion',
                    style: TextStyle(
                      color: Color(0xFFBFDBFE),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Better Style',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                  const Text(
                    'Better You',
                    style: TextStyle(
                      color: AppTheme.accentGold,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Shop • Bill • Smile',
                    style: TextStyle(
                      color: Color(0xFFE2E8F0),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () =>
                        _openScreen(BillingScreen(appState: widget.appState)),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Start Billing →',
                        style: TextStyle(
                          color: AppTheme.primaryNavy,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionRow() {
    return Row(
      children: [
        Expanded(
          child: _QuickActionTile(
            title: 'New Bill',
            subtitle: 'Start Sale',
            icon: Icons.shopping_cart_rounded,
            colors: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
            onTap: () => _openScreen(BillingScreen(appState: widget.appState)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionTile(
            title: 'Stock',
            subtitle: '${widget.appState.stockItems.length} Items',
            icon: Icons.inventory_2_rounded,
            colors: const [Color(0xFF10B981), Color(0xFF059669)],
            onTap: () => _openScreen(StockScreen(appState: widget.appState)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionTile(
            title: 'Customer Bill',
            subtitle: 'Bill History',
            icon: Icons.receipt_long_rounded,
            colors: const [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
            onTap: () =>
                _openScreen(CustomerBillsScreen(appState: widget.appState)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickActionTile(
            title: 'Supplier',
            subtitle: 'Vendor List',
            icon: Icons.local_shipping_rounded,
            colors: const [Color(0xFFF97316), Color(0xFFEA580C)],
            onTap: () =>
                _openScreen(SuppliersScreen(appState: widget.appState)),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle({
    required String title,
    required String actionText,
    required VoidCallback onAction,
  }) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppTheme.vibrantBlue,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        InkWell(
          onTap: onAction,
          child: Text(
            actionText,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.vibrantBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.84,
      ),
      itemBuilder: (context, index) {
        final cat = _categories[index];
        return InkWell(
          onTap: () => _openScreen(
            StockScreen(
              appState: widget.appState,
              initialCategory: cat.label,
            ),
          ),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderGray),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        cat.assetPath,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  cat.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentBillCard(Invoice inv) {
    return Card(
      child: InkWell(
        onTap: () => _showInvoiceReceipt(inv),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF4FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.shopping_bag_rounded,
                  color: AppTheme.primaryNavy,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bill No: ${inv.invoiceNumber}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _formatInvoiceTimestamp(inv.date),
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatCurrency(inv.grandTotal),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.successGreen.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle,
                            size: 12, color: AppTheme.successGreen),
                        SizedBox(width: 3),
                        Text(
                          'Paid',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.successGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 9.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySpec {
  final String label;
  final String assetPath;

  const _CategorySpec(this.label, this.assetPath);
}
