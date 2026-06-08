import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting(AppLocalizations loc) {
    final h = DateTime.now().hour;
    if (h < 12) return loc.translate('goodMorning');
    if (h < 17) return loc.translate('goodAfternoon');
    return loc.translate('goodEvening');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc   = AppLocalizations.of(context);
    final user  = state.currentUser;

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFFFF8EE),
        body: CustomScrollView(
          slivers: [
            // ── Header (dark brown) ──────────────────────────────
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF2C1507),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(24)),
                ),
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 12,
                  left: 20, right: 20, bottom: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top row
                    Row(children: [
                      CircleAvatar(radius: 22,
                        backgroundColor: AppColors.primaryLight,
                        child: const Icon(Icons.person, color: Colors.white)),
                      const SizedBox(width: 12),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Thursday, ${DateTime.now().day} ${_month(DateTime.now().month)}',
                            style: const TextStyle(color: Colors.white54,
                              fontSize: 11, fontFamily: 'Cairo')),
                          Text(
                            '${_greeting(loc)} ${user?.name.split(' ').first ?? ''}',
                            style: const TextStyle(color: Colors.white,
                              fontSize: 18, fontWeight: FontWeight.w700,
                              fontFamily: 'Cairo')),
                        ],
                      )),
                      // Bell
                      Stack(children: [
                        IconButton(
                          icon: const Icon(Icons.notifications_outlined,
                            color: Colors.white),
                          onPressed: () => context.push('/notifications'),
                        ),
                        if (state.unreadCount > 0)
                          Positioned(right: 8, top: 8,
                            child: Container(width: 8, height: 8,
                              decoration: const BoxDecoration(
                                color: Color(0xFFD4860B),
                                shape: BoxShape.circle))),
                      ]),
                      IconButton(
                        icon: const Icon(Icons.settings_outlined,
                          color: Colors.white),
                        onPressed: () => context.push('/settings'),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    // Sales card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(loc.translate('salesToday'),
                                style: const TextStyle(color: Colors.white60,
                                  fontSize: 12, fontFamily: 'Cairo')),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2E7D32).withOpacity(0.25),
                                  borderRadius: BorderRadius.circular(8)),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.arrow_upward,
                                      color: Color(0xFF66BB6A), size: 12),
                                    Text('19%', style: TextStyle(
                                      color: Color(0xFF66BB6A), fontSize: 11,
                                      fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
                                  ]),
                              ),
                            ]),
                          const SizedBox(height: 6),
                          Text(
                            '${state.currencySymbol}${state.salesToday.toStringAsFixed(2)}',
                            style: const TextStyle(color: Colors.white,
                              fontSize: 28, fontWeight: FontWeight.w700,
                              fontFamily: 'Cairo')),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${loc.translate("activity")}  •  '
                                '${loc.translate("totalOrders")}: ${state.totalOrders}',
                                style: const TextStyle(color: Colors.white54,
                                  fontSize: 11, fontFamily: 'Cairo')),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(8)),
                                child: const Text('+3', style: TextStyle(
                                  color: Colors.white70, fontSize: 11,
                                  fontFamily: 'Cairo'))),
                            ]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Body ─────────────────────────────────────────────
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([

                  // Quick Actions
                  _sectionRow(context, loc.translate('quickActions'), () {}),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12, mainAxisSpacing: 12,
                    childAspectRatio: 1.35,
                    children: [
                      _QuickCard(
                        label: loc.translate('createProduct'),
                        icon: Icons.add_box_outlined,
                        bgColor: const Color(0xFF4A2008),
                        onTap: () => context.push('/product-add'),
                      ),
                      _QuickCard(
                        label: loc.translate('viewAllProducts'),
                        icon: Icons.inventory_2_outlined,
                        bgColor: const Color(0xFF6D4C41),
                        onTap: () => context.go('/inventory'),
                      ),
                      _QuickCard(
                        label: loc.translate('cart'),
                        icon: Icons.shopping_cart_outlined,
                        bgColor: const Color(0xFF8B2500),
                        onTap: () => context.go('/cart'),
                      ),
                      _QuickCard(
                        label: loc.translate('viewReports'),
                        icon: Icons.bar_chart_outlined,
                        bgColor: const Color(0xFF3E2723),
                        onTap: () => context.push('/analytics'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  // Insights
                  _sectionRow(context, loc.translate('insights'), () {}),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 110,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _InsightCard(
                          tag: loc.translate('topItem'),
                          title: 'Brake Pads',
                          subtitle: '50 ${loc.translate("soldToday")}',
                          isPositive: true,
                          tagColor: const Color(0xFFD4860B),
                        ),
                        const SizedBox(width: 12),
                        _InsightCard(
                          tag: loc.translate('lowStock'),
                          title: loc.translate('itemsNeed'),
                          subtitle: '3 items',
                          isPositive: false,
                          tagColor: AppColors.error,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  // Recent Activity
                  _sectionRow(context, loc.translate('recentActivity'), () {}),
                  const SizedBox(height: 12),
                  ...state.activityLogs.take(5)
                    .map((log) => _ActivityTile(log: log)),

                  const SizedBox(height: 16),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionRow(BuildContext ctx, String title, VoidCallback more) {
    final loc = AppLocalizations.of(ctx);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontFamily: 'Cairo',
          fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF2C1507))),
        TextButton(
          onPressed: more,
          child: Text(loc.translate('viewAll'),
            style: const TextStyle(color: Color(0xFFD4860B),
              fontSize: 12, fontFamily: 'Cairo')),
        ),
      ],
    );
  }

  String _month(int m) => ['Jan','Feb','Mar','Apr','May','Jun',
    'Jul','Aug','Sep','Oct','Nov','Dec'][m-1];
}

// ── Quick Action Card ─────────────────────────────────────────────
class _QuickCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color bgColor;
  final VoidCallback onTap;
  const _QuickCard({required this.label, required this.icon,
    required this.bgColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
            Text(label, style: const TextStyle(color: Colors.white,
              fontFamily: 'Cairo', fontSize: 13,
              fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ── Insight Card ──────────────────────────────────────────────────
class _InsightCard extends StatelessWidget {
  final String tag, title, subtitle;
  final bool isPositive;
  final Color tagColor;
  const _InsightCard({required this.tag, required this.title,
    required this.subtitle, required this.isPositive, required this.tagColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8D5B7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: tagColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(6)),
            child: Text(tag, style: TextStyle(color: tagColor,
              fontSize: 10, fontFamily: 'Cairo', fontWeight: FontWeight.w600)),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontFamily: 'Cairo',
            fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Row(children: [
            Icon(
              isPositive ? Icons.check_circle_outline : Icons.warning_amber_outlined,
              size: 13,
              color: isPositive ? AppColors.success : AppColors.error),
            const SizedBox(width: 4),
            Text(subtitle, style: TextStyle(
              color: isPositive ? AppColors.success : AppColors.error,
              fontSize: 11, fontFamily: 'Cairo')),
          ]),
        ],
      ),
    );
  }
}

// ── Activity Tile ────────────────────────────────────────────────
class _ActivityTile extends StatelessWidget {
  final ActivityLog log;
  const _ActivityTile({required this.log});

  @override
  Widget build(BuildContext context) {
    Color iconColor;
    IconData iconData;

    switch (log.type) {
      case ActivityType.sale:
        iconColor = AppColors.error; iconData = Icons.remove_circle_outline; break;
      case ActivityType.restock:
        iconColor = AppColors.success; iconData = Icons.add_circle_outline; break;
      default:
        iconColor = AppColors.accent; iconData = Icons.edit_outlined;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8D5B7)),
      ),
      child: Row(children: [
        Container(width: 36, height: 36,
          decoration: BoxDecoration(shape: BoxShape.circle,
            color: iconColor.withOpacity(0.1)),
          child: Icon(iconData, color: iconColor, size: 18)),
        const SizedBox(width: 12),
        Expanded(child: Text(
          log.type == ActivityType.restock
            ? 'Stock In: ${log.quantity}x ${log.productName}'
            : log.type == ActivityType.adjustment
              ? 'Updated: ${log.productName}'
              : log.productName,
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 13,
            fontWeight: FontWeight.w500))),
        Text(_ago(log.timestamp),
          style: const TextStyle(fontFamily: 'Cairo', fontSize: 11,
            color: AppColors.textHint)),
      ]),
    );
  }

  String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24)   return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }
}
