import 'package:familysafecircle/core/router/routes.dart';
import 'package:familysafecircle/core/theme/halo_tokens.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..forward();

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) {
        context.go(AppRoutes.onboarding);
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.halo;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -.6),
            radius: 1.2,
            colors: [t.bg2, t.bg],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final ring = CurvedAnimation(parent: _c, curve: const Interval(0, .45, curve: HaloMotion.easeOutQuint)).value;
              final fill = CurvedAnimation(parent: _c, curve: const Interval(.35, .65)).value;
              final word = CurvedAnimation(parent: _c, curve: const Interval(.55, .9, curve: HaloMotion.easeOutQuint)).value;
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      gradient: fill > 0 ? t.aurora : null,
                      borderRadius: BorderRadius.circular(34),
                      boxShadow: fill > .5 ? t.glow : null,
                    ),
                    child: Center(
                      child: CustomPaint(
                        size: const Size(44, 44),
                        painter: _RingPainter(
                          progress: ring,
                          color: fill > 0 ? Colors.white : t.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Sp.s24),
                  Opacity(
                    opacity: word,
                    child: Transform.translate(
                      offset: Offset(0, 8 * (1 - word)),
                      child: Text('FamilySafeCircle', style: Theme.of(context).textTheme.titleLarge),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      Rect.fromLTWH(0, 0, size.width, size.height),
      -1.5708,
      6.2832 * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.color != color;
}
