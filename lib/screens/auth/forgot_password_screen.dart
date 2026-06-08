import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

// ─── Forgot Password ─────────────────────────────────────────────
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final emailCtrl = TextEditingController();

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('resetPassword'))),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Center(
                child: Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock_outline, color: AppColors.primary, size: 36),
                ),
              ),
              const SizedBox(height: 32),
              Text(loc.translate('secureAccount'),
                style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(loc.translate('passwordHint'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 32),
              Text(loc.translate('email'),
                style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextFormField(
                controller: emailCtrl,
                decoration: InputDecoration(
                  hintText: 'name@example.com',
                  prefixIcon: const Icon(Icons.email_outlined, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: () => context.go('/verification'),
                child: Text(loc.translate('sendResetLink')),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text(loc.translate('haveAccount') + '  ' + loc.translate('login'),
                    style: const TextStyle(color: AppColors.primary, fontFamily: 'Cairo')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Verification ────────────────────────────────────────────────
class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});
  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  final List<TextEditingController> _ctrls =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _nodes = List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    for (final c in _ctrls) c.dispose();
    for (final n in _nodes) n.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('enterVerificationCode'))),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 32),
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_outline, color: AppColors.primary, size: 36),
              ),
              const SizedBox(height: 24),
              Text(loc.translate('enterVerificationCode'),
                style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(loc.translate('verificationSent'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              const Text('tamer***@gmail.com',
                style: TextStyle(color: AppColors.primary, fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
              const SizedBox(height: 36),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) => Container(
                  width: 56, height: 64,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  child: TextFormField(
                    controller: _ctrls[i],
                    focusNode: _nodes[i],
                    maxLength: 1,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      counterText: '',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: (v) {
                      if (v.isNotEmpty && i < 3) {
                        _nodes[i + 1].requestFocus();
                      }
                    },
                  ),
                )),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => context.go('/change-password'),
                  child: Text(loc.translate('verify')),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {},
                child: Text(loc.translate('resendCode'),
                  style: const TextStyle(color: AppColors.primary, fontFamily: 'Cairo', fontSize: 13)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Change Password ─────────────────────────────────────────────
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  bool _o1 = true, _o2 = true, _o3 = true;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('changePassword'))),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Center(
                child: Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.lock_open_outlined, color: AppColors.primary, size: 36),
                ),
              ),
              const SizedBox(height: 20),
              Center(child: Text(loc.translate('secureAccount'),
                style: Theme.of(context).textTheme.headlineSmall)),
              Center(child: Text(loc.translate('passwordHint'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary))),
              const SizedBox(height: 28),
              _pwField(loc.translate('currentPassword'), _o1, () => setState(() => _o1 = !_o1)),
              const SizedBox(height: 16),
              _pwField(loc.translate('newPassword'), _o2, () => setState(() => _o2 = !_o2)),
              const SizedBox(height: 16),
              _pwField(loc.translate('confirmPassword'), _o3, () => setState(() => _o3 = !_o3)),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => context.go('/success?msg=password_changed'),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(loc.translate('updateSecurity')),
                    const SizedBox(width: 8),
                    const Icon(Icons.lock, size: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pwField(String label, bool obscure, VoidCallback toggle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w600)),
      const SizedBox(height: 8),
      TextFormField(
        obscureText: obscure,
        decoration: InputDecoration(
          hintText: 'Enter $label',
          prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textSecondary),
          suffixIcon: IconButton(
            icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: AppColors.textSecondary),
            onPressed: toggle,
          ),
        ),
      ),
    ],
  );
}
