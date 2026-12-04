import 'package:flutter/material.dart';

class LoginScene extends StatelessWidget {
  const LoginScene({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _LoginScenePainter(),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            top: 55,
            right: 0,
            width: compact ? 155 : 170,
            height: 85,
            child: const Image(
              image: AssetImage('assets/images/login-car.png'),
              fit: BoxFit.contain,
              alignment: Alignment.centerRight,
            ),
          ),
        ]),
      );
}

class LoginFooter extends StatelessWidget {
  const LoginFooter({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.expand(
        child: CustomPaint(painter: _LoginFooterPainter()),
      );
}

class _LoginScenePainter extends CustomPainter {
  const _LoginScenePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final shape = Path()
      ..moveTo(w * .3, 0)
      ..cubicTo(w * .75, 0, w * 1.05, h * .1, w, h * .5)
      ..cubicTo(w * .92, h * .78, w * .48, h * .82, w * .2, h * .58)
      ..cubicTo(w * .02, h * .38, w * .03, h * .1, w * .3, 0)
      ..close();
    canvas.drawPath(
      shape,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFF2FAF8), Color(0xFFD8F6E9), Color(0xFFB2EED7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Offset.zero & size),
    );
    final building = Paint()
      ..color = const Color(0xFF39B88D).withValues(alpha: .19);
    for (var i = 0; i < 8; i++) {
      final bw = w * .055;
      final bh = h * (.16 + (i % 3) * .055);
      canvas.drawRect(
        Rect.fromLTWH(w * (.46 + i * .06), h * .51 - bh, bw, bh),
        building,
      );
    }
    canvas.drawOval(
      Rect.fromLTWH(w * .2, h * .63, w * .78, h * .12),
      Paint()..color = const Color(0xFF6FD1AD).withValues(alpha: .24),
    );
    final pin = Path()
      ..moveTo(w * .45, h * .22)
      ..cubicTo(w * .39, h * .22, w * .4, h * .31, w * .45, h * .38)
      ..cubicTo(w * .52, h * .3, w * .51, h * .22, w * .45, h * .22);
    canvas.drawPath(pin, Paint()..color = const Color(0xFF078C62));
    canvas.drawCircle(
        Offset(w * .45, h * .27), 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LoginFooterPainter extends CustomPainter {
  const _LoginFooterPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xFFF8FAFB), BlendMode.src);
    const curves = [
      (Color(0xFFB9F0DD), .93, .87),
      (Color(0xFF078C62), .97, .90),
      (Color(0xFF005943), .99, .95),
    ];
    for (final (color, leftY, rightY) in curves) {
      final path = Path()
        ..moveTo(0, size.height * leftY)
        ..cubicTo(
          size.width * .25,
          size.height * (leftY - .06),
          size.width * .43,
          size.height * (leftY + .02),
          size.width * .64,
          size.height * (leftY - .01),
        )
        ..cubicTo(
          size.width * .8,
          size.height * (rightY + .03),
          size.width * .9,
          size.height * (rightY + .01),
          size.width,
          size.height * rightY,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(path, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
