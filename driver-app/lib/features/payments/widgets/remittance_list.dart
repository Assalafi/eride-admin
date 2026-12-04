import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/parsers.dart';
import '../../../shared/widgets/card_surface.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_icon.dart';

/// Daily payment cards with a clear minimum amount and payment action.
class RemittanceList extends StatelessWidget {
  const RemittanceList({
    super.key,
    required this.items,
    required this.emptyTitle,
    required this.emptyMessage,
    this.onPay,
  });

  final List<dynamic> items;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<Map<String, dynamic>>? onPay;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return CardSurface(
        padding: const EdgeInsets.all(16),
        child: EmptyState(
          icon: Icons.task_alt_rounded,
          title: emptyTitle,
          message: emptyMessage,
        ),
      );
    }
    return Column(children: [
      for (final raw in items) ...[
        _RemittancePaymentCard(item: asMap(raw), onPay: onPay),
        const SizedBox(height: 9),
      ],
    ]);
  }
}

class _RemittancePaymentCard extends StatelessWidget {
  const _RemittancePaymentCard({required this.item, this.onPay});

  final Map<String, dynamic> item;
  final ValueChanged<Map<String, dynamic>>? onPay;

  @override
  Widget build(BuildContext context) {
    final status = (item['status'] ?? 'pending').toString();
    final canPay =
        onPay != null && ['pending', 'due'].contains(status.toLowerCase());
    final amount = asDouble(
        canPay ? (item['minimum_amount'] ?? item['amount']) : item['amount']);

    return CardSurface(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          StatusIcon(status: status, size: 34),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['created_date']?.toString() ?? 'Daily payment',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.navyDark,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                _StatusPill(
                  label: canPay ? 'Due' : paymentStatusLabel(status),
                  status: status,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                canPay ? 'Minimum payment' : 'Amount paid',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                money(amount),
                style: const TextStyle(
                  color: AppColors.navyDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.2,
                ),
              ),
            ],
          ),
        ]),
        if (canPay) ...[
          const SizedBox(height: 11),
          Row(children: [
            const Expanded(
              child: Text(
                'You can pay more than this minimum',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              height: 36,
              child: FilledButton.icon(
                onPressed: () => onPay!(item),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF078C62),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text(
                  'Pay now',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ]),
        ] else if (item['reference'] != null) ...[
          const SizedBox(height: 9),
          Text(
            'Payment number  ${item['reference']}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.muted, fontSize: 10),
          ),
        ],
      ]),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.status});

  final String label;
  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final color = ['paid', 'success', 'successful', 'approved', 'completed']
            .contains(normalized)
        ? const Color(0xFF0B9A51)
        : ['rejected', 'failed', 'closed', 'cancelled'].contains(normalized)
            ? const Color(0xFFE5484D)
            : const Color(0xFFDA8B00);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          height: 1,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
