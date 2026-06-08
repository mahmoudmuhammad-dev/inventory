import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_state.dart';

// ─── Profile Screen ───────────────────────────────────────────────
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);
    final user = state.currentUser;

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(loc.translate('myProfile')),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.go('/home'),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Avatar
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: AppColors.primaryLight,
                      child: Text(
                        user?.name.substring(0, 1) ?? 'T',
                        style: const TextStyle(
                          color: Colors.white, fontSize: 36,
                          fontWeight: FontWeight.w700, fontFamily: 'Cairo'),
                      ),
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: GestureDetector(
                        onTap: () => context.push('/edit-profile'),
                        child: Container(
                          width: 28, height: 28,
                          decoration: const BoxDecoration(
                            color: AppColors.accent, shape: BoxShape.circle),
                          child: const Icon(Icons.edit, color: Colors.white, size: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(user?.name ?? 'Tamer',
                style: Theme.of(context).textTheme.headlineSmall),
              Text(user?.jobTitle ?? loc.translate('inventoryManager'),
                style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary)),
              if (user?.isAdmin ?? false)
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20)),
                  child: Text('Admin',
                    style: const TextStyle(
                      color: AppColors.accent, fontFamily: 'Cairo',
                      fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              const SizedBox(height: 20),
              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _stat(context, '\$${((user?.totalSales ?? 42500) / 1000).toStringAsFixed(1)}k',
                    loc.translate('totalSales')),
                  _divider(),
                  _stat(context, '${user?.totalItems ?? 1204}',
                    loc.translate('totalItems')),
                  _divider(),
                  _stat(context, '${user?.memberYear ?? 2021}',
                    loc.translate('member')),
                ],
              ),
              const SizedBox(height: 24),
              // Contact
              _sectionCard(context, loc.translate('contactInformation'), [
                _infoRow(context, Icons.email_outlined, loc.translate('email'),
                  user?.email ?? 'alex.j@mzony.com'),
                _infoRow(context, Icons.phone_outlined, loc.translate('phone'),
                  user?.phone ?? '+1 (555) 019-2834'),
                _infoRow(context, Icons.badge_outlined, loc.translate('employeeId'),
                  user?.employeeId ?? '#8829-M'),
                ListTile(
                  leading: const Icon(Icons.lock_outline, color: AppColors.textSecondary, size: 20),
                  title: Text(loc.translate('changePassword'),
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.textSecondary)),
                  subtitle: Text(loc.translate('changePassword').toLowerCase(),
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.textHint)),
                  onTap: () => context.push('/change-password'),
                  dense: true,
                ),
              ]),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => context.push('/all-sections'),
                icon: const Icon(Icons.grid_view_outlined),
                label: Text(loc.translate('allSections')),
              ),
              if (state.isAdmin) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => context.push('/admin/users'),
                  icon: const Icon(Icons.admin_panel_settings_outlined),
                  label: Text(loc.translate('adminPanel')),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(BuildContext ctx, String value, String label) => Column(
    children: [
      Text(value, style: Theme.of(ctx).textTheme.headlineSmall),
      Text(label, style: Theme.of(ctx).textTheme.labelSmall
        ?.copyWith(color: AppColors.textHint)),
    ],
  );

  Widget _divider() => Container(height: 32, width: 1, color: AppColors.divider);

  Widget _sectionCard(BuildContext ctx, String title, List<Widget> children) =>
    Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(ctx).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: Text(title, style: Theme.of(ctx).textTheme.titleSmall),
          ),
          ...children,
        ],
      ),
    );

  Widget _infoRow(BuildContext ctx, IconData icon, String label, String value) =>
    ListTile(
      dense: true,
      leading: Icon(icon, color: AppColors.textSecondary, size: 20),
      title: Text(value, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13)),
      subtitle: Text(label,
        style: const TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.textHint)),
    );
}

// ─── Edit Profile ────────────────────────────────────────────────
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _jobCtrl;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AppState>().currentUser;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _jobCtrl = TextEditingController(text: user?.jobTitle ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('editProfile'))),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(children: [
                  CircleAvatar(radius: 44, backgroundColor: AppColors.primaryLight,
                    child: const Icon(Icons.person, color: Colors.white, size: 44)),
                  Positioned(bottom: 0, right: 0,
                    child: Container(width: 28, height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.accent, shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 14))),
                ]),
              ),
              const SizedBox(height: 28),
              _field(loc.translate('fullName'), _nameCtrl, Icons.person_outline),
              _field(loc.translate('phone'), _phoneCtrl, Icons.phone_outlined,
                type: TextInputType.phone),
              _field(loc.translate('jobTitle'), _jobCtrl, Icons.work_outline),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: () => context.go('/success?msg=profile_saved'),
                icon: const Icon(Icons.check),
                label: Text(loc.translate('saveChanges')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon,
      {TextInputType type = TextInputType.text}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(
          fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          keyboardType: type,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: AppColors.textSecondary)),
        ),
      ]),
    );

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _jobCtrl.dispose();
    super.dispose();
  }
}

// ─── All Sections Screen ─────────────────────────────────────────
class AllSectionsScreen extends StatelessWidget {
  const AllSectionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final state = context.read<AppState>();

    final items = [
      _SectionItem(Icons.add_box_outlined, loc.translate('createProduct'),
        () => context.push('/product-add')),
      _SectionItem(Icons.flash_on_outlined, loc.translate('quickRestock'),
        () => context.push('/inventory')),
      _SectionItem(Icons.category_outlined, loc.translate('categories'),
        () => context.push('/categories')),
      _SectionItem(Icons.bar_chart_outlined, loc.translate('viewReports'),
        () => context.push('/analytics')),
      _SectionItem(Icons.local_shipping_outlined, loc.translate('suppliers'),
        () => context.push('/suppliers')),
      _SectionItem(Icons.inventory_2_outlined, loc.translate('viewAllProducts'),
        () => context.push('/inventory')),
      _SectionItem(Icons.settings_outlined, loc.translate('settings'),
        () => context.push('/settings')),
      _SectionItem(Icons.info_outline, loc.translate('aboutUs'),
        () => context.push('/privacy')),
    ];

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('allSections'))),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: items.map((item) => _SectionCard(item: item)).toList(),
          ),
        ),
      ),
    );
  }
}

class _SectionItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  _SectionItem(this.icon, this.label, this.onTap);
}

class _SectionCard extends StatelessWidget {
  final _SectionItem item;
  const _SectionCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10)),
              child: Icon(item.icon, color: Colors.white, size: 20),
            ),
            Text(item.label,
              style: const TextStyle(
                color: Colors.white, fontFamily: 'Cairo',
                fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
