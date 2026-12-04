import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';

/// Branded five-destination navigation with a soft wave at the screen edge.
class BottomBar extends StatelessWidget {
  const BottomBar({
    super.key,
    required this.selected,
    required this.labels,
    required this.icons,
    required this.onSelect,
  });

  final int selected;
  final List<String> labels;
  final List<IconData> icons;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.light,
          systemNavigationBarContrastEnforced: false,
        ),
        child: CustomPaint(
          painter: const _NavigationWavePainter(),
          child: NavigationBar(
            selectedIndex: selected,
            onDestinationSelected: onSelect,
            height: 72,
            elevation: 0,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            indicatorColor: const Color(0xFFDDF8E9),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            labelTextStyle: const WidgetStatePropertyAll(TextStyle(
              fontSize: 10,
              height: 1,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            )),
            destinations: [
              for (var i = 0; i < labels.length; i++)
                NavigationDestination(
                  icon: Icon(icons[i], color: AppColors.muted, size: 21),
                  selectedIcon:
                      Icon(icons[i], color: const Color(0xFF087B47), size: 21),
                  label: labels[i],
                ),
            ],
          ),
        ),
      );
}

class _NavigationWavePainter extends CustomPainter {
  const _NavigationWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFDFEFE),
    );
    final mint = Path()
      ..moveTo(0, size.height * .75)
      ..cubicTo(size.width * .27, size.height * .91, size.width * .52,
          size.height * .64, size.width, size.height * .72)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(mint, Paint()..color = const Color(0xFFDDF8EC));
    final green = Path()
      ..moveTo(0, size.height * .88)
      ..cubicTo(size.width * .32, size.height * .70, size.width * .58,
          size.height * 1.04, size.width, size.height * .81)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(green, Paint()..color = const Color(0xFF24BD81));
    final deep = Path()
      ..moveTo(0, size.height * .96)
      ..cubicTo(size.width * .28, size.height * .78, size.width * .62,
          size.height * 1.08, size.width, size.height * .91)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(deep, Paint()..color = const Color(0xFF005943));
  }

  @override
  bool shouldRepaint(covariant _NavigationWavePainter oldDelegate) => false;
}
