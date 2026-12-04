import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

const _heroGreen = Color(0xFF006B4A);

/// Compact green card showing today's minimum payment and a clear action.
class RemittanceHero extends StatelessWidget {
  const RemittanceHero({
    super.key,
    required this.minimumDue,
    required this.hasDue,
    required this.onPay,
  });

  final double minimumDue;
  final bool hasDue;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final textWidth = (constraints.maxWidth * .76).clamp(210.0, 330.0);
          final carWidth = (constraints.maxWidth * .39).clamp(132.0, 188.0);
          return Container(
            height: 152,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_heroGreen, Color(0xFF008C5B), Color(0xFF006143)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(19),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x26005D42),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -18,
                  top: 2,
                  width: 218,
                  height: 122,
                  child: CustomPaint(painter: _HeroSkylinePainter()),
                ),
                Positioned(
                  right: -2,
                  bottom: 53,
                  width: carWidth,
                  height: 82,
                  child: Image.asset(
                    'assets/images/login-car.png',
                    fit: BoxFit.contain,
                    alignment: Alignment.centerRight,
                  ),
                ),
                Positioned(
                  left: 17,
                  top: 14,
                  width: textWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Flexible(
                            child: Text(
                              "Today's payment",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .13),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle_rounded,
                                    color: Color(0xFF6EF0A0), size: 13),
                                SizedBox(width: 4),
                                Text(
                                  'Today',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          hasDue ? money(minimumDue) : 'All caught up',
                          maxLines: 1,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            height: 1.12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(Icons.calendar_month_rounded,
                              color: Color(0xFFD3F3E7), size: 14),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              hasDue
                                  ? "Today's minimum payment"
                                  : 'No payment due today',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFD3F3E7),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 17,
                  right: 17,
                  bottom: 11,
                  height: 36,
                  child: FilledButton.icon(
                    onPressed: onPay,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFF8FFFB),
                      foregroundColor: _heroGreen,
                      disabledBackgroundColor:
                          Colors.white.withValues(alpha: .72),
                      disabledForegroundColor: _heroGreen.withValues(alpha: .6),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      textStyle: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('Pay today’s amount'),
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class _HeroSkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4BE09B).withValues(alpha: .34);
    const heights = [.27, .44, .36, .62, .42, .72, .5, .6, .32];
    for (var i = 0; i < heights.length; i++) {
      final width = size.width * .085;
      final x = size.width * (.08 + i * .105);
      final height = size.height * heights[i];
      final top = size.height * .92 - height;
      canvas.drawRect(Rect.fromLTWH(x, top, width, height), paint);
      if (i == 5 || i == 7) {
        final roof = Path()
          ..moveTo(x, top)
          ..lineTo(x + width / 2, top - size.height * .09)
          ..lineTo(x + width, top)
          ..close();
        canvas.drawPath(roof, paint);
      }
    }
    canvas.drawOval(
      Rect.fromLTWH(size.width * .03, size.height * .78, size.width * .98,
          size.height * .25),
      Paint()..color = const Color(0xFF42D890).withValues(alpha: .48),
    );
  }

  @override
  bool shouldRepaint(covariant _HeroSkylinePainter oldDelegate) => false;
}
