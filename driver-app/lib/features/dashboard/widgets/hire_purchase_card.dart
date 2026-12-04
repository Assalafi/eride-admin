import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/parsers.dart';
import '../../../shared/widgets/card_surface.dart';

/// Progress card for a driver's vehicle payment plan.
class HirePurchaseCard extends StatelessWidget {
  const HirePurchaseCard({super.key, required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final progress = (asDouble(data['progress_percentage']) / 100)
        .clamp(0.0, 1.0)
        .toDouble();
    final days = data['estimated_payment_days_remaining'] ??
        data['payments_remaining'] ??
        0;

    return CardSurface(
      padding: const EdgeInsets.all(7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 35,
              height: 35,
              decoration: BoxDecoration(
                color: const Color(0xFFDDF8E9),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(Icons.directions_car_filled_rounded,
                  color: Color(0xFF087B47), size: 21),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Vehicle payment plan',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 12,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'See what you have paid and what is left',
                    style: TextStyle(
                        color: AppColors.muted, fontSize: 10, height: 1.1),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: AppColors.navy, size: 23),
          ]),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: const Color(0xFFE9EBF3),
              color: const Color(0xFF0BAA4B),
            ),
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 12) / 3;
              return Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  SizedBox(
                    width: width,
                    child: _MiniValue(
                      label: 'Remaining',
                      value: money(asDouble(data['total_balance'])),
                      icon: Icons.savings_rounded,
                      color: const Color(0xFF10A94D),
                      background: const Color(0xFFEAFBF1),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _MiniValue(
                      label: 'Paid so far',
                      value: money(asDouble(data['total_paid'])),
                      icon: Icons.account_balance_wallet_outlined,
                      color: const Color(0xFF13B6B3),
                      background: const Color(0xFFEAF9FC),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _MiniValue(
                      label: 'Estimated days left',
                      value: '$days',
                      icon: Icons.calendar_month_outlined,
                      color: const Color(0xFFE99300),
                      background: const Color(0xFFFFF7E9),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MiniValue extends StatelessWidget {
  const _MiniValue({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 17),
            const SizedBox(width: 5),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.muted, fontSize: 8, height: 1.05),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.navyDark,
                      fontSize: 10,
                      height: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
