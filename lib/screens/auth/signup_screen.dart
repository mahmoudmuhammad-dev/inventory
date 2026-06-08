import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _usernameCtrl = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  bool _o1 = true, _o2 = true;
  bool _loading = false;

  void _signup() async {
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    context.go('/verification');
  }

  @override
  void dispose() {
    _usernameCtrl.dispose(); _emailCtrl.dispose();
    _passCtrl.dispose(); _confirmCtrl.dispose();
    super.dispose();
  }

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
            Image.asset('assets/images/signup_bg.png', fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                Container(color: const Color(0xFF5C3D1E))),

            Column(children: [
              // Top brown area
              Container(
                width: double.infinity,
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 28,
                  bottom: 20,
                ),
                color: const Color(0xFF3D1F0A).withOpacity(0.82),
                child: Column(children: [
                  Container(
                    width: 68, height: 68,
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
                            fontSize: 28, fontWeight: FontWeight.w700,
                            fontFamily: 'Cairo')))),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(loc.translate('createAccount'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 13,
                      color: Colors.white70)),
                ]),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label(loc.translate('username')),
                      const SizedBox(height: 8),
                      _field(_usernameCtrl, 'Donald Trump', Icons.person_outline),
                      const SizedBox(height: 14),
                      _label(loc.translate('email')),
                      const SizedBox(height: 8),
                      _field(_emailCtrl, 'hello@example.com', Icons.email_outlined),
                      const SizedBox(height: 14),
                      _label(loc.translate('password')),
                      const SizedBox(height: 8),
                      _pwField(_passCtrl, _o1,
                        () => setState(() => _o1 = !_o1)),
                      const SizedBox(height: 14),
                      _label(loc.translate('confirmPassword')),
                      const SizedBox(height: 8),
                      _pwField(_confirmCtrl, _o2,
                        () => setState(() => _o2 = !_o2)),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity, height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3D1F0A),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                          onPressed: _loading ? null : _signup,
                          child: _loading
                            ? const SizedBox(width: 20, height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                            : Text(loc.translate('signup'),
                                style: const TextStyle(fontFamily: 'Cairo',
                                  fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(height: 18),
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
                      const SizedBox(height: 14),
                      Row(mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _socialBtn(Icons.g_mobiledata_rounded),
                          const SizedBox(width: 16),
                          _socialBtn(Icons.facebook),
                        ]),
                      const SizedBox(height: 14),
                      Row(mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(loc.translate('haveAccount'),
                            style: const TextStyle(color: Colors.white70,
                              fontFamily: 'Cairo', fontSize: 13)),
                          TextButton(
                            onPressed: () => context.go('/login'),
                            child: Text(loc.translate('login'),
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
            ]),
          ],
        ),
      ),
    );
  }

  Widget _label(String t) => Text(t,
    style: const TextStyle(fontFamily: 'Cairo', fontSize: 13,
      fontWeight: FontWeight.w600, color: Colors.white));

  Widget _field(TextEditingController ctrl, String hint, IconData icon) =>
    TextFormField(
      controller: ctrl,
      style: const TextStyle(fontFamily: 'Cairo'),
      decoration: InputDecoration(
        hintText: hint,
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        prefixIcon: Icon(icon, color: AppColors.textSecondary),
      ),
    );

  Widget _pwField(TextEditingController ctrl, bool obs, VoidCallback toggle) =>
    TextFormField(
      controller: ctrl, obscureText: obs,
      style: const TextStyle(fontFamily: 'Cairo'),
      decoration: InputDecoration(
        hintText: '••••••••',
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textSecondary),
        suffixIcon: IconButton(
          icon: Icon(obs ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: AppColors.textSecondary),
          onPressed: toggle),
      ),
    );

  Widget _socialBtn(IconData icon) => Container(
    width: 48, height: 48,
    decoration: BoxDecoration(shape: BoxShape.circle,
      color: Colors.white.withOpacity(0.15),
      border: Border.all(color: Colors.white38)),
    child: Icon(icon, color: Colors.white, size: 26));
}
