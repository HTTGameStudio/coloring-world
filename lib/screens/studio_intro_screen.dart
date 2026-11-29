import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'panda_splash_screen.dart';
import 'sound_service.dart';

/// HTT Game Studio intro. Shown first, then fades into [PandaSplashScreen].
/// Plays a short jingle. Tap anywhere to skip (this also stops the sound).
///
/// Everything is drawn with a CustomPainter from code, so no image asset
/// is needed. Timeline, easing and geometry match the intro video.
class StudioIntroScreen extends StatefulWidget {
  const StudioIntroScreen({super.key});

  @override
  State<StudioIntroScreen> createState() => _StudioIntroScreenState();
}

class _StudioIntroScreenState extends State<StudioIntroScreen>
    with SingleTickerProviderStateMixin {
  static const double _durationSeconds = 2.2;

  late final AnimationController _controller;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (_durationSeconds * 1000).round()),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _goNext();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  // Waits briefly for the jingle to load so the sound and the animation
  // begin together, then runs both.
  Future<void> _start() async {
    await SoundService.prepareIntro().timeout(
      const Duration(milliseconds: 900),
      onTimeout: () {},
    );
    if (!mounted || _leaving) return;
    _controller.forward();
    SoundService.playIntro();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_leaving || !mounted) return;
    _leaving = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const PandaSplashScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _StudioIntroPainter.navy,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          SoundService.stopIntro();
          _goNext();
        },
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return SizedBox.expand(
              child: CustomPaint(
                painter: _StudioIntroPainter(
                  _controller.value * _durationSeconds,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StudioIntroPainter extends CustomPainter {
  _StudioIntroPainter(this.t);

  /// Seconds since the intro started.
  final double t;

  static const Color navy = Color(0xFF14213D);
  static const Color _navyLight = Color(0xFF1D3157);
  static const Color _orange = Color(0xFFFF7043);
  static const Color _orangeDark = Color(0xFFD9542B);
  static const Color _cream = Color(0xFFFFF8F0);

  // The "HTT" letters as strokes in logo units: x1, y1, x2, y2.
  static const List<List<double>> _strokes = [
    [307, 387, 307, 537],
    [397, 387, 397, 537],
    [307, 462, 397, 462],
    [467, 387, 557, 387],
    [512, 387, 512, 537],
    [627, 387, 717, 387],
    [672, 387, 672, 537],
  ];

  static double _seg(double time, double a, double b) =>
      ((time - a) / (b - a)).clamp(0.0, 1.0).toDouble();

  static double _easeOutCubic(double x) {
    final y = 1 - x;
    return 1 - y * y * y;
  }

  static double _easeOutBack(double x) {
    const s = 1.70158;
    final y = x - 1;
    return 1 + (s + 1) * y * y * y + s * y * y;
  }

  static double _smooth(double x) => x * x * (3 - 2 * x);

  static double _lerp(double a, double b, double x) => a + (b - a) * x;

  @override
  void paint(Canvas canvas, Size size) {
    final shortest = size.shortestSide;
    final portrait = size.height > size.width;
    final unit = (portrait ? 0.62 : 0.52) * shortest / 600.0; // px per logo unit
    final cx = size.width / 2;
    final cy = size.height / 2 - 60 * unit;

    // Background.
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const RadialGradient(
          radius: 0.9,
          colors: [_navyLight, navy],
        ).createShader(bounds),
    );

    // Cartridge entrance: scale, tilt and drop with a small overshoot.
    final enter = _seg(t, 0.20, 0.80);
    final back = _easeOutBack(enter);
    final scale = unit * _lerp(0.55, 1.0, back);
    final angle = _lerp(-16.0, -6.0, back) * math.pi / 180;
    final drop = _lerp(-110.0, 0.0, back) * unit;
    final alpha = math.min(1.0, enter * 2.5);

    if (alpha > 0) {
      canvas.save();
      canvas.translate(cx, cy + drop);
      canvas.rotate(angle);
      canvas.scale(scale);
      canvas.translate(-512, -512);
      canvas.saveLayer(
        Rect.fromLTWH(-200, -200, 1424, 1424),
        Paint()..color = Color.fromRGBO(255, 255, 255, alpha),
      );
      _paintCartridge(canvas);
      canvas.restore(); // layer
      canvas.restore();
    }

    // Wordmark.
    final wm = _easeOutCubic(_seg(t, 1.30, 1.75));
    if (wm > 0) {
      final fontSize = 56 * unit;
      final spacing = fontSize * 0.16;
      final painter = TextPainter(
        text: TextSpan(
          text: 'HTT GAME STUDIO',
          style: TextStyle(
            color: Color.fromRGBO(255, 248, 240, wm),
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: spacing,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final dy = cy + 385 * unit + (1 - wm) * 20 * unit;
      painter.paint(
        canvas,
        Offset(cx - (painter.width - spacing) / 2, dy - painter.height / 2),
      );
    }
  }

  // Paints the cartridge in logo units (1024 x 1024, centre at 512, 512).
  void _paintCartridge(Canvas canvas) {
    void fill(double x, double y, double w, double h, double r, Color color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        Paint()..color = color,
      );
    }

    fill(192, 212, 640, 600, 56, _orange); // body
    fill(236, 236, 552, 30, 15, _orangeDark); // top groove
    fill(252, 292, 520, 340, 30, _cream); // label

    // HTT letters, drawn one stroke after another.
    final strokePaint = Paint()
      ..color = navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 46
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < _strokes.length; i++) {
      final s = _strokes[i];
      final p = _easeOutCubic(_seg(t, 0.75 + i * 0.075, 0.89 + i * 0.075));
      if (p <= 0) continue;
      canvas.drawLine(
        Offset(s[0], s[1]),
        Offset(_lerp(s[0], s[2], p), _lerp(s[1], s[3], p)),
        strokePaint,
      );
    }

    fill(332, 702, 360, 56, 16, navy); // connector
    fill(364, 720, 296, 20, 10, _orangeDark);

    // Shine sweeping across the body.
    final shine = _smooth(_seg(t, 1.45, 1.95));
    if (shine > 0 && shine < 1) {
      canvas.save();
      canvas.clipRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(192, 212, 640, 600),
          const Radius.circular(56),
        ),
      );
      canvas.translate(_lerp(-150, 1100, shine), 512);
      canvas.rotate(20 * math.pi / 180);
      final band = Rect.fromLTWH(-45, -700, 90, 1400);
      canvas.drawRect(
        band,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0x00FFFFFF), Color(0x66FFFFFF), Color(0x00FFFFFF)],
          ).createShader(band),
      );
      canvas.restore();
    }

    // Four-point sparkle on the top-right corner.
    final sk = _seg(t, 1.65, 2.05);
    final r = 72 * math.sin(math.pi * sk);
    if (r > 1) {
      canvas.save();
      canvas.translate(812, 232);
      canvas.rotate(sk * 0.5);
      final star = Path()
        ..moveTo(0, -r)
        ..quadraticBezierTo(0, 0, r, 0)
        ..quadraticBezierTo(0, 0, 0, r)
        ..quadraticBezierTo(0, 0, -r, 0)
        ..quadraticBezierTo(0, 0, 0, -r)
        ..close();
      canvas.drawPath(star, Paint()..color = _cream);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_StudioIntroPainter oldDelegate) => oldDelegate.t != t;
}
