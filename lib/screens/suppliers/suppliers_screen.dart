import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';

class SuppliersScreen extends StatelessWidget {
  const SuppliersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(loc.translate('suppliers')),
            Text('${state.suppliers.length} ${loc.translate("activePartners")}',
              style: const TextStyle(fontSize: 11, color: Colors.white70, fontFamily: 'Cairo')),
          ]),
          actions: [
            IconButton(icon: const Icon(Icons.search), onPressed: () {}),
          ],
        ),
        body: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.suppliers.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) => _SupplierTile(supplier: state.suppliers[i]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.add, color: Colors.white),
          label: Text(loc.translate('newSupplier'),
            style: const TextStyle(color: Colors.white, fontFamily: 'Cairo')),
          onPressed: () => context.push('/add-supplier'),
        ),
      ),
    );
  }
}

class _SupplierTile extends StatelessWidget {
  final Supplier supplier;
  const _SupplierTile({required this.supplier});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(children: [
        CircleAvatar(
          backgroundColor: AppColors.primaryLight,
          child: Text(supplier.name[0],
            style: const TextStyle(color: Colors.white, fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(supplier.name, style: Theme.of(context).textTheme.titleSmall),
            Text(supplier.phone,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textHint)),
          ],
        )),
        IconButton(
          icon: const Icon(Icons.phone_outlined, color: AppColors.success, size: 20),
          onPressed: () {},
        ),
        IconButton(
          icon: const Icon(Icons.email_outlined, color: AppColors.primary, size: 20),
          onPressed: () {},
        ),
      ]),
    );
  }
}

class AddSupplierScreen extends StatefulWidget {
  const AddSupplierScreen({super.key});
  @override
  State<AddSupplierScreen> createState() => _AddSupplierScreenState();
}

class _AddSupplierScreenState extends State<AddSupplierScreen> {
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  String _payment = 'Cash On Delivery';

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final loc = AppLocalizations.of(context);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('addNewPartner'))),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Upload Image placeholder
            Center(
              child: Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: AppColors.divider, borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.add_photo_alternate_outlined,
                  color: AppColors.textHint, size: 32),
              ),
            ),
            const SizedBox(height: 24),
            Text(loc.translate('basicInfo'),
              style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            _field(loc.translate('companyName'), _nameCtrl, Icons.business_outlined),
            _field(loc.translate('contactPerson'), _contactCtrl, Icons.person_outline),
            const SizedBox(height: 8),
            Text(loc.translate('paymentOption'),
              style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _payment,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.payment_outlined, color: AppColors.textSecondary)),
              items: ['Cash On Delivery', 'Bank Transfer', 'Credit']
                .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() => _payment = v!),
            ),
            const SizedBox(height: 16),
            Text(loc.translate('communication'),
              style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 12),
            _field(loc.translate('whatsappNumber'), _whatsappCtrl, Icons.chat_outlined),
            _field(loc.translate('emailAddress'), _emailCtrl, Icons.email_outlined),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                state.addSupplier(Supplier(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: _nameCtrl.text.isNotEmpty ? _nameCtrl.text : 'New Supplier',
                  phone: _whatsappCtrl.text,
                  email: _emailCtrl.text,
                  paymentMethod: _payment,
                ));
                context.go('/success?msg=supplier_saved');
              },
              icon: const Icon(Icons.save_outlined),
              label: Text(loc.translate('savePartner')),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: ctrl,
      decoration: InputDecoration(
        hintText: label,
        prefixIcon: Icon(icon, color: AppColors.textSecondary),
      ),
    ),
  );

  @override
  void dispose() {
    _nameCtrl.dispose(); _contactCtrl.dispose();
    _whatsappCtrl.dispose(); _emailCtrl.dispose();
    super.dispose();
  }
}
