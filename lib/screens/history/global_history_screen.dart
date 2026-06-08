import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';

// ─── Global History ───────────────────────────────────────────────
class GlobalHistoryScreen extends StatefulWidget {
  const GlobalHistoryScreen({super.key});
  @override
  State<GlobalHistoryScreen> createState() => _GlobalHistoryScreenState();
}

class _GlobalHistoryScreenState extends State<GlobalHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(loc.translate('recentActivityTitle')),
          bottom: TabBar(
            controller: _tabs,
            labelColor: AppColors.accentLight,
            unselectedLabelColor: Colors.white60,
            indicatorColor: AppColors.accentLight,
            labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 13),
            tabs: [
              Tab(text: loc.translate('all')),
              Tab(text: loc.translate('sales')),
              Tab(text: loc.translate('purchases')),
              Tab(text: loc.translate('adjustments')),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {},
            ),
          ],
        ),
        body: TabBarView(
          controller: _tabs,
          children: [
            _LogList(logs: state.activityLogs),
            _LogList(logs: state.activityLogs
                .where((l) => l.type == ActivityType.sale).toList()),
            _LogList(logs: state.activityLogs
                .where((l) => l.type == ActivityType.restock).toList()),
            _LogList(logs: state.activityLogs
                .where((l) => l.type == ActivityType.adjustment).toList()),
          ],
        ),
      ),
    );
  }
}

class _LogList extends StatelessWidget {
  final List<ActivityLog> logs;
  const _LogList({required this.logs});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    if (logs.isEmpty) {
      return Center(child: Text(loc.translate('allCaughtUp')));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: logs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _LogTile(log: logs[i]),
    );
  }
}

class _LogTile extends StatelessWidget {
  final ActivityLog log;
  const _LogTile({required this.log});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    bool isOut = log.type == ActivityType.sale;
    Color color = isOut ? AppColors.error : AppColors.success;
    if (log.type == ActivityType.adjustment) color = AppColors.accent;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle,
              color: color.withOpacity(0.12)),
            child: Icon(
              log.type == ActivityType.sale ? Icons.remove_circle_outline
                  : log.type == ActivityType.restock ? Icons.add_circle_outline
                  : Icons.edit_outlined,
              color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(log.productName, style: Theme.of(context).textTheme.titleSmall),
              if (log.performedBy != null)
                Text('by ${log.performedBy}',
                  style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.textHint)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            if (log.price != null)
              Text('${isOut ? "+" : "-"}\$${(log.price! * log.quantity).toStringAsFixed(2)}',
                style: TextStyle(color: color, fontFamily: 'Cairo',
                  fontSize: 14, fontWeight: FontWeight.w700)),
            Text(_timeAgo(log.timestamp),
              style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.textHint)),
          ]),
        ],
      ),
    );
  }

  String _timeAgo(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

// ─── Notifications Screen ─────────────────────────────────────────
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);
    final unread = state.notifications.where((n) => !n.isRead).toList();
    final read = state.notifications.where((n) => n.isRead).toList();

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Row(children: [
            Text(loc.translate('notifications')),
            const SizedBox(width: 8),
            if (state.unreadCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(10)),
                child: Text('${state.unreadCount} New',
                  style: const TextStyle(fontSize: 11, fontFamily: 'Cairo',
                    color: AppColors.primaryDark, fontWeight: FontWeight.w700)),
              ),
          ]),
          actions: [
            TextButton(
              onPressed: state.markAllRead,
              child: Text(loc.translate('clearAll'),
                style: const TextStyle(color: Colors.white70, fontFamily: 'Cairo', fontSize: 12)),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (unread.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text('${loc.translate("unreadAlerts")} ▾',
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 13,
                    fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              ),
              ...unread.map((n) => _NotifTile(notif: n)),
              const SizedBox(height: 16),
            ],
            if (read.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(loc.translate('earlier'),
                  style: const TextStyle(fontFamily: 'Cairo', fontSize: 13,
                    fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              ),
              ...read.map((n) => _NotifTile(notif: n)),
            ],
            if (state.notifications.isEmpty)
              Center(child: Text(loc.translate('allCaughtUp'),
                style: Theme.of(context).textTheme.bodyMedium)),
            if (state.notifications.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(loc.translate('allCaughtUp'),
                    style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.textHint)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NotifTile extends StatelessWidget {
  final AppNotification notif;
  const _NotifTile({required this.notif});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    switch (notif.type) {
      case NotificationType.lowStock:
        icon = Icons.warning_amber_outlined; color = AppColors.warning;
        break;
      case NotificationType.newOrder:
        icon = Icons.shopping_bag_outlined; color = AppColors.primary;
        break;
      case NotificationType.restock:
        icon = Icons.inventory_2_outlined; color = AppColors.success;
        break;
      case NotificationType.delivery:
        icon = Icons.local_shipping_outlined; color = AppColors.accent;
        break;
      default:
        icon = Icons.settings_outlined; color = AppColors.textSecondary;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: notif.isRead
            ? Theme.of(context).cardTheme.color
            : AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(shape: BoxShape.circle,
              color: color.withOpacity(0.12)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(notif.title, style: Theme.of(context).textTheme.titleSmall),
              Text(notif.body, style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textSecondary)),
            ]),
          ),
          Text(_timeAgo(notif.time),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textHint)),
        ],
      ),
    );
  }

  String _timeAgo(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    return '${diff.inDays}d';
  }
}

// ─── Analytics Screen ─────────────────────────────────────────────
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _period = 'last7Days';

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final loc = AppLocalizations.of(context);

    return Directionality(
      textDirection: loc.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(loc.translate('analytics'))),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Period selector
              Row(
                children: [
                  _periodBtn(loc.translate('last7Days'), 'last7Days'),
                  const SizedBox(width: 8),
                  _periodBtn(loc.translate('allTime'), 'allTime'),
                  const SizedBox(width: 8),
                  _periodBtn(loc.translate('last30Days'), 'last30Days'),
                ],
              ),
              const SizedBox(height: 20),
              // Revenue
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(loc.translate('totalRevenue'),
                          style: const TextStyle(color: Colors.white70,
                            fontFamily: 'Cairo', fontSize: 13)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8)),
                          child: const Text('+12%',
                            style: TextStyle(color: Color(0xFF66BB6A),
                              fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    Text('\$${state.salesToday.toStringAsFixed(2)}',
                      style: const TextStyle(color: Colors.white,
                        fontFamily: 'Cairo', fontSize: 32, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Stats grid
              Row(children: [
                Expanded(child: _StatCard(
                  icon: Icons.shopping_bag_outlined,
                  label: loc.translate('itemsSold'),
                  value: '158',
                  trend: '+18% vs last week',
                  positive: true,
                )),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(
                  icon: Icons.inventory_2_outlined,
                  label: loc.translate('inStockCount'),
                  value: '842',
                  trend: 'Always',
                  positive: true,
                )),
              ]),
              const SizedBox(height: 20),
              // Sales trend placeholder
              Text(loc.translate('salesTrend'),
                style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              Container(
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Expanded(
                        child: CustomPaint(
                          size: const Size(double.infinity, 100),
                          painter: _ChartPainter(),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: ['Mon','Tue','Wed','Thu','Fri','Sat','Sun']
                          .map((d) => Text(d, style: const TextStyle(
                            color: Colors.white54, fontSize: 10, fontFamily: 'Cairo')))
                          .toList(),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Best selling
              Text(loc.translate('bestSellingItems'),
                style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ...['Headlights', 'Brake Pads', 'Air Filters', 'Car Battery']
                  .asMap().entries.map((e) => _BestSellerTile(
                    rank: e.key + 1,
                    name: e.value,
                    units: (80 - e.key * 12).toString(),
                    loc: loc,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _periodBtn(String label, String key) => GestureDetector(
    onTap: () => setState(() => _period = key),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _period == key ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _period == key ? AppColors.primary : AppColors.divider),
      ),
      child: Text(label, style: TextStyle(
        fontFamily: 'Cairo', fontSize: 11,
        color: _period == key ? Colors.white : AppColors.textSecondary,
        fontWeight: _period == key ? FontWeight.w600 : FontWeight.w400)),
    ),
  );
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String trend;
  final bool positive;

  const _StatCard({
    required this.icon, required this.label,
    required this.value, required this.trend, required this.positive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
          Text(label, style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(trend, style: TextStyle(
            color: positive ? AppColors.success : AppColors.error,
            fontSize: 10, fontFamily: 'Cairo')),
        ],
      ),
    );
  }
}

class _BestSellerTile extends StatelessWidget {
  final int rank;
  final String name;
  final String units;
  final AppLocalizations loc;

  const _BestSellerTile({
    required this.rank, required this.name,
    required this.units, required this.loc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(shape: BoxShape.circle,
            color: AppColors.accentLight.withOpacity(0.2)),
          child: Center(child: Text('🏆',
            style: const TextStyle(fontSize: 16))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: Theme.of(context).textTheme.titleSmall),
            Text('$units ${loc.translate("unitsSold")}',
              style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textSecondary)),
          ],
        )),
        Text('#$rank', style: const TextStyle(
          fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w700,
          color: AppColors.accent)),
      ]),
    );
  }
}

class _ChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accentLight
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final points = [0.7, 0.5, 0.8, 0.4, 0.9, 0.6, 0.75];
    final path = Path();
    for (int i = 0; i < points.length; i++) {
      final x = size.width * i / (points.length - 1);
      final y = size.height * (1 - points[i]);
      if (i == 0) path.moveTo(x, y);
      else {
        final prevX = size.width * (i - 1) / (points.length - 1);
        final prevY = size.height * (1 - points[i - 1]);
        path.cubicTo(
          prevX + 15, prevY, x - 15, y, x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
