import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// A single quick-action definition.
class QuickAction {
  const QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// Row of rounded quick-action tiles.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key, required this.actions});

  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final columns = constraints.maxWidth < 300 ? 2 : 4;
        final spacing = constraints.maxWidth < 300 ? 10.0 : 8.0;
        final width =
            (constraints.maxWidth - (columns - 1) * spacing) / columns;
        return Wrap(spacing: spacing, runSpacing: spacing, children: [
          for (final action in actions)
            SizedBox(width: width, child: _QuickActionTile(action: action)),
        ]);
      });
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});

  final QuickAction action;

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFFFCFEFD),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: action.onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: const Color(0xFFE9F0ED)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0B182B32),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: const Color(0xFFDCF8E9),
                  borderRadius: BorderRadius.circular(13),
                ),
                child:
                    Icon(action.icon, color: const Color(0xFF087B47), size: 20),
              ),
              const SizedBox(height: 5),
              Text(
                action.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.navyDark,
                  fontSize: 9,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ]),
          ),
        ),
      );
}
