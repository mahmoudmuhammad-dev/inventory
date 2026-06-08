import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final state    = context.watch<AppState>();
    final loc      = AppLocalizations.of(context);
    final filtered = state.products
        .where((p) =>
            p.name.toLowerCase().contains(_search.toLowerCase()) ||
            p.sku.toLowerCase().contains(_search.toLowerCase()))
        .toList();

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF8EE),
        // ── AppBar ──
        appBar: AppBar(
          backgroundColor: const Color(0xFF2C1507),
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(0))),
          title: const Text('Inventory', style: TextStyle(
            fontFamily: 'Cairo', fontSize: 18,
            fontWeight: FontWeight.w700, color: Colors.white)),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.tune, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),

        // ── FAB ──
        floatingActionButton: FloatingActionButton(
          backgroundColor: const Color(0xFF2C1507),
          shape: const CircleBorder(),
          onPressed: () => context.push('/product-add'),
          child: const Icon(Icons.add, color: Colors.white),
        ),

        body: Column(children: [
          // Search bar
          Container(
            color: const Color(0xFF2C1507),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextFormField(
              onChanged: (v) => setState(() => _search = v),
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 14),
              decoration: InputDecoration(
                hintText: loc.translate('searchProducts'),
                filled: true,
                fillColor: Colors.white.withOpacity(0.12),
                hintStyle: const TextStyle(color: Colors.white54,
                  fontFamily: 'Cairo', fontSize: 13),
                prefixIcon: const Icon(Icons.search, color: Colors.white54),
                suffixIcon: const Icon(Icons.tune, color: Colors.white54),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
              ),
            ),
          ),

          // Grid
          Expanded(
            child: filtered.isEmpty
              ? Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inventory_2_outlined,
                      size: 64, color: AppColors.textHint),
                    const SizedBox(height: 12),
                    Text('No products found', style: TextStyle(
                      fontFamily: 'Cairo', color: AppColors.textHint)),
                  ]))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12, mainAxisSpacing: 12,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (_, i) => _ProductCard(product: filtered[i]),
                ),
          ),
        ]),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final loc   = AppLocalizations.of(context);

    Color statusColor;
    String statusLabel;
    switch (product.stockStatus) {
      case StockStatus.lowStock:
        statusColor = AppColors.warning;
        statusLabel = 'LOW STOCK (${product.quantity})';
        break;
      case StockStatus.outOfStock:
        statusColor = AppColors.error;
        statusLabel = 'OUT OF STOCK';
        break;
      default:
        statusColor = AppColors.success;
        statusLabel = '${product.quantity} IN STOCK';
    }

    return GestureDetector(
      onTap: () => context.push('/product/${product.id}'),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8D5B7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Stack(children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16)),
                child: Container(
                  height: 110, width: double.infinity,
                  color: const Color(0xFFF0E6D3),
                  child: const Center(child: Icon(
                    Icons.inventory_2_outlined,
                    color: Color(0xFFB08060), size: 44)),
                ),
              ),
              // Edit icon
              Positioned(top: 8, right: 8,
                child: GestureDetector(
                  onTap: () => context.push('/product-edit/${product.id}'),
                  child: Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [BoxShadow(
                        color: Colors.black12, blurRadius: 4)]),
                    child: const Icon(Icons.edit_outlined,
                      size: 14, color: Color(0xFF5C3D1E))),
                )),
            ]),

            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'Cairo',
                      fontSize: 13, fontWeight: FontWeight.w700)),
                  Text('SKU: ${product.sku}',
                    style: const TextStyle(fontFamily: 'Cairo',
                      fontSize: 10, color: AppColors.textHint)),
                  if (product.supplier.isNotEmpty)
                    Row(children: [
                      const Icon(Icons.local_shipping_outlined,
                        size: 10, color: AppColors.textHint),
                      const SizedBox(width: 3),
                      Text(product.supplier, style: const TextStyle(
                        fontFamily: 'Cairo', fontSize: 10,
                        color: AppColors.textHint)),
                    ]),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('\$ ${product.sellingPrice.toStringAsFixed(2)}',
                        style: const TextStyle(fontFamily: 'Cairo',
                          fontSize: 14, fontWeight: FontWeight.w700,
                          color: Color(0xFF2C1507))),
                      GestureDetector(
                        onTap: () => state.addToCart(product),
                        child: Container(
                          width: 26, height: 26,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2C1507),
                            borderRadius: BorderRadius.circular(7)),
                          child: const Icon(Icons.add,
                            color: Colors.white, size: 16)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Status chip
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      if (product.stockStatus != StockStatus.inStock)
                        Icon(Icons.warning_amber_outlined,
                          size: 10, color: statusColor),
                      if (product.stockStatus != StockStatus.inStock)
                        const SizedBox(width: 3),
                      Text(statusLabel, style: TextStyle(
                        color: statusColor, fontSize: 9,
                        fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
