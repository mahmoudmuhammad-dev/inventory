import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';

// ─── Product Details ─────────────────────────────────────────────
class ProductDetailsScreen extends StatelessWidget {
  final String productId;
  const ProductDetailsScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);
    final product = state.products.firstWhere(
      (p) => p.id == productId,
      orElse: () => state.products.first,
    );

    Color statusColor;
    String statusLabel;
    switch (product.stockStatus) {
      case StockStatus.lowStock:
        statusColor = AppColors.warning;
        statusLabel = loc.translate('lowStockAlert');
        break;
      case StockStatus.outOfStock:
        statusColor = AppColors.error;
        statusLabel = loc.translate('outOfStock');
        break;
      default:
        statusColor = AppColors.success;
        statusLabel = loc.translate('inStock');
    }

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(loc.translate('productDetails')),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/product-edit/$productId'),
            ),
            if (state.isAdmin)
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                onPressed: () => _confirmDelete(context, state, loc),
              ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image placeholder
              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Stack(
                  children: [
                    const Center(child: Icon(Icons.image_outlined,
                      size: 60, color: AppColors.textHint)),
                    Positioned(
                      top: 12, left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_outlined, color: statusColor, size: 14),
                            const SizedBox(width: 4),
                            Text(statusLabel, style: TextStyle(
                              color: statusColor, fontSize: 11, fontFamily: 'Cairo')),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
              Text('${product.category} • ID: ${product.sku}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textHint)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => context.push('/product-history/$productId'),
                icon: const Icon(Icons.history),
                label: Text(loc.translate('viewHistory')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryLight,
                ),
              ),
              if (product.description != null && product.description!.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(loc.translate('description'),
                  style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(product.description!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary)),
              ],
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: _infoBox(context,
                  loc.translate('sellingPrice'),
                  '\$${product.sellingPrice.toStringAsFixed(2)}',
                  AppColors.success)),
                const SizedBox(width: 12),
                Expanded(child: _infoBox(context,
                  loc.translate('costPrice'),
                  '\$${product.costPrice.toStringAsFixed(2)}',
                  AppColors.warning)),
              ]),
              const SizedBox(height: 12),
              _infoBox(context, loc.translate('skuBarcode'), product.sku, AppColors.primary),
              const SizedBox(height: 12),
              _infoBox(context, loc.translate('currentQuantity'),
                product.quantity.toString(), AppColors.accent),
              const SizedBox(height: 28),
              Row(children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => context.push('/restock/$productId'),
                    child: Text(loc.translate('restock')),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => context.push('/product-edit/$productId'),
                    child: Text(loc.translate('editProduct')),
                  ),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBox(BuildContext ctx, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(
            fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary)),
          Text(value, style: TextStyle(
            fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppState state, AppLocalizations loc) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(loc.translate('delete')),
        content: Text(loc.translate('confirmDelete')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: Text(loc.translate('cancel'))),
          TextButton(
            onPressed: () {
              state.deleteProduct(productId);
              Navigator.pop(context);
              context.go('/inventory');
            },
            child: Text(loc.translate('delete'),
              style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

// ─── Add / Edit Product ───────────────────────────────────────────
class AddEditProductScreen extends StatefulWidget {
  final String? productId;
  const AddEditProductScreen({super.key, this.productId});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _nameCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _countryCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _detailsCtrl = TextEditingController();
  String? _selectedCategory;
  bool _isEdit = false;
  Product? _product;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.productId != null && !_isEdit) {
      final state = context.read<AppState>();
      _product = state.products.firstWhere((p) => p.id == widget.productId!);
      _nameCtrl.text = _product!.name;
      _modelCtrl.text = _product!.model ?? '';
      _countryCtrl.text = _product!.country ?? '';
      _costCtrl.text = _product!.costPrice.toString();
      _priceCtrl.text = _product!.sellingPrice.toString();
      _detailsCtrl.text = _product!.description ?? '';
      _selectedCategory = _product!.category;
      _isEdit = true;
    }
  }

  void _save() {
    final state = context.read<AppState>();
    final loc = AppLocalizations.of(context);
    if (widget.productId != null) {
      state.updateProduct(_product!.copyWith(
        name: _nameCtrl.text,
        model: _modelCtrl.text,
        country: _countryCtrl.text,
        category: _selectedCategory ?? _product!.category,
        costPrice: double.tryParse(_costCtrl.text) ?? _product!.costPrice,
        sellingPrice: double.tryParse(_priceCtrl.text) ?? _product!.sellingPrice,
        description: _detailsCtrl.text,
      ));
    } else {
      state.addProduct(Product(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameCtrl.text,
        sku: 'SKU-${DateTime.now().millisecondsSinceEpoch % 10000}',
        model: _modelCtrl.text,
        country: _countryCtrl.text,
        category: _selectedCategory ?? 'General',
        costPrice: double.tryParse(_costCtrl.text) ?? 0,
        sellingPrice: double.tryParse(_priceCtrl.text) ?? 0,
        quantity: 0,
        description: _detailsCtrl.text,
      ));
    }
    context.go('/success?msg=product_saved');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);
    final isEdit = widget.productId != null;

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEdit ? loc.translate('editProduct') : loc.translate('addProduct')),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo upload
              Container(
                width: double.infinity,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.textHint, style: BorderStyle.none),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined,
                      color: AppColors.textHint, size: 36),
                    const SizedBox(height: 8),
                    Text(loc.translate('uploadPhoto'),
                      style: const TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary)),
                    Text(loc.translate('tapToAddImage'),
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.textHint)),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _field(loc.translate('productName'), _nameCtrl,
                hint: 'e.g. Brake Pads'),
              _field(loc.translate('model'), _modelCtrl, hint: 'e.g. RX5 PLUS'),
              _field(loc.translate('country'), _countryCtrl, hint: 'e.g. Korean'),
              const SizedBox(height: 4),
              Text(loc.translate('category'), style: _labelStyle()),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.category_outlined, color: AppColors.textSecondary),
                ),
                hint: Text(loc.translate('selectCategory')),
                items: state.categories.map((c) => DropdownMenuItem(
                  value: c.name, child: Text(c.name))).toList(),
                onChanged: (v) => setState(() => _selectedCategory = v),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _numField(loc.translate('initialCost'), _costCtrl)),
                const SizedBox(width: 12),
                Expanded(child: _numField(loc.translate('sellingPrice'), _priceCtrl)),
              ]),
              _field(loc.translate('details'), _detailsCtrl,
                hint: loc.translate('addDescription'), maxLines: 4),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: _save,
                icon: Icon(isEdit ? Icons.save_outlined : Icons.check_circle_outline),
                label: Text(isEdit ? loc.translate('saveChanges') : loc.translate('createProduct2')),
              ),
              if (isEdit && state.isAdmin) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    state.deleteProduct(widget.productId!);
                    context.go('/inventory');
                  },
                  icon: const Icon(Icons.delete_outline, color: AppColors.error),
                  label: Text(loc.translate('deleteProduct'),
                    style: const TextStyle(color: AppColors.error)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl,
      {String? hint, int maxLines = 1}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: _labelStyle()),
          const SizedBox(height: 8),
          TextFormField(
            controller: ctrl,
            maxLines: maxLines,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: maxLines == 1
                  ? const Icon(Icons.label_outline, color: AppColors.textSecondary)
                  : null,
            ),
          ),
        ],
      ),
    );

  Widget _numField(String label, TextEditingController ctrl) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: _labelStyle()),
      const SizedBox(height: 8),
      TextFormField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          prefixText: '\$ ',
          hintText: '0.00',
        ),
      ),
    ],
  );

  TextStyle _labelStyle() => const TextStyle(
    fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary);

  @override
  void dispose() {
    _nameCtrl.dispose(); _modelCtrl.dispose(); _countryCtrl.dispose();
    _costCtrl.dispose(); _priceCtrl.dispose(); _detailsCtrl.dispose();
    super.dispose();
  }
}

// ─── Restock Screen ───────────────────────────────────────────────
class RestockScreen extends StatefulWidget {
  final String productId;
  const RestockScreen({super.key, required this.productId});
  @override
  State<RestockScreen> createState() => _RestockScreenState();
}

class _RestockScreenState extends State<RestockScreen> {
  int _qty = 50;
  final _costCtrl = TextEditingController(text: '42.50');

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);
    final product = state.products.firstWhere((p) => p.id == widget.productId);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('restockItem'))),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Product info
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.divider.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.divider, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.inventory_2_outlined, color: AppColors.textHint),
                  ),
                  const SizedBox(width: 12),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(product.name, style: Theme.of(context).textTheme.titleSmall),
                    Text('Stock: ${product.quantity} units',
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.textSecondary)),
                  ]),
                ]),
              ),
              const SizedBox(height: 24),
              Text(loc.translate('quantityAdded'), style: _sectionLabel()),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _qtyBtn(Icons.remove, () => setState(() { if (_qty > 1) _qty--; })),
                  const SizedBox(width: 24),
                  Text('$_qty', style: const TextStyle(
                    fontFamily: 'Cairo', fontSize: 32, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 24),
                  _qtyBtn(Icons.add, () => setState(() => _qty++)),
                ],
              ),
              const SizedBox(height: 24),
              Align(alignment: Alignment.centerLeft,
                child: Text(loc.translate('costPerUnit'), style: _sectionLabel())),
              const SizedBox(height: 8),
              TextFormField(
                controller: _costCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(prefixText: '\$ '),
              ),
              const SizedBox(height: 24),
              // Supplier + date
              Row(children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc.translate('supplier'), style: _sectionLabel()),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: context.read<AppState>().suppliers.first.name,
                      items: context.read<AppState>().suppliers.map((s) =>
                        DropdownMenuItem(value: s.name, child: Text(s.name, overflow: TextOverflow.ellipsis))).toList(),
                      onChanged: (_) {},
                    ),
                  ],
                )),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc.translate('date'), style: _sectionLabel()),
                    const SizedBox(height: 8),
                    TextFormField(
                      readOnly: true,
                      decoration: const InputDecoration(hintText: 'Today'),
                    ),
                  ],
                )),
              ]),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12)),
                child: Column(children: [
                  _summaryRow(loc.translate('newStockCount'),
                    '${product.quantity + _qty}', context),
                  const SizedBox(height: 8),
                  _summaryRow(loc.translate('totalInvestment'),
                    '\$${(_qty * (double.tryParse(_costCtrl.text) ?? 0)).toStringAsFixed(2)}',
                    context, isBold: true),
                ]),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  state.restockProduct(widget.productId, _qty);
                  context.go('/success?msg=restock_done');
                },
                child: Text(loc.translate('confirmRestock')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 44, height: 44,
      decoration: BoxDecoration(
        color: AppColors.divider, borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: AppColors.primary),
    ),
  );

  Widget _summaryRow(String label, String value, BuildContext ctx,
      {bool isBold = false}) =>
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: Theme.of(ctx).textTheme.bodyMedium),
      Text(value, style: TextStyle(
        fontFamily: 'Cairo',
        fontSize: isBold ? 16 : 14,
        fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
        color: AppColors.success)),
    ]);

  TextStyle _sectionLabel() => const TextStyle(
    fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary);

  @override
  void dispose() {
    _costCtrl.dispose();
    super.dispose();
  }
}

// ─── Product History ─────────────────────────────────────────────
class ProductHistoryScreen extends StatelessWidget {
  final String productId;
  const ProductHistoryScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);
    final product = state.products.firstWhere((p) => p.id == productId);
    final logs = state.activityLogs;

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Row(children: [
            const Icon(Icons.inventory_2_outlined, size: 18),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.name, style: const TextStyle(fontSize: 16, fontFamily: 'Cairo')),
              Text(loc.translate('history'),
                style: const TextStyle(fontSize: 11, fontFamily: 'Cairo', color: Colors.white70)),
            ]),
          ]),
        ),
        body: Column(
          children: [
            // Stats row
            Container(
              color: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statChip(context, Icons.show_chart, loc.translate('totalSold'), '142'),
                  _statChip(context, Icons.attach_money, loc.translate('avgPrice'), '\$35'),
                  _statChip(context, Icons.calendar_today, loc.translate('restockDate'), 'Dec'),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(loc.translate('recentActivity'),
                    style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _HistoryEntry(
                    isOut: true,
                    label: loc.translate('saleCompleted'),
                    qty: '-2 Units',
                    detail: 'Sold @ \$35.00/unit',
                    profit: 'Profit: \$30.00',
                    by: 'Sarah',
                    date: 'Dec 21, 2:30 PM',
                  ),
                  _HistoryEntry(
                    isOut: false,
                    label: loc.translate('restockReceived'),
                    qty: '+50 Units',
                    detail: 'Bought @ \$20.00/unit\nTotal Cost: \$1,000',
                    by: 'Ahmed',
                    date: 'Dec 20, 10:00 AM',
                  ),
                  _HistoryEntry(
                    isOut: true,
                    label: loc.translate('saleCompleted'),
                    qty: '-12 Units',
                    detail: 'Sold @ \$35.00/unit',
                    profit: 'Profit: \$180.00',
                    by: 'Mike',
                    date: 'Dec 19, 4:15 PM',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statChip(BuildContext ctx, IconData icon, String label, String value) =>
    Column(children: [
      Icon(icon, color: Colors.white70, size: 18),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(
        color: Colors.white, fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700)),
      Text(label, style: const TextStyle(
        color: Colors.white54, fontFamily: 'Cairo', fontSize: 10)),
    ]);
}

class _HistoryEntry extends StatelessWidget {
  final bool isOut;
  final String label;
  final String qty;
  final String detail;
  final String? profit;
  final String by;
  final String date;

  const _HistoryEntry({
    required this.isOut,
    required this.label,
    required this.qty,
    required this.detail,
    this.profit,
    required this.by,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final color = isOut ? AppColors.error : AppColors.success;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Icon(isOut ? Icons.trending_down : Icons.trending_up,
                  color: color, size: 18),
                const SizedBox(width: 8),
                Text(label, style: Theme.of(context).textTheme.titleSmall),
              ]),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6)),
                child: Text(isOut ? 'OUT' : 'IN',
                  style: TextStyle(color: color, fontSize: 10, fontFamily: 'Cairo',
                    fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(qty, style: TextStyle(
            color: color, fontFamily: 'Cairo', fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(detail, style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.textSecondary)),
          if (profit != null)
            Text(profit!, style: const TextStyle(
              color: AppColors.success, fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('$date • Added by $by',
            style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: AppColors.textHint)),
        ],
      ),
    );
  }
}
