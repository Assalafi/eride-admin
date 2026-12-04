import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/parsers.dart';
import '../../../shared/widgets/card_surface.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/status_icon.dart';

class OpayPaymentHistory extends StatelessWidget {
  const OpayPaymentHistory({
    super.key,
    required this.items,
    required this.onVerify,
    this.verifyingReference,
  });

  final List<dynamic> items;
  final Future<void> Function(Map<String, dynamic> item) onVerify;
  final String? verifyingReference;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const CardSurface(
        child: EmptyState(
          icon: Icons.sync_alt_rounded,
          title: 'No OPay payments yet',
          message: 'Your OPay payment history will appear here.',
        ),
      );
    }

    return Column(children: [
      for (final raw in items) ...[
        _OpayPaymentCard(
          item: asMap(raw),
          onVerify: onVerify,
          verifying: asMap(raw)['reference']?.toString() == verifyingReference,
        ),
        const SizedBox(height: 11),
      ],
    ]);
  }
}

class _OpayPaymentCard extends StatelessWidget {
  const _OpayPaymentCard({
    required this.item,
    required this.onVerify,
    required this.verifying,
  });

  final Map<String, dynamic> item;
  final Future<void> Function(Map<String, dynamic> item) onVerify;
  final bool verifying;

  @override
  Widget build(BuildContext context) {
    final status = (item['status'] ?? 'pending').toString().toUpperCase();
    final opayStatus = (item['opay_status'] ?? status).toString().toUpperCase();
    final reference = item['reference']?.toString() ?? '';
    final canVerify = !{'SUCCESS', 'SUCCESSFUL', 'PAID'}.contains(status);
    final statusColor =
        {'SUCCESS', 'SUCCESSFUL', 'PAID', 'COMPLETED'}.contains(status)
            ? const Color(0xFF0B9A51)
            : {'FAIL', 'FAILED', 'REJECTED', 'CLOSE', 'CLOSED', 'CANCELLED'}
                    .contains(status)
                ? AppColors.danger
                : const Color(0xFFDA8B00);
    final statusLabel = paymentStatusLabel(status);
    final environment =
        (item['environment'] ?? 'live').toString().toUpperCase();
    final createdAt = item['created_at']?.toString();
    final parsedDate = DateTime.tryParse(createdAt ?? '');
    final dateLabel = parsedDate == null
        ? (createdAt?.isNotEmpty == true ? createdAt! : 'Date not available')
        : DateFormat('d MMM yyyy  •  h:mm a').format(parsedDate.toLocal());

    return CardSurface(
      padding: const EdgeInsets.all(13),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          StatusIcon(status: status, size: 34),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${(item['purpose'] ?? 'payment').toString() == 'wallet_funding' ? 'Wallet top-up' : 'Daily payment'} via OPay',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.navyDark,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                money(asDouble(item['amount'])),
                textAlign: TextAlign.end,
                style: const TextStyle(
                  color: AppColors.navyDark,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 6, runSpacing: 5, children: [
          _InfoBadge(
            label: statusLabel,
            tone: statusColor,
          ),
          _InfoBadge(
            label: environment == 'DEMO' ? 'Test payment' : 'Real payment',
            demo: environment == 'DEMO',
          ),
          _InfoBadge(label: 'OPay: ${paymentStatusLabel(opayStatus)}'),
        ]),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(10, 4, 5, 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F8F5),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Row(children: [
            const Icon(Icons.tag_rounded, size: 15, color: Color(0xFF078C62)),
            const SizedBox(width: 5),
            Expanded(
              child: SelectableText(
                reference.isEmpty ? 'Payment number not available' : reference,
                maxLines: 1,
                showCursor: false,
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 10,
                  height: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (reference.isNotEmpty)
              IconButton(
                tooltip: 'Copy payment number',
                visualDensity: VisualDensity.compact,
                onPressed: () => _copyReference(context, reference),
                icon: const Icon(Icons.copy_rounded,
                    size: 16, color: Color(0xFF078C62)),
              ),
          ]),
        ),
        const SizedBox(height: 7),
        Row(children: [
          TextButton.icon(
            onPressed: () => _showDetails(context),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF005943),
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 9),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.receipt_long_outlined, size: 15),
            label: const Text('Details', style: TextStyle(fontSize: 10)),
          ),
          const Spacer(),
          if (canVerify)
            OutlinedButton.icon(
              onPressed: verifying ? null : () => onVerify(item),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF078C62),
                side: const BorderSide(color: Color(0xFFB9E9D0)),
                minimumSize: const Size(0, 34),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11)),
              ),
              icon: verifying
                  ? const SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded, size: 15),
              label: Text(verifying ? 'Checking…' : 'Check payment',
                  style: const TextStyle(fontSize: 10)),
            ),
        ]),
      ]),
    );
  }

  Future<void> _copyReference(BuildContext context, String reference) async {
    await Clipboard.setData(ClipboardData(text: reference));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment number copied.')),
      );
    }
  }

  void _showDetails(BuildContext context) {
    final reference = item['reference']?.toString() ?? '';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Payment details',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                _DetailRow(
                  label: 'Payment number',
                  value: reference,
                  trailing: reference.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Copy payment number',
                          onPressed: () => _copyReference(context, reference),
                          icon: const Icon(Icons.copy_rounded),
                        ),
                ),
                _DetailRow(
                  label: 'Amount',
                  value: money(asDouble(item['amount'])),
                ),
                _DetailRow(
                  label: 'Minimum payment',
                  value: money(asDouble(item['minimum_amount'])),
                ),
                _DetailRow(
                  label: 'Payment status',
                  value: paymentStatusLabel(
                      (item['status'] ?? 'pending').toString()),
                ),
                _DetailRow(
                  label: 'OPay status',
                  value: paymentStatusLabel(
                      (item['opay_status'] ?? 'unknown').toString()),
                ),
                _DetailRow(
                  label: 'Payment type',
                  value: (item['environment'] ?? 'live')
                              .toString()
                              .toLowerCase() ==
                          'demo'
                      ? 'Test payment'
                      : 'Real payment',
                ),
                _DetailRow(
                  label: 'Date started',
                  value: _dateTime(item['created_at']),
                ),
                _DetailRow(
                  label: 'Date paid',
                  value: _dateTime(item['completed_at']),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _dateTime(dynamic value) {
  final parsed = DateTime.tryParse(value?.toString() ?? '');
  return parsed == null
      ? 'Not available'
      : DateFormat('d MMM yyyy, h:mm a').format(parsed.toLocal());
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, this.value, this.trailing});

  final String label;
  final String? value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final displayed = value?.trim().isNotEmpty == true ? value! : '—';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 138,
          child: Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 12),
          ),
        ),
        Expanded(
          child: SelectableText(
            displayed,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.label, this.demo = false, this.tone});

  final String label;
  final bool demo;
  final Color? tone;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: tone?.withValues(alpha: .1) ??
              (demo ? const Color(0xfffff3cd) : AppColors.pageBackground),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: tone ?? (demo ? const Color(0xff8a5a00) : AppColors.ink),
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
}
