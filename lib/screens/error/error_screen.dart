import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

// ─── Error Screen ─────────────────────────────────────────────────
class ErrorScreen extends StatelessWidget {
  const ErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.error.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text('😵', style: TextStyle(fontSize: 48)),
                  ),
                ),
                const SizedBox(height: 28),
                Text(loc.translate('oops'),
                  style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 12),
                Text(
                  loc.translate('somethingWentWrong'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary, height: 1.6),
                ),
                const SizedBox(height: 8),
                Text(loc.translate('errorCode'),
                  style: const TextStyle(
                    fontFamily: 'Cairo', fontSize: 12, color: AppColors.textHint)),
                const SizedBox(height: 36),
                ElevatedButton(
                  onPressed: () => context.go('/home'),
                  child: Text(loc.translate('goHome')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── No Connection Screen ─────────────────────────────────────────
class NoConnectionScreen extends StatelessWidget {
  const NoConnectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(
                    color: AppColors.textHint.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.wifi_off_outlined,
                    color: AppColors.textHint, size: 48),
                ),
                const SizedBox(height: 28),
                Text(loc.translate('noConnection'),
                  style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 12),
                Text(
                  loc.translate('noConnectionMsg'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary, height: 1.6),
                ),
                const SizedBox(height: 36),
                ElevatedButton.icon(
                  onPressed: () => context.go('/home'),
                  icon: const Icon(Icons.refresh_outlined),
                  label: Text(loc.translate('tryAgain')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Success Screen ───────────────────────────────────────────────
class SuccessScreen extends StatelessWidget {
  final String? message;
  const SuccessScreen({super.key, this.message});

  String _resolveMessage(String? msg, AppLocalizations loc) {
    if (msg == null) return loc.translate('operationSuccess');
    final map = {
      'product_saved': loc.translate('saveChanges'),
      'restock_done': loc.translate('restockReceived'),
      'sale_completed': loc.translate('saleCompleted'),
      'supplier_saved': loc.translate('savePartner'),
      'profile_saved': loc.translate('editProfile'),
      'user_added': loc.translate('userAdded'),
      'password_changed': loc.translate('updateSecurity'),
      'message_sent': loc.translate('sendMessageBtn'),
      'transaction_added': loc.translate('newTransaction'),
    };
    return map[msg] ?? loc.translate('operationSuccess');
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 100, height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const Icon(Icons.check_circle,
                      color: AppColors.success, size: 64),
                    // Decorative dots
                    Positioned(top: 8, right: 8,
                      child: Container(width: 8, height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.accentLight, shape: BoxShape.circle))),
                    Positioned(bottom: 10, left: 6,
                      child: Container(width: 6, height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.success, shape: BoxShape.circle))),
                  ],
                ),
                const SizedBox(height: 28),
                Text(loc.translate('success'),
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: AppColors.success)),
                const SizedBox(height: 12),
                Text(
                  _resolveMessage(message, loc),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary, height: 1.6),
                ),
                const SizedBox(height: 36),
                ElevatedButton(
                  onPressed: () => context.go('/home'),
                  child: Text(loc.translate('backToHome')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
