import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/parsers.dart';
import '../../../shared/widgets/card_surface.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/section_heading.dart';
import '../../../shared/widgets/status_icon.dart';

/// Dashboard panel listing the driver's latest daily payments.
class RecentRemittancesCard extends StatelessWidget {
  const RecentRemittancesCard({
    super.key,
    required this.items,
    required this.onViewAll,
    this.showHeading = true,
  });

  final List<dynamic> items;
  final VoidCallback onViewAll;
  final bool showHeading;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHeading) ...[
            SectionHeading(
              title: 'Recent daily payments',
              trailing: TextButton(
                onPressed: onViewAll,
                child: const Text('View all'),
              ),
            ),
            const SizedBox(height: 8),
          ],
          CardSurface(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: items.isEmpty
                ? const EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No daily payments yet',
                    message: 'Your daily payments will appear here.',
                  )
                : Column(
                    children: [
                      for (var index = 0; index < items.length; index++)
                        _RemittanceSummaryRow(
                          item: asMap(items[index]),
                          last: index == items.length - 1,
                        ),
                    ],
                  ),
          ),
        ],
      );
}

class _RemittanceSummaryRow extends StatelessWidget {
  const _RemittanceSummaryRow({required this.item, required this.last});

  final Map<String, dynamic> item;
  final bool last;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 2),
        decoration: BoxDecoration(
          border: last
              ? null
              : const Border(bottom: BorderSide(color: AppColors.stroke)),
        ),
        child: Row(children: [
          StatusIcon(
              status: (item['status'] ?? 'pending').toString(), size: 28),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['created_date']?.toString() ?? 'Daily payment',
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 11,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  paymentStatusLabel((item['status'] ?? 'pending').toString()),
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 9,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
          Text(
            money(asDouble(item['amount'])),
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ]),
      );
}
