import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';

// ─── Cart ────────────────────────────────────────────────────────
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc   = AppLocalizations.of(context);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF8EE),
        appBar: AppBar(
          backgroundColor: const Color(0xFF2C1507),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.go('/home'),
          ),
          title: Text(loc.translate('sellingList'), style: const TextStyle(
            fontFamily: 'Cairo', fontSize: 18,
            fontWeight: FontWeight.w700, color: Colors.white)),
          centerTitle: true,
          actions: [
            if (state.cart.isNotEmpty)
              TextButton(
                onPressed: () => state.clearCart(),
                child: Text(loc.translate('clearAll'), style: const TextStyle(
                  color: Colors.white60, fontFamily: 'Cairo', fontSize: 13)),
              ),
          ],
        ),
        body: state.cart.isEmpty ? _emptyCart(context, loc) : _cartList(context, state, loc),
      ),
    );
  }

  Widget _emptyCart(BuildContext ctx, AppLocalizations loc) {
    return Column(children: [
      Expanded(child: Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFFE8D5B7).withOpacity(0.5),
              shape: BoxShape.circle),
            child: const Center(child: Text('😐',
              style: TextStyle(fontSize: 48))),
          ),
          const SizedBox(height: 20),
          const Text('Empty Cart', style: TextStyle(fontFamily: 'Cairo',
            fontSize: 22, fontWeight: FontWeight.w700,
            color: Color(0xFF2C1507))),
        ],
      ))),
      // Bottom bar
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
            blurRadius: 12, offset: const Offset(0, -4))]),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Total Items: 0', style: const TextStyle(fontFamily: 'Cairo',
              fontSize: 13, color: AppColors.textSecondary)),
            const Text('Subtotal: \$0.00', style: TextStyle(fontFamily: 'Cairo',
              fontSize: 16, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 12),
          _confirmBtn(ctx, loc, null),
        ]),
      ),
    ]);
  }

  Widget _cartList(BuildContext ctx, AppState state, AppLocalizations loc) {
    return Column(children: [
      Expanded(
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.cart.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) => _CartTile(item: state.cart[i]),
        ),
      ),
      // Bottom bar
      Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
            blurRadius: 12, offset: const Offset(0, -4))]),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Total Items: ${state.cart.length}',
              style: const TextStyle(fontFamily: 'Cairo',
                fontSize: 13, color: AppColors.textSecondary)),
            Text('Subtotal: \$${state.cartTotal.toStringAsFixed(2)}',
              style: const TextStyle(fontFamily: 'Cairo',
                fontSize: 16, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 12),
          _confirmBtn(ctx, loc, () => ctx.push('/checkout')),
        ]),
      ),
    ]);
  }

  Widget _confirmBtn(BuildContext ctx, AppLocalizations loc,
      VoidCallback? onTap) =>
    SizedBox(
      width: double.infinity, height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2C1507),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
        onPressed: onTap,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(loc.translate('confirmSelling'), style: const TextStyle(
            fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(width: 6),
          const Icon(Icons.arrow_forward, size: 18),
        ]),
      ),
    );
}

class _CartTile extends StatelessWidget {
  final CartItem item;
  const _CartTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8D5B7)),
      ),
      child: Row(children: [
        // Product image
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 52, height: 52,
            color: const Color(0xFFF0E6D3),
            child: const Icon(Icons.inventory_2_outlined,
              color: Color(0xFFB08060), size: 26)),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.product.name, style: const TextStyle(fontFamily: 'Cairo',
              fontSize: 13, fontWeight: FontWeight.w700)),
            Text('\$${item.product.sellingPrice.toStringAsFixed(2)} / unit',
              style: const TextStyle(fontFamily: 'Cairo',
                fontSize: 11, color: AppColors.textSecondary)),
            Text(item.product.category, style: const TextStyle(
              fontFamily: 'Cairo', fontSize: 11, color: AppColors.textHint)),
          ],
        )),
        // Qty controls
        Row(children: [
          _qtyBtn(Icons.remove, () =>
            state.updateCartQty(item.product.id, item.quantity - 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text('${item.quantity}', style: const TextStyle(
              fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700))),
          _qtyBtn(Icons.add, () =>
            state.updateCartQty(item.product.id, item.quantity + 1)),
        ]),
      ]),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
        color: const Color(0xFF2C1507),
        borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, color: Colors.white, size: 16)));
}

// ─── Checkout ────────────────────────────────────────────────────
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  double _discount = 0;
  final _discountCtrl = TextEditingController(text: '60.00');

  @override
  void dispose() { _discountCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc   = AppLocalizations.of(context);
    final total = state.cartTotal - _discount;
    final change = _discount - state.cartTotal;

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF8EE),
        appBar: AppBar(
          backgroundColor: const Color(0xFF2C1507), elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => context.pop()),
          title: const Text('Checkout', style: TextStyle(fontFamily: 'Cairo',
            fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Expanded(child: SingleChildScrollView(child: Column(children: [
              // Items list
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE8D5B7))),
                child: Column(children: [
                  ...state.cart.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(child: Text(
                          '${item.product.name} (x${item.quantity})',
                          style: const TextStyle(fontFamily: 'Cairo',
                            fontSize: 13))),
                        Text('\$${item.total.toStringAsFixed(2)}',
                          style: const TextStyle(fontFamily: 'Cairo',
                            fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  )),
                ]),
              ),
              const SizedBox(height: 16),
              // Total
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE8D5B7))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Total Amount', style: TextStyle(
                      fontFamily: 'Cairo', fontSize: 12,
                      color: AppColors.textHint)),
                    Text('TOTAL: \$ ${state.cartTotal.toStringAsFixed(2)}',
                      style: const TextStyle(fontFamily: 'Cairo',
                        fontSize: 24, fontWeight: FontWeight.w700,
                        color: Color(0xFF2C1507))),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Discount
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE8D5B7))),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Discount', style: TextStyle(
                      fontFamily: 'Cairo', fontSize: 13,
                      fontWeight: FontWeight.w600)),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _discountCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (v) =>
                        setState(() => _discount = double.tryParse(v) ?? 0),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFFFF8EE),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      ),
                    ),
                    if (_discount > 0) ...[
                      const SizedBox(height: 8),
                      Row(children: [
                        const Icon(Icons.check_circle,
                          color: AppColors.success, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          change > 0
                            ? 'Change Due: \$${change.toStringAsFixed(2)}'
                            : 'Discount: \$${_discount.toStringAsFixed(2)}',
                          style: const TextStyle(color: AppColors.success,
                            fontFamily: 'Cairo', fontSize: 12)),
                      ]),
                    ],
                  ],
                ),
              ),
            ]))),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2C1507),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                onPressed: () {
                  state.confirmSale(discount: _discount);
                  context.go('/success?msg=sale_completed');
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check, size: 18),
                    const SizedBox(width: 8),
                    Text(loc.translate('confirmSale'), style: const TextStyle(
                      fontFamily: 'Cairo', fontSize: 15,
                      fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ─── New Transaction ─────────────────────────────────────────────
class NewTransactionScreen extends StatefulWidget {
  final String productId;
  const NewTransactionScreen({super.key, required this.productId});
  @override
  State<NewTransactionScreen> createState() => _NewTransactionScreenState();
}

class _NewTransactionScreenState extends State<NewTransactionScreen> {
  int _qty = 2;

  @override
  Widget build(BuildContext context) {
    final state   = context.watch<AppState>();
    final loc     = AppLocalizations.of(context);
    final product = state.products.firstWhere((p) => p.id == widget.productId);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF8EE),
        appBar: AppBar(
          backgroundColor: const Color(0xFF2C1507), elevation: 0,
          leading: IconButton(icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => context.pop()),
          title: Text(loc.translate('newTransaction'), style: const TextStyle(
            fontFamily: 'Cairo', fontSize: 18,
            fontWeight: FontWeight.w700, color: Colors.white)),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            // Product info
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE8D5B7))),
              child: Row(children: [
                ClipRRect(borderRadius: BorderRadius.circular(10),
                  child: Container(width: 52, height: 52,
                    color: const Color(0xFFF0E6D3),
                    child: const Icon(Icons.inventory_2_outlined,
                      color: Color(0xFFB08060), size: 26))),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(product.name, style: const TextStyle(fontFamily: 'Cairo',
                    fontSize: 14, fontWeight: FontWeight.w700)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6)),
                    child: Text('${product.quantity} in stock',
                      style: const TextStyle(color: AppColors.success,
                        fontFamily: 'Cairo', fontSize: 11))),
                ]),
              ]),
            ),
            const SizedBox(height: 20),
            // Quantity
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Quantity:', style: TextStyle(fontFamily: 'Cairo',
                  fontSize: 14, fontWeight: FontWeight.w600)),
                Row(children: [
                  _qtyBtn(Icons.remove,
                    () => setState(() { if (_qty > 1) _qty--; })),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('$_qty', style: const TextStyle(
                      fontFamily: 'Cairo', fontSize: 20,
                      fontWeight: FontWeight.w700))),
                  _qtyBtn(Icons.add, () => setState(() => _qty++)),
                ]),
              ]),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Selling Price:', style: TextStyle(
                fontFamily: 'Cairo', fontSize: 14)),
              Text('\$ ${product.sellingPrice.toStringAsFixed(2)}',
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 18,
                  fontWeight: FontWeight.w700, color: AppColors.success)),
            ]),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Total Amount:', style: TextStyle(
                fontFamily: 'Cairo', fontSize: 14)),
              Text('\$ ${(product.sellingPrice * _qty).toStringAsFixed(2)}',
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 18,
                  fontWeight: FontWeight.w700, color: Color(0xFF2C1507))),
            ]),
            const Spacer(),
            SizedBox(
              width: double.infinity, height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2C1507),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                onPressed: () => context.go('/success?msg=sale_completed'),
                child: const Text('Confirm Restock', style: TextStyle(
                  fontFamily: 'Cairo', fontSize: 15,
                  fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 34, height: 34,
      decoration: BoxDecoration(
        color: const Color(0xFFE8D5B7),
        borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: const Color(0xFF2C1507), size: 18)));
}
