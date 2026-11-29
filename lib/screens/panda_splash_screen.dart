import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'home_screen.dart';

/// Shown after the studio intro. The panda mascot pops in on a turquoise
/// field, then the home screen opens from behind it with a circular reveal.
class PandaSplashScreen extends StatefulWidget {
  const PandaSplashScreen({super.key});

  @override
  State<PandaSplashScreen> createState() => _PandaSplashScreenState();
}

class _PandaSplashScreenState extends State<PandaSplashScreen>
    with TickerProviderStateMixin {
  static const String _imageAsset = 'assets/branding/panda_splash.png';
  static const Color _turquoise = Color(0xFF0ACCD2);

  static const Duration _enterDuration = Duration(milliseconds: 600);
  static const Duration _holdDuration = Duration(milliseconds: 900);
  static const Duration _popDuration = Duration(milliseconds: 150);
  static const Duration _revealDuration = Duration(milliseconds: 550);

  late final AnimationController _enter;
  late final AnimationController _pop;
  late final Animation<double> _enterScale;
  late final Animation<double> _enterFade;
  late final Animation<double> _popScale;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(vsync: this, duration: _enterDuration);
    _pop = AnimationController(vsync: this, duration: _popDuration);
    _enterScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _enter, curve: Curves.easeOutBack),
    );
    _enterFade = CurvedAnimation(
      parent: _enter,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );
    _popScale = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pop, curve: Curves.easeOut),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    // Decode the image first so the entrance animation is not cut short.
    await precacheImage(const AssetImage(_imageAsset), context);
    if (!mounted) return;
    await _enter.forward();
    await Future<void>.delayed(_holdDuration);
    if (!mounted) return;
    await _pop.forward();
    if (!mounted) return;
    _openHome();
  }

  void _openHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: _revealDuration,
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return AnimatedBuilder(
            animation: animation,
            child: child,
            builder: (context, child) => ClipPath(
              clipper: _CircleRevealClipper(
                Curves.easeInOutCubic.transform(animation.value),
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _enter.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shortest = MediaQuery.sizeOf(context).shortestSide;
    return Scaffold(
      backgroundColor: _turquoise,
      body: Center(
        child: AnimatedBuilder(
          animation: Listenable.merge([_enter, _pop]),
          builder: (context, child) => Opacity(
            opacity: _enterFade.value.clamp(0.0, 1.0).toDouble(),
            child: Transform.scale(
              scale: _enterScale.value * _popScale.value,
              child: child,
            ),
          ),
          child: Image.asset(_imageAsset, width: shortest, height: shortest),
        ),
      ),
    );
  }
}

/// Clips its child to a circle that grows from the centre of the screen.
class _CircleRevealClipper extends CustomClipper<Path> {
  _CircleRevealClipper(this.progress);

  /// 0 = nothing visible, 1 = the whole screen is visible.
  final double progress;

  @override
  Path getClip(Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius =
        math.sqrt(size.width * size.width + size.height * size.height) / 2;
    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: maxRadius * progress));
  }

  @override
  bool shouldReclip(_CircleRevealClipper oldClipper) =>
      oldClipper.progress != progress;
}
