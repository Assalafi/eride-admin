import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';

/// Summary of the amount still waiting and the driver's all-time paid total.
class PaymentsHeader extends StatelessWidget {
  const PaymentsHeader({
    super.key,
    required this.outstanding,
    required this.pendingCount,
    required this.paidCount,
    required this.totalPaid,
  });

  final double outstanding;
  final int pendingCount;
  final int paidCount;
  final double totalPaid;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 13),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF078C62), Color(0xFF00634A)],
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1B006B4D),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Stack(children: [
          Positioned(
            right: -54,
            top: -72,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .055),
              ),
            ),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PAYMENTS WAITING',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .78),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .55,
                      ),
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        money(outstanding),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          height: 1.05,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.65,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pendingCount == 0
                          ? 'You are all caught up'
                          : '$pendingCount payment${pendingCount == 1 ? '' : 's'} waiting',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .76),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: .15)),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Container(height: 1, color: Colors.white.withValues(alpha: .17)),
            const SizedBox(height: 9),
            Row(children: [
              Expanded(
                child: _SummaryCount(
                  icon: Icons.schedule_rounded,
                  label: 'Waiting',
                  value: '$pendingCount',
                  color: const Color(0xFFFFC857),
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: Colors.white.withValues(alpha: .18),
              ),
              Expanded(
                child: _SummaryCount(
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Total paid',
                  value: money(totalPaid),
                  color: const Color(0xFF75E4A5),
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: Colors.white.withValues(alpha: .18),
              ),
              Expanded(
                child: _SummaryCount(
                  icon: Icons.receipt_long_outlined,
                  label: 'Payments made',
                  value: '$paidCount',
                  color: const Color(0xFFBDEDD1),
                ),
              ),
            ]),
          ]),
        ]),
      );
}

class _SummaryCount extends StatelessWidget {
  const _SummaryCount({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      );
}
