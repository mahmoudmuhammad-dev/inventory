import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'core/theme.dart';
import 'l10n/app_localizations.dart';
import 'providers/app_state.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/auth/verification_screen.dart';
import 'screens/auth/change_password_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/inventory/inventory_screen.dart';
import 'screens/inventory/product_details_screen.dart';
import 'screens/inventory/add_edit_product_screen.dart';
import 'screens/inventory/restock_screen.dart';
import 'screens/inventory/product_history_screen.dart';
import 'screens/sales/cart_screen.dart';
import 'screens/sales/checkout_screen.dart';
import 'screens/sales/new_transaction_screen.dart';
import 'screens/history/global_history_screen.dart';
import 'screens/notifications/notifications_screen.dart';
import 'screens/analytics/analytics_screen.dart';
import 'screens/suppliers/suppliers_screen.dart';
import 'screens/suppliers/add_supplier_screen.dart';
import 'screens/categories/categories_screen.dart';
import 'screens/categories/add_category_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/profile/edit_profile_screen.dart';
import 'screens/profile/all_sections_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/settings/currency_screen.dart';
import 'screens/settings/faq_screen.dart';
import 'screens/settings/privacy_screen.dart';
import 'screens/settings/help_center_screen.dart';
import 'screens/admin/admin_users_screen.dart';
import 'screens/admin/add_staff_screen.dart';
import 'screens/error/error_screen.dart';
import 'screens/error/no_connection_screen.dart';
import 'screens/error/success_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const MzonyApp(),
    ),
  );
}

class MzonyApp extends StatelessWidget {
  const MzonyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(path: '/splash',           builder: (_, __) => const SplashScreen()),
        GoRoute(path: '/onboarding',       builder: (_, __) => const OnboardingScreen()),
        GoRoute(path: '/login',            builder: (_, __) => const LoginScreen()),
        GoRoute(path: '/signup',           builder: (_, __) => const SignupScreen()),
        GoRoute(path: '/forgot-password',  builder: (_, __) => const ForgotPasswordScreen()),
        GoRoute(path: '/verification',     builder: (_, __) => const VerificationScreen()),
        GoRoute(path: '/change-password',  builder: (_, __) => const ChangePasswordScreen()),
        ShellRoute(
          builder: (ctx, routerState, child) => MainShell(child: child),
          routes: [
            GoRoute(path: '/home',      builder: (_, __) => const HomeScreen()),
            GoRoute(path: '/inventory', builder: (_, __) => const InventoryScreen()),
            GoRoute(path: '/history',   builder: (_, __) => const GlobalHistoryScreen()),
            GoRoute(path: '/cart',      builder: (_, __) => const CartScreen()),
            GoRoute(path: '/profile',   builder: (_, __) => const ProfileScreen()),
          ],
        ),
        GoRoute(path: '/product/:id',        builder: (_, s) => ProductDetailsScreen(productId: s.pathParameters['id']!)),
        GoRoute(path: '/product-add',        builder: (_, __) => const AddEditProductScreen()),
        GoRoute(path: '/product-edit/:id',   builder: (_, s) => AddEditProductScreen(productId: s.pathParameters['id'])),
        GoRoute(path: '/restock/:id',        builder: (_, s) => RestockScreen(productId: s.pathParameters['id']!)),
        GoRoute(path: '/product-history/:id',builder: (_, s) => ProductHistoryScreen(productId: s.pathParameters['id']!)),
        GoRoute(path: '/checkout',           builder: (_, __) => const CheckoutScreen()),
        GoRoute(path: '/new-transaction/:id',builder: (_, s) => NewTransactionScreen(productId: s.pathParameters['id']!)),
        GoRoute(path: '/notifications',      builder: (_, __) => const NotificationsScreen()),
        GoRoute(path: '/analytics',          builder: (_, __) => const AnalyticsScreen()),
        GoRoute(path: '/suppliers',          builder: (_, __) => const SuppliersScreen()),
        GoRoute(path: '/add-supplier',       builder: (_, __) => const AddSupplierScreen()),
        GoRoute(path: '/categories',         builder: (_, __) => const CategoriesScreen()),
        GoRoute(path: '/add-category',       builder: (_, __) => const AddCategoryScreen()),
        GoRoute(path: '/edit-profile',       builder: (_, __) => const EditProfileScreen()),
        GoRoute(path: '/all-sections',       builder: (_, __) => const AllSectionsScreen()),
        GoRoute(path: '/settings',           builder: (_, __) => const SettingsScreen()),
        GoRoute(path: '/currency',           builder: (_, __) => const CurrencyScreen()),
        GoRoute(path: '/faq',                builder: (_, __) => const FaqScreen()),
        GoRoute(path: '/privacy',            builder: (_, __) => const PrivacyScreen()),
        GoRoute(path: '/help',               builder: (_, __) => const HelpCenterScreen()),
        GoRoute(path: '/admin/users',        builder: (_, __) => const AdminUsersScreen()),
        GoRoute(path: '/add-staff',          builder: (_, __) => const AddStaffScreen()),
        GoRoute(path: '/error',              builder: (_, __) => const ErrorScreen()),
        GoRoute(path: '/no-connection',      builder: (_, __) => const NoConnectionScreen()),
        GoRoute(path: '/success',            builder: (_, s) => SuccessScreen(message: s.uri.queryParameters['msg'])),
      ],
    );

    return MaterialApp.router(
      title: 'Mzony',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: state.themeMode,
      locale: state.locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}

// ─── Main Shell with custom NavBar ───────────────────────────────
class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final _routes = ['/home', '/history', '/home', '/cart', '/profile'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: _MzonyNavBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          setState(() => _currentIndex = i);
          if (i == 2) {
            context.go('/home');
          } else {
            context.go(_routes[i]);
          }
        },
      ),
    );
  }
}

class _MzonyNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _MzonyNavBar({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68 + MediaQuery.of(context).padding.bottom,
      decoration: BoxDecoration(
        color: const Color(0xFF2C1507),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.3),
            blurRadius: 12, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(icon: Icons.inventory_2_outlined,  activeIcon: Icons.inventory_2,  index: 0, current: currentIndex, onTap: onTap),
            _NavItem(icon: Icons.history_outlined,       activeIcon: Icons.history,       index: 1, current: currentIndex, onTap: onTap),
            // Center home button
            GestureDetector(
              onTap: () => onTap(2),
              child: Container(
                width: 52, height: 52,
                decoration: BoxDecoration(
                  color: currentIndex == 2
                    ? const Color(0xFFD4860B)
                    : const Color(0xFF4A2008),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFD4860B).withOpacity(0.4), width: 2),
                  boxShadow: currentIndex == 2 ? [
                    BoxShadow(color: const Color(0xFFD4860B).withOpacity(0.4),
                      blurRadius: 12, spreadRadius: 2),
                  ] : [],
                ),
                child: Icon(Icons.home_rounded, color: Colors.white, size: 26),
              ),
            ),
            _NavItem(icon: Icons.shopping_cart_outlined, activeIcon: Icons.shopping_cart, index: 3, current: currentIndex, onTap: onTap),
            _NavItem(icon: Icons.person_outline,         activeIcon: Icons.person,         index: 4, current: currentIndex, onTap: onTap),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final int index;
  final int current;
  final ValueChanged<int> onTap;
  const _NavItem({required this.icon, required this.activeIcon,
    required this.index, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = index == current;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap(index),
      child: SizedBox(
        width: 52, height: 52,
        child: Center(
          child: Icon(
            active ? activeIcon : icon,
            color: active ? const Color(0xFFD4860B) : Colors.white54,
            size: 24,
          ),
        ),
      ),
    );
  }
}
