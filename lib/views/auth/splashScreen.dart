import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/appColors.dart';
import 'onboardingScreen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), () {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const OnboardingScreen()));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const AnnotatedRegion(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.background, AppColors.surfaceVariant],
              ),
            ),
            child: CustomPaint(
              painter: _WavePainter(),
              child: SafeArea(
                child: Center(
                  // Shrinks the content on short screens instead of overflowing.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _Brand(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomPaint(size: Size(160, 150), painter: _LogoPainter()),
          SizedBox(height: 24),
          Text('Social\nCheck',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 52,
                  height: 1.05,
                  letterSpacing: -1,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDark)),
          SizedBox(height: 22),
          Text('All Your Social Media\nin One Place',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 17,
                  height: 1.4,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary)),
          SizedBox(height: 8),
          CustomPaint(size: Size(160, 44), painter: _HeartLinePainter()),
        ],
      );
}

/// Soft layered shapes in the top-left and bottom corners.
class _WavePainter extends CustomPainter {
  const _WavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    Paint fill(double opacity) =>
        Paint()..color = AppColors.primaryLight.withValues(alpha: opacity);

    // Top-left, back and front layers
    canvas.drawPath(
      Path()
        ..lineTo(w * .52, 0)
        ..cubicTo(w * .46, h * .09, w * .24, h * .06, w * .20, h * .15)
        ..cubicTo(w * .16, h * .24, w * .06, h * .25, 0, h * .27)
        ..close(),
      fill(.14),
    );
    canvas.drawPath(
      Path()
        ..lineTo(w * .34, 0)
        ..cubicTo(w * .32, h * .08, w * .10, h * .07, 0, h * .18)
        ..close(),
      fill(.22),
    );

    // Bottom right
    canvas.drawPath(
      Path()
        ..moveTo(w, h * .76)
        ..cubicTo(w * .74, h * .78, w * .76, h * .91, w * .36, h)
        ..lineTo(w, h)
        ..close(),
      fill(.11),
    );
    // Bottom left
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .82)
        ..cubicTo(w * .24, h * .84, w * .24, h * .95, w * .62, h * .96)
        ..cubicTo(w * .78, h * .965, w * .86, h * .98, w * .90, h)
        ..lineTo(0, h)
        ..close(),
      fill(.20),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .88)
        ..cubicTo(w * .18, h * .90, w * .16, h * .98, w * .38, h)
        ..lineTo(0, h)
        ..close(),
      fill(.28),
    );
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => false;
}

/// Gradient speech bubble with a check mark and three sparkles (160 x 150).
class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bubble = Path()
      ..moveTo(62, 26)
      ..cubicTo(100, 18, 134, 18, 137, 56)
      ..cubicTo(140, 90, 137, 128, 100, 132)
      ..cubicTo(82, 134, 66, 134, 54, 136)
      ..cubicTo(44, 142, 32, 150, 24, 147)
      ..cubicTo(30, 140, 30, 134, 29, 128)
      ..cubicTo(20, 118, 19, 100, 19, 76)
      ..cubicTo(19, 44, 30, 32, 62, 26)
      ..close();

    canvas.drawPath(
      bubble.shift(const Offset(0, 10)),
      Paint()
        ..color = AppColors.primary.withValues(alpha: .28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawPath(
      bubble,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryLight, AppColors.primary],
        ).createShader(bubble.getBounds()),
    );

    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(
      Path()
        ..moveTo(49, 80)
        ..lineTo(71, 101)
        ..lineTo(111, 57),
      stroke(AppColors.onPrimary, 15),
    );

    final spark = stroke(AppColors.primaryLight, 4.5);
    canvas.drawLine(const Offset(135, 21), const Offset(139, 7), spark);
    canvas.drawLine(const Offset(144, 30), const Offset(155, 19), spark);
    canvas.drawLine(const Offset(147, 43), const Offset(159, 40), spark);
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => false;
}

/// Hand-drawn underline ending in a heart (160 x 44).
class _HeartLinePainter extends CustomPainter {
  const _HeartLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(6, 36)
        ..cubicTo(36, 22, 66, 40, 126, 28)
        ..cubicTo(112, 20, 110, 7, 119, 6)
        ..cubicTo(124, 5, 127, 9, 127, 13)
        ..cubicTo(130, 6, 142, 3, 143, 12)
        ..cubicTo(144, 19, 134, 25, 126, 28),
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_HeartLinePainter oldDelegate) => false;
}