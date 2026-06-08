import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_roles.dart';
import '../../providers/app_state.dart';

// ─── Admin Users Screen ───────────────────────────────────────────
class AdminUsersScreen extends StatelessWidget {
  const AdminUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);

    if (!state.isAdmin) {
      return Scaffold(
        body: Center(child: Text(loc.translate('error'))),
      );
    }

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(loc.translate('userManagement')),
          actions: [
            IconButton(
              icon: const Icon(Icons.person_add_outlined),
              onPressed: () => context.push('/add-staff'),
            ),
          ],
        ),
        body: Column(
          children: [
            // Stats bar
            Container(
              color: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statPill(context, state.users.length.toString(), loc.translate('users')),
                  _statPill(context,
                    state.users.where((u) => u.role == UserRole.admin).length.toString(),
                    loc.translate('adminRole')),
                  _statPill(context,
                    state.users.where((u) => u.isActive).length.toString(),
                    loc.translate('active')),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: state.users.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _UserCard(user: state.users[i]),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.primary,
          icon: const Icon(Icons.person_add_outlined, color: Colors.white),
          label: Text(loc.translate('addUser'),
            style: const TextStyle(color: Colors.white, fontFamily: 'Cairo')),
          onPressed: () => context.push('/add-staff'),
        ),
      ),
    );
  }

  Widget _statPill(BuildContext ctx, String value, String label) => Column(children: [
    Text(value, style: const TextStyle(
      color: Colors.white, fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w700)),
    Text(label, style: const TextStyle(
      color: Colors.white60, fontFamily: 'Cairo', fontSize: 11)),
  ]);
}

class _UserCard extends StatelessWidget {
  final AppUser user;
  const _UserCard({required this.user});

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final loc = AppLocalizations.of(context);
    final currentUser = state.currentUser;
    final isSelf = currentUser?.id == user.id;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: user.isAdmin
                    ? AppColors.accent.withOpacity(0.2)
                    : AppColors.primary.withOpacity(0.15),
                child: Text(user.name[0],
                  style: TextStyle(
                    color: user.isAdmin ? AppColors.accent : AppColors.primary,
                    fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 16)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(user.name, style: Theme.of(context).textTheme.titleSmall),
                    if (isSelf) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6)),
                        child: const Text('You', style: TextStyle(
                          color: AppColors.success, fontSize: 9,
                          fontFamily: 'Cairo', fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ]),
                  Text(user.email,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textHint)),
                ],
              )),
              // Role badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: user.isAdmin
                      ? AppColors.accent.withOpacity(0.12)
                      : AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20)),
                child: Text(
                  user.isAdmin ? loc.translate('adminRole') : loc.translate('staffRole'),
                  style: TextStyle(
                    color: user.isAdmin ? AppColors.accent : AppColors.primary,
                    fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          if (!isSelf) ...[
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),
            // Action buttons
            Row(
              children: [
                // Toggle status
                Expanded(child: _actionBtn(
                  context,
                  icon: user.isActive
                      ? Icons.toggle_on_outlined : Icons.toggle_off_outlined,
                  label: user.isActive
                      ? loc.translate('active') : loc.translate('inactive'),
                  color: user.isActive ? AppColors.success : AppColors.textHint,
                  onTap: () => state.toggleUserStatus(user.id),
                )),
                const SizedBox(width: 8),
                // Change role
                Expanded(child: _actionBtn(
                  context,
                  icon: Icons.manage_accounts_outlined,
                  label: loc.translate('changeRole'),
                  color: AppColors.primary,
                  onTap: () => _changeRoleDialog(context, state, loc, user),
                )),
                const SizedBox(width: 8),
                // Delete
                Expanded(child: _actionBtn(
                  context,
                  icon: Icons.delete_outline,
                  label: loc.translate('delete'),
                  color: AppColors.error,
                  onTap: () => _confirmDelete(context, state, loc, user),
                )),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _actionBtn(BuildContext ctx, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(label,
            style: TextStyle(
              color: color, fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    ),
  );

  void _changeRoleDialog(BuildContext ctx, AppState state,
      AppLocalizations loc, AppUser user) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text(loc.translate('changeRole')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${user.name} — ${user.isAdmin ? "Admin" : "Staff"}',
              style: const TextStyle(fontFamily: 'Cairo', color: AppColors.textSecondary)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _roleOption(ctx,
                label: loc.translate('staffRole'),
                sub: loc.translate('salesOnly'),
                icon: Icons.shopping_cart_outlined,
                isSelected: !user.isAdmin,
                onTap: () {
                  state.changeUserRole(user.id, UserRole.staff);
                  Navigator.pop(ctx);
                  _showSnack(ctx, loc.translate('roleChanged'));
                },
              )),
              const SizedBox(width: 12),
              Expanded(child: _roleOption(ctx,
                label: loc.translate('adminRole'),
                sub: loc.translate('fullAccess'),
                icon: Icons.admin_panel_settings_outlined,
                isSelected: user.isAdmin,
                onTap: () {
                  state.changeUserRole(user.id, UserRole.admin);
                  Navigator.pop(ctx);
                  _showSnack(ctx, loc.translate('roleChanged'));
                },
              )),
            ]),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
            child: Text(loc.translate('cancel'))),
        ],
      ),
    );
  }

  Widget _roleOption(BuildContext ctx, {
    required String label,
    required String sub,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.accent.withOpacity(0.12) : AppColors.divider.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.accent : Colors.transparent,
          width: 2),
      ),
      child: Column(children: [
        Icon(icon, color: isSelected ? AppColors.accent : AppColors.textSecondary, size: 24),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(
          fontFamily: 'Cairo', fontSize: 13,
          fontWeight: FontWeight.w700,
          color: isSelected ? AppColors.accent : AppColors.textPrimary)),
        Text(sub, style: const TextStyle(
          fontFamily: 'Cairo', fontSize: 10, color: AppColors.textHint)),
      ]),
    ),
  );

  void _confirmDelete(BuildContext ctx, AppState state,
      AppLocalizations loc, AppUser user) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: Text(loc.translate('deleteUser')),
        content: Text(loc.translate('confirmDeleteUser')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
            child: Text(loc.translate('cancel'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              state.deleteUser(user.id);
              Navigator.pop(ctx);
              _showSnack(ctx, loc.translate('userDeleted'));
            },
            child: Text(loc.translate('delete')),
          ),
        ],
      ),
    );
  }

  void _showSnack(BuildContext ctx, String msg) {
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(fontFamily: 'Cairo')),
      backgroundColor: AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }
}

// ─── Add Staff Screen ─────────────────────────────────────────────
class AddStaffScreen extends StatefulWidget {
  const AddStaffScreen({super.key});
  @override
  State<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends State<AddStaffScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  UserRole _role = UserRole.staff;
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final loc = AppLocalizations.of(context);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('createStaffMember'))),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.person_add_outlined, color: AppColors.primary, size: 32),
                ),
              ),
              const SizedBox(height: 24),
              _label(loc.translate('emailAddress2')),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'user@company.com'),
              ),
              const SizedBox(height: 16),
              _label(loc.translate('password')),
              const SizedBox(height: 8),
              TextFormField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  hintText: '••••••••',
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: AppColors.textSecondary),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _label(loc.translate('phone')),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(hintText: '+1 (555) 000-0000'),
              ),
              const SizedBox(height: 24),
              _label(loc.translate('selectAccessLevel')),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: _roleCard(
                  context,
                  icon: Icons.shopping_cart_outlined,
                  label: loc.translate('staffRole'),
                  sub: loc.translate('salesOnly'),
                  role: UserRole.staff,
                )),
                const SizedBox(width: 12),
                Expanded(child: _roleCard(
                  context,
                  icon: Icons.admin_panel_settings_outlined,
                  label: loc.translate('adminRole'),
                  sub: loc.translate('fullAccess'),
                  role: UserRole.admin,
                )),
              ]),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: () {
                  if (!state.isAdmin) return;
                  state.addUser(AppUser(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: _emailCtrl.text.split('@').first,
                    email: _emailCtrl.text,
                    phone: _phoneCtrl.text,
                    role: _role,
                    createdAt: DateTime.now(),
                    memberYear: DateTime.now().year,
                  ));
                  context.go('/success?msg=user_added');
                },
                child: Text(loc.translate('createAccount2')),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(loc.translate('credentialsNote'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.textHint)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleCard(BuildContext ctx, {
    required IconData icon,
    required String label,
    required String sub,
    required UserRole role,
  }) {
    final isSelected = _role == role;
    return GestureDetector(
      onTap: () => setState(() => _role = role),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent.withOpacity(0.12) : AppColors.divider.withOpacity(0.3),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.accent : Colors.transparent, width: 2),
        ),
        child: Column(children: [
          Icon(icon,
            color: isSelected ? AppColors.accent : AppColors.textSecondary, size: 28),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(
            fontFamily: 'Cairo', fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isSelected ? AppColors.accent : AppColors.textPrimary)),
          Text(sub, style: const TextStyle(
            fontFamily: 'Cairo', fontSize: 11, color: AppColors.textHint)),
        ]),
      ),
    );
  }

  Widget _label(String text) => Text(text, style: const TextStyle(
    fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary));

  @override
  void dispose() {
    _emailCtrl.dispose(); _passCtrl.dispose(); _phoneCtrl.dispose();
    super.dispose();
  }
}
