import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_state.dart';

// ─── Settings Screen ─────────────────────────────────────────────
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('settings'))),
        body: ListView(
          children: [
            _section(context, loc.translate('appSettings')),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined, color: AppColors.primary),
              title: Text(loc.translate('notifications2'), style: _tileStyle()),
              value: true,
              activeColor: AppColors.primary,
              onChanged: (_) {},
            ),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined, color: AppColors.primary),
              title: Text(loc.translate('darkMode'), style: _tileStyle()),
              value: state.isDark,
              activeColor: AppColors.primary,
              onChanged: (_) => state.toggleTheme(),
            ),
            ListTile(
              leading: const Icon(Icons.language_outlined, color: AppColors.primary),
              title: Text(loc.translate('language') == 'language'
                  ? 'Language / اللغة' : loc.translate('language'),
                style: _tileStyle()),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(state.isArabic ? 'العربية' : 'English',
                  style: const TextStyle(color: AppColors.textHint, fontFamily: 'Cairo')),
                const Icon(Icons.chevron_right, color: AppColors.textHint),
              ]),
              onTap: state.toggleLanguage,
            ),
            ListTile(
              leading: const Icon(Icons.attach_money_outlined, color: AppColors.primary),
              title: Text(loc.translate('currency'), style: _tileStyle()),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(state.currency,
                  style: const TextStyle(color: AppColors.textHint, fontFamily: 'Cairo')),
                const Icon(Icons.chevron_right, color: AppColors.textHint),
              ]),
              onTap: () => context.push('/currency'),
            ),
            if (state.isAdmin)
              ListTile(
                leading: const Icon(Icons.person_add_outlined, color: AppColors.primary),
                title: Text(loc.translate('addStaffUser'), style: _tileStyle()),
                trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
                onTap: () => context.push('/add-staff'),
              ),
            ListTile(
              leading: const Icon(Icons.download_outlined, color: AppColors.primary),
              title: Text(loc.translate('exportInventory'), style: _tileStyle()),
              trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.cleaning_services_outlined, color: AppColors.primary),
              title: Text(loc.translate('clearCache'), style: _tileStyle()),
              trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
              onTap: () {},
            ),
            _section(context, loc.translate('support')),
            ListTile(
              leading: const Icon(Icons.help_outline, color: AppColors.primary),
              title: Text(loc.translate('helpFaq'), style: _tileStyle()),
              trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
              onTap: () => context.push('/faq'),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.primary),
              title: Text(loc.translate('privacyPolicy'), style: _tileStyle()),
              trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
              onTap: () => context.push('/privacy'),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline, color: AppColors.primary),
              title: Text(loc.translate('aboutUs'), style: _tileStyle()),
              trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.contact_support_outlined, color: AppColors.primary),
              title: Text(loc.translate('contactUs'), style: _tileStyle()),
              trailing: const Icon(Icons.chevron_right, color: AppColors.textHint),
              onTap: () => context.push('/help'),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context, state, loc),
                icon: const Icon(Icons.logout, color: AppColors.error),
                label: Text(loc.translate('logout'),
                  style: const TextStyle(color: AppColors.error, fontFamily: 'Cairo')),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error)),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text('Version 1.0',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textHint)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _section(BuildContext ctx, String title) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
    child: Text(title,
      style: const TextStyle(fontFamily: 'Cairo', fontSize: 12,
        fontWeight: FontWeight.w600, color: AppColors.textHint,
        letterSpacing: 0.5)),
  );

  TextStyle _tileStyle() => const TextStyle(
    fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w500);

  void _confirmLogout(BuildContext context, AppState state, AppLocalizations loc) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(loc.translate('logout')),
        content: Text(loc.translate('logoutConfirm')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: Text(loc.translate('cancel'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              state.logout();
              Navigator.pop(context);
              context.go('/login');
            },
            child: Text(loc.translate('yesLogout')),
          ),
        ],
      ),
    );
  }
}

// ─── Currency Screen ─────────────────────────────────────────────
class CurrencyScreen extends StatelessWidget {
  const CurrencyScreen({super.key});

  static const _currencies = [
    {'code': 'USD', 'name': 'US Dollar', 'symbol': '\$'},
    {'code': 'EGP', 'name': 'Egyptian Pound', 'symbol': 'ج.م'},
    {'code': 'SAR', 'name': 'Saudi Riyal', 'symbol': 'ر.س'},
    {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
    {'code': 'JPY', 'name': 'Japanese Yen', 'symbol': '¥'},
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('selectCurrency'))),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(loc.translate('availableCurrencies'),
                style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 16),
              ..._currencies.map((c) => GestureDetector(
                onTap: () => state.setCurrency(c['code']!),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: state.currency == c['code']
                          ? AppColors.primary : AppColors.divider,
                      width: state.currency == c['code'] ? 2 : 1,
                    ),
                  ),
                  child: Row(children: [
                    Container(
                      width: 38, height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10)),
                      child: Center(child: Text(c['symbol']!,
                        style: const TextStyle(fontFamily: 'Cairo',
                          fontWeight: FontWeight.w700, color: AppColors.primary))),
                    ),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c['name']!, style: Theme.of(context).textTheme.titleSmall),
                        Text(c['code']!, style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.textHint)),
                      ],
                    )),
                    if (state.currency == c['code'])
                      const Icon(Icons.radio_button_checked, color: AppColors.primary, size: 20)
                    else
                      const Icon(Icons.radio_button_off, color: AppColors.textHint, size: 20),
                  ]),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── FAQ Screen ──────────────────────────────────────────────────
class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});
  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final List<int> _open = [];

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('faq'))),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(child: Column(children: [
              const SizedBox(height: 8),
              Text(loc.translate('faq'), style: Theme.of(context).textTheme.headlineSmall),
              Text(loc.translate('knowMostAsked'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textHint)),
              const SizedBox(height: 20),
            ])),
            _sectionHeader(context, loc.translate('generalQuestions')),
            _faqItem(context, 0, 'How do I change my password?',
              'You can change your password by navigating to the profile tab, selecting Account Settings, and tapping "Change Password".'),
            _faqItem(context, 1, 'Can I use the app offline?',
              'Yes, Mzony supports offline mode. Your changes will sync automatically once you reconnect to the internet.'),
            const SizedBox(height: 12),
            _sectionHeader(context, loc.translate('inventoryManagement')),
            _faqItem(context, 2, 'How do I add a new SKU?',
              'Go to Inventory → tap the + button → fill in product details and tap Create Product.'),
            _faqItem(context, 3, 'What do low stock alerts mean?',
              'Low stock alerts appear when a product quantity falls to 5 units or below.'),
            const SizedBox(height: 24),
            Center(child: Text(loc.translate('stillNeedHelp'),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary))),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.push('/help'),
              icon: const Icon(Icons.headset_mic_outlined),
              label: Text(loc.translate('contactSupport')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext ctx, String title) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(title, style: Theme.of(ctx).textTheme.titleSmall),
  );

  Widget _faqItem(BuildContext ctx, int i, String q, String a) {
    final open = _open.contains(i);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(ctx).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          ListTile(
            title: Text(q, style: Theme.of(ctx).textTheme.titleSmall),
            trailing: Icon(
              open ? Icons.keyboard_arrow_up : Icons.add,
              color: AppColors.primary),
            onTap: () => setState(() {
              open ? _open.remove(i) : _open.add(i);
            }),
          ),
          if (open)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Text(a, style: Theme.of(ctx).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary)),
            ),
        ],
      ),
    );
  }
}

// ─── Privacy Screen ───────────────────────────────────────────────
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('privacyTitle'))),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('At Mzony, we prioritize the privacy of your boutique\'s inventory data. '
                'This document outlines how we handle your information clearly and transparently.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6)),
              const SizedBox(height: 20),
              ...[
                ('1. Data Collection', [
                  ('Inventory Data', 'Product names, SKUs, stock levels, wholesale prices, and associated product imagery.'),
                  ('Device Information', 'Device model and operating system version used to optimize app performance.'),
                ]),
                ('2. Usage & Permissions', [
                  ('Camera Access', 'Used solely for scanning barcode labels and capturing new product photos.'),
                  ('Local Storage', 'Used to cache inventory images and save exportable CSV reports.'),
                ]),
                ('3. Third-Party Services', [
                  ('Analytics', 'We may use anonymized analytics tools to understand usage patterns. No personally identifiable inventory data is shared with third-party advertisers.'),
                ]),
                ('4. Your Rights', [
                  ('Data Ownership', 'You retain full ownership of your data. You may export your inventory or request full account deletion via the Settings menu at any time.'),
                ]),
              ].map((section) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.$1,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.primary)),
                  const SizedBox(height: 8),
                  ...section.$2.map((item) => Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.$1,
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Text(item.$2,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary, height: 1.5)),
                      ],
                    ),
                  )),
                  const SizedBox(height: 12),
                ],
              )),
              const Divider(),
              const SizedBox(height: 8),
              Text(loc.translate('lastUpdated'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textHint)),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Help Center Screen ──────────────────────────────────────────
class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});
  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final _msgCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('helpCenter'))),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.headset_mic_outlined, color: AppColors.primary, size: 30),
              ),
              const SizedBox(height: 12),
              Text(loc.translate('contactUs'), style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: _contactBtn(context,
                  Icons.phone_outlined, loc.translate('callUs'), '+1 (554) 567 999')),
                const SizedBox(width: 12),
                Expanded(child: _contactBtn(context,
                  Icons.email_outlined, loc.translate('emailUs'), 'hello@mzony.com')),
              ]),
              const SizedBox(height: 24),
              Align(alignment: Alignment.centerLeft,
                child: Text(loc.translate('howCanWeHelp'),
                  style: Theme.of(context).textTheme.titleSmall)),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.divider),
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loc.translate('sendMessage'),
                      style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _msgCtrl,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: loc.translate('describeIssue')),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () => context.go('/success?msg=message_sent'),
                      child: Text(loc.translate('sendMessageBtn')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contactBtn(BuildContext ctx, IconData icon, String label, String value) =>
    Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 6),
        Text(label, style: Theme.of(ctx).textTheme.labelMedium),
        Text(value, style: Theme.of(ctx).textTheme.bodySmall
          ?.copyWith(color: AppColors.textHint), textAlign: TextAlign.center),
      ]),
    );

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }
}
