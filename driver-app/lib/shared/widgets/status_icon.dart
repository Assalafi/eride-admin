import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Circular status indicator: paid, pending or failed.
class StatusIcon extends StatelessWidget {
  const StatusIcon({super.key, required this.status, this.size = 38});

  final String status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final good = ['paid', 'success', 'successful', 'approved', 'completed']
        .contains(normalized);
    final rejected = [
      'rejected',
      'failed',
      'fail',
      'close',
      'closed',
      'cancelled',
    ].contains(normalized);
    final color = good
        ? AppColors.success
        : rejected
            ? AppColors.danger
            : AppColors.warning;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        good
            ? Icons.check_rounded
            : rejected
                ? Icons.close_rounded
                : Icons.schedule_rounded,
        color: color,
        size: size * .5,
      ),
    );
  }
}
