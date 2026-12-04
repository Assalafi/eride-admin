import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/auth_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/parsers.dart';
import '../../shared/widgets/error_card.dart';
import '../../shared/widgets/loading_cards.dart';
import '../shell/shell_controller.dart';
import 'widgets/hire_purchase_card.dart';
import 'widgets/quick_actions.dart';
import 'widgets/recent_remittances_card.dart';
import 'widgets/remittance_hero.dart';

const _green = Color(0xFF078C62);
const _deepGreen = Color(0xFF005943);
const _page = Color(0xFFF8FAFB);

/// Driver home dashboard, laid out to surface today's payment and progress.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() => ApiClient.instance
      .get('driver/dashboard')
      .then((response) => asMap(response['data']));

  Future<void> _refresh() async {
    final future = _load();
    setState(() => _future = future);
    await future;
  }

  Future<void> _showUpdates() async {
    try {
      final data = await _future;
      if (!mounted) return;
      final pending =
          _count(asMap(data['remittance_summary'])['pending_count']);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(pending == 0
              ? 'No payments are waiting. Your account is up to date.'
              : '$pending payment${pending == 1 ? '' : 's'} waiting. Review them below.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to load account updates.')),
      );
    }
  }

  void _openPayments({int segment = 0, String remittanceFilter = 'due'}) =>
      context.read<ShellController>().openPayments(
            segment: segment,
            remittanceFilter: remittanceFilter,
          );

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final firstName = auth.displayName.trim().split(' ').first;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: _page,
        body: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: _page)),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 220,
              child: CustomPaint(painter: _DashboardBackdropPainter()),
            ),
            SafeArea(
              bottom: false,
              child: RefreshIndicator(
                color: _green,
                onRefresh: _refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(17, 6, 17, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DashboardTopBar(
                            name: auth.displayName,
                            onProfile: () => context
                                .read<ShellController>()
                                .selectTab(ShellController.profileIndex),
                            onNotifications: _showUpdates,
                          ),
                          const SizedBox(height: 10),
                          _Greeting(name: firstName),
                          const SizedBox(height: 9),
                          FutureBuilder<Map<String, dynamic>>(
                            future: _future,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const LoadingCards();
                              }
                              if (snapshot.hasError) {
                                return ErrorCard(
                                  message: 'Please try again in a moment.',
                                  onRetry: _refresh,
                                );
                              }

                              final data =
                                  snapshot.data ?? const <String, dynamic>{};
                              final daily = asMap(data['daily_balance']);
                              final summary = asMap(data['remittance_summary']);
                              final totals = asMap(data['total_counts']);
                              final hirePurchase = asMap(data['hire_purchase']);
                              final next = asMap(data['next_remittance']);
                              final recent = asList(data['recent_remittances']);
                              final minimumDue = asDouble(
                                  next['minimum_amount'] ??
                                      daily['balance'] ??
                                      daily['required']);
                              final hasDue = next.isNotEmpty;
                              final paid = _count(summary['paid_count'] ??
                                  totals['paid_remittances']);
                              final pending = _count(summary['pending_count']);
                              final rejected = _count(
                                summary['rejected_count'] ??
                                    (_count(summary['total_count']) -
                                            paid -
                                            pending)
                                        .clamp(0, 1 << 30),
                              );

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RemittanceHero(
                                    minimumDue: minimumDue,
                                    hasDue: hasDue,
                                    onPay:
                                        hasDue ? () => _openPayments() : null,
                                  ),
                                  const SizedBox(height: 7),
                                  _PaymentCounts(
                                    paid: paid,
                                    pending: pending,
                                    rejected: rejected,
                                  ),
                                  if (hirePurchase['has_active_contract'] ==
                                      true) ...[
                                    const SizedBox(height: 10),
                                    _DashboardSectionHeading(
                                      title: 'Your vehicle plan',
                                      trailing: _ProgressPill(
                                        progress: (asDouble(hirePurchase[
                                                    'progress_percentage']) /
                                                100)
                                            .clamp(0.0, 1.0)
                                            .toDouble(),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    HirePurchaseCard(data: hirePurchase),
                                  ],
                                  const SizedBox(height: 9),
                                  _DashboardSectionHeading(
                                    title: 'Recent daily payments',
                                    trailing: TextButton(
                                      onPressed: () => _openPayments(),
                                      style: TextButton.styleFrom(
                                        foregroundColor: _green,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 4),
                                        minimumSize: const Size(48, 32),
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      child: const Text('View all'),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  RecentRemittancesCard(
                                    items: recent.take(3).toList(),
                                    onViewAll: () => _openPayments(),
                                    showHeading: false,
                                  ),
                                  const SizedBox(height: 9),
                                  const _DashboardSectionHeading(
                                      title: 'Quick Links'),
                                  const SizedBox(height: 7),
                                  QuickActions(actions: [
                                    QuickAction(
                                      icon: Icons.payments_outlined,
                                      label: 'Pay',
                                      onTap: () => _openPayments(),
                                    ),
                                    QuickAction(
                                      icon: Icons.directions_car_outlined,
                                      label: 'Vehicle',
                                      onTap: () => context
                                          .read<ShellController>()
                                          .openVehicle(),
                                    ),
                                    QuickAction(
                                      icon: Icons.calendar_month_outlined,
                                      label: 'OPay payments',
                                      onTap: () => _openPayments(segment: 1),
                                    ),
                                    QuickAction(
                                      icon: Icons.receipt_long_outlined,
                                      label: 'Payments made',
                                      onTap: () => _openPayments(
                                        remittanceFilter: 'paid',
                                      ),
                                    ),
                                  ]),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static int _count(dynamic value) => int.tryParse('$value') ?? 0;
}

class _DashboardTopBar extends StatelessWidget {
  const _DashboardTopBar({
    required this.name,
    required this.onProfile,
    required this.onNotifications,
  });

  final String name;
  final VoidCallback onProfile;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          ColorFiltered(
            colorFilter: const ColorFilter.matrix([
              1,
              0,
              0,
              0,
              0,
              0,
              1,
              0,
              0,
              0,
              0,
              0,
              1,
              0,
              0,
              -.6667,
              -.6667,
              -.6667,
              2,
              0,
            ]),
            child: Image.asset(
              'assets/images/logo.png',
              width: 42,
              height: 42,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 8),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'eRide',
                style: TextStyle(
                  color: AppColors.navyDark,
                  fontSize: 21,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.7,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'D R I V E R',
                style: TextStyle(
                  color: _green,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
            ],
          ),
          const Spacer(),
          Material(
            color: Colors.white.withValues(alpha: .9),
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onNotifications,
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.notifications_none_rounded,
                    color: _deepGreen, size: 22),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: _green,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onProfile,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 42,
                height: 42,
                child: Center(
                  child: Text(
                    initialsOf(name),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: const TextStyle(
                color: AppColors.navyDark,
                fontSize: 20,
                height: 1.08,
                fontWeight: FontWeight.w800,
                letterSpacing: -.5,
              ),
              children: [
                TextSpan(text: 'Good ${partOfDay()},\n'),
                TextSpan(
                  text: name,
                  style: const TextStyle(color: _deepGreen),
                ),
                const TextSpan(text: ' 👋'),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            todayLabel(),
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
}

class _PaymentCounts extends StatelessWidget {
  const _PaymentCounts({
    required this.paid,
    required this.pending,
    required this.rejected,
  });

  final int paid;
  final int pending;
  final int rejected;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: _PaymentCountCard(
              count: paid,
              label: 'Paid',
              icon: Icons.check_rounded,
              color: const Color(0xFF0BAA4B),
              background: const Color(0xFFF4FCF7),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: _PaymentCountCard(
              count: pending,
              label: 'Waiting',
              icon: Icons.schedule_rounded,
              color: const Color(0xFFEF9B00),
              background: const Color(0xFFFFFAF1),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: _PaymentCountCard(
              count: rejected,
              label: 'Not approved',
              icon: Icons.close_rounded,
              color: const Color(0xFFEF4452),
              background: const Color(0xFFFFF5F5),
            ),
          ),
        ],
      );
}

class _PaymentCountCard extends StatelessWidget {
  const _PaymentCountCard({
    required this.count,
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
  });

  final int count;
  final String label;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minHeight: 47),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: .12)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0A12283F), blurRadius: 10, offset: Offset(0, 3))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 29,
              height: 29,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$count',
                      style: const TextStyle(
                          color: AppColors.navyDark,
                          fontSize: 15,
                          height: 1,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 10,
                          height: 1,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _DashboardSectionHeading extends StatelessWidget {
  const _DashboardSectionHeading({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 4,
            height: 17,
            decoration: BoxDecoration(
              color: const Color(0xFF13A85A),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.navyDark,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                letterSpacing: -.2,
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      );
}

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              value: progress.clamp(0, 1).toDouble(),
              strokeWidth: 3,
              backgroundColor: const Color(0xFFDDF3E8),
              color: const Color(0xFF07983F),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${(progress.clamp(0.0, 1.0) * 100).toStringAsFixed(0)}% paid',
            style: const TextStyle(
                color: Color(0xFF07983F),
                fontSize: 11,
                fontWeight: FontWeight.w700),
          ),
        ],
      );
}

class _DashboardBackdropPainter extends CustomPainter {
  const _DashboardBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final wash = Path()
      ..moveTo(0, h * .08)
      ..cubicTo(w * .28, h * .02, w * .46, h * .20, w * .7, h * .02)
      ..cubicTo(w * .83, -h * .03, w * .95, h * .01, w, h * .06)
      ..lineTo(w, h * .84)
      ..cubicTo(w * .74, h * .72, w * .38, h * .99, 0, h * .88)
      ..close();
    canvas.drawPath(
      wash,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFAFCFB), Color(0xFFDDF8EC), Color(0xFFF8FAFB)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ).createShader(Offset.zero & size),
    );

    final buildings = Paint()
      ..color = const Color(0xFF36D99A).withValues(alpha: .2);
    const heights = [.18, .24, .2, .31, .23, .41, .26, .33, .19];
    for (var i = 0; i < heights.length; i++) {
      final x = w * (.54 + i * .058);
      final bw = w * .037;
      final bh = h * heights[i];
      final top = h * .67 - bh;
      canvas.drawRect(Rect.fromLTWH(x, top, bw, bh), buildings);
      if (i == 5 || i == 7) {
        final roof = Path()
          ..moveTo(x - 1, top)
          ..lineTo(x + bw / 2, top - h * .025)
          ..lineTo(x + bw + 1, top)
          ..close();
        canvas.drawPath(roof, buildings);
      }
    }

    final foreground = Path()
      ..moveTo(0, h * .93)
      ..cubicTo(w * .25, h * .84, w * .54, h * .92, w, h * .55)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      foreground,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00CFF7E6), Color(0x66A4EED0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _DashboardBackdropPainter oldDelegate) => false;
}
