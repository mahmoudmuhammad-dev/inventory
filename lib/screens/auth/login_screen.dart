import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  void _login() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    final state = context.read<AppState>();
    state.setUser(state.users.first);
    context.go('/home');
  }

  @override
  void dispose() { _emailCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final loc   = AppLocalizations.of(context);
    final isRtl = loc.isArabic;

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            // ── BG image (boxes) ──
            Image.asset('assets/images/login_bg.png', fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: const Color(0xFF5C3D1E))),

            // ── brown overlay top section ──
            Column(
              children: [
                // Top brown area with logo
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.only(
                    top: MediaQuery.of(context).padding.top + 32,
                    bottom: 28,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3D1F0A).withOpacity(0.82),
                  ),
                  child: Column(children: [
                    // Logo circle
                    Container(
                      width: 72, height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.15),
                        border: Border.all(color: Colors.white24, width: 2),
                      ),
                      child: ClipOval(
                        child: Image.asset('assets/images/logo.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Text('M', style: TextStyle(color: Colors.white,
                              fontSize: 30, fontWeight: FontWeight.w700,
                              fontFamily: 'Cairo')))),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(loc.translate('welcomeBack'),
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 24,
                        fontWeight: FontWeight.w700, color: Color(0xFFD4860B))),
                    const SizedBox(height: 4),
                    Text(loc.translate('signInSubtitle'),
                      style: const TextStyle(fontFamily: 'Cairo', fontSize: 13,
                        color: Colors.white70)),
                  ]),
                ),

                // ── form area (transparent over boxes) ──
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label(loc.translate('emailOrPhone')),
                        const SizedBox(height: 8),
                        _field(
                          controller: _emailCtrl,
                          hint: 'hello@example.com',
                          icon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 16),
                        _label(loc.translate('password')),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          style: const TextStyle(fontFamily: 'Cairo'),
                          decoration: InputDecoration(
                            hintText: '••••••••',
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            prefixIcon: const Icon(Icons.lock_outline,
                              color: AppColors.textSecondary),
                            suffixIcon: IconButton(
                              icon: Icon(_obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                                color: AppColors.textSecondary),
                              onPressed: () =>
                                setState(() => _obscure = !_obscure),
                            ),
                          ),
                        ),
                        Align(
                          alignment: isRtl
                            ? Alignment.centerLeft : Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => context.go('/forgot-password'),
                            child: Text(loc.translate('forgotPassword'),
                              style: const TextStyle(color: Colors.white70,
                                fontFamily: 'Cairo', fontSize: 12)),
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Login button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF3D1F0A),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                              elevation: 0,
                            ),
                            onPressed: _loading ? null : _login,
                            child: _loading
                              ? const SizedBox(width: 20, height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                              : Text(loc.translate('login'),
                                  style: const TextStyle(fontFamily: 'Cairo',
                                    fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(children: [
                          const Expanded(child: Divider(color: Colors.white38)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text(loc.translate('orContinueWith'),
                              style: const TextStyle(color: Colors.white70,
                                fontFamily: 'Cairo', fontSize: 11)),
                          ),
                          const Expanded(child: Divider(color: Colors.white38)),
                        ]),
                        const SizedBox(height: 16),
                        Row(mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _socialBtn(Icons.g_mobiledata_rounded),
                            const SizedBox(width: 16),
                            _socialBtn(Icons.facebook),
                          ]),
                        const SizedBox(height: 20),
                        Row(mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(loc.translate('noAccount'),
                              style: const TextStyle(color: Colors.white70,
                                fontFamily: 'Cairo', fontSize: 13)),
                            TextButton(
                              onPressed: () => context.go('/signup'),
                              child: Text(loc.translate('signUp'),
                                style: const TextStyle(
                                  color: Color(0xFFD4860B),
                                  fontFamily: 'Cairo',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                            ),
                          ]),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Text(t,
    style: const TextStyle(fontFamily: 'Cairo', fontSize: 13,
      fontWeight: FontWeight.w600, color: Colors.white));

  Widget _field({required TextEditingController controller,
      required String hint, required IconData icon}) =>
    TextFormField(
      controller: controller,
      style: const TextStyle(fontFamily: 'Cairo'),
      decoration: InputDecoration(
        hintText: hint,
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none),
        prefixIcon: Icon(icon, color: AppColors.textSecondary),
      ),
    );

  Widget _socialBtn(IconData icon) => Container(
    width: 48, height: 48,
    decoration: BoxDecoration(shape: BoxShape.circle,
      color: Colors.white.withOpacity(0.15),
      border: Border.all(color: Colors.white38)),
    child: Icon(icon, color: Colors.white, size: 26));
}
