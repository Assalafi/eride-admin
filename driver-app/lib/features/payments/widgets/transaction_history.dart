import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/parsers.dart';
import '../../../shared/widgets/card_surface.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_icon.dart';

/// Driver payment history with numbers that can be copied for support.
class TransactionHistory extends StatelessWidget {
  const TransactionHistory({super.key, required this.items});

  final List<dynamic> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const CardSurface(
        child: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No payments yet',
          message: 'Your daily payment history will appear here.',
        ),
      );
    }
    return CardSurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      child: Column(children: [
        for (var index = 0; index < items.length; index++)
          _ActivityRow(
            item: asMap(items[index]),
            last: index == items.length - 1,
          ),
      ]),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item, required this.last});

  final Map<String, dynamic> item;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final reference = item['reference']?.toString() ?? '';
    final status = (item['status'] ?? 'pending').toString();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.stroke)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        StatusIcon(status: status, size: 32),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daily payment',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.navyDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${displayDate(item['created_at'])}  ·  ${paymentStatusLabel(status)}',
                style: const TextStyle(color: AppColors.muted, fontSize: 10),
              ),
              if (reference.isNotEmpty) ...[
                const SizedBox(height: 5),
                InkWell(
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: reference));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Payment number copied.')),
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Flexible(
                        child: Text(
                          reference,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(Icons.copy_rounded,
                          size: 12, color: AppColors.muted),
                    ]),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          money(asDouble(item['amount'])),
          textAlign: TextAlign.end,
          style: const TextStyle(
            color: AppColors.navyDark,
            fontWeight: FontWeight.w800,
            fontSize: 11,
          ),
        ),
      ]),
    );
  }
}
