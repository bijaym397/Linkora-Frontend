import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../common/app_string.dart';
import '../common/sp_helper.dart';
import 'home_view.dart';
import 'landing_view.dart';
import 'login_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Staggered Animations
  late Animation<double> _startPhaseAnimation;
  late Animation<double> _buildPhaseAnimation;
  late Animation<double> _resolvePhaseAnimation;

  // Specific element animations
  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoGlowAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<double> _textSlideAnimation;
  late Animation<double> _taglineFadeAnimation;
  late Animation<double> _skylineFadeAnimation;

  // Particle data
  final List<_ParticleNode> _particles = [];
  final List<_BurstParticle> _burstParticles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );

    // Timeline phases
    _startPhaseAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.35, curve: Curves.easeIn),
    );

    _buildPhaseAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.30, 0.70, curve: Curves.easeInOutCubic),
    );

    _resolvePhaseAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.65, 1.00, curve: Curves.easeOutCubic),
    );

    _logoScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.65, curve: Curves.elasticOut),
      ),
    );

    _logoGlowAnimation = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.55, 0.85, curve: Curves.easeInOut),
      ),
    );

    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.68, 0.88, curve: Curves.easeIn),
      ),
    );

    _textSlideAnimation = Tween<double>(begin: 25.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.68, 0.88, curve: Curves.easeOutCubic),
      ),
    );

    _taglineFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.78, 0.95, curve: Curves.easeIn),
      ),
    );

    _skylineFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.72, 1.00, curve: Curves.easeInOut),
      ),
    );

    _initParticles();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateNext();
      }
    });
    _controller.forward();
  }

  void _navigateNext() {
    if (!mounted) return;
    final isLogin = SPHelper.getIsLogin();
    final isFirstTime = SPHelper.getIsFirstTime();

    final Widget nextScreen = isLogin
        ? const HomeView()
        : (isFirstTime ? const LandingView() : const LoginView());

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  void _initParticles() {
    _particles.clear();
    for (int i = 0; i < 48; i++) {
      _particles.add(
        _ParticleNode(
          x: _random.nextDouble(),
          y: _random.nextDouble(),
          vx: (_random.nextDouble() - 0.5) * 0.0012,
          vy: (_random.nextDouble() - 0.5) * 0.0012,
          size: _random.nextDouble() * 2.5 + 1.2,
          baseOpacity: _random.nextDouble() * 0.5 + 0.3,
          orbitAngle: _random.nextDouble() * math.pi * 2,
          orbitRadius: _random.nextDouble() * 150 + 50,
        ),
      );
    }

    _burstParticles.clear();
    for (int i = 0; i < 40; i++) {
      final angle = _random.nextDouble() * math.pi * 2;
      final speed = _random.nextDouble() * 130 + 40;
      _burstParticles.add(
        _BurstParticle(
          dx: math.cos(angle) * speed,
          dy: math.sin(angle) * speed,
          size: _random.nextDouble() * 3.5 + 1.5,
          color: _random.nextBool()
              ? const Color(0xFF00F2FE)
              : const Color(0xFF38BDF8),
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _restartAnimation() {
    _initParticles();
    _controller.reset();
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      body: GestureDetector(
        onTap: _navigateNext,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          children: [
            // Deep Radial Gradient Background
            Container(
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.0, -0.25),
                  radius: 1.25,
                  colors: [
                    Color(0xFF0E1A38),
                    Color(0xFF060C1B),
                    Color(0xFF02040B),
                  ],
                ),
              ),
            ),

            // Particle Constellation & Build Swarm Layer
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _ParticleSystemPainter(
                    particles: _particles,
                    burstParticles: _burstParticles,
                    overallProgress: _controller.value,
                    startProgress: _startPhaseAnimation.value,
                    buildProgress: _buildPhaseAnimation.value,
                    resolveProgress: _resolvePhaseAnimation.value,
                  ),
                  child: const SizedBox.expand(),
                );
              },
            ),

            // City Skyline at Bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: MediaQuery.of(context).size.height * 0.22,
              child: AnimatedBuilder(
                animation: _skylineFadeAnimation,
                builder: (context, child) {
                  return Opacity(
                    opacity: _skylineFadeAnimation.value,
                    child: CustomPaint(
                      painter: _CitySkylinePainter(),
                      child: const SizedBox.expand(),
                    ),
                  );
                },
              ),
            ),

            // Center Branding Area (Logo + Title + Subtitle + Spinner)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  // Animated Logo Emblem
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final scale = _logoScaleAnimation.value;
                      final glow = _logoGlowAnimation.value;
                      final buildProg = _buildPhaseAnimation.value;

                      return Transform.scale(
                        scale: scale,
                        child: CustomPaint(
                          size: const Size(150, 150),
                          painter: _LinkoraLogoPainter(
                            glowIntensity: glow,
                            buildProgress: buildProg,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 38),

                  // Brand Name Text
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _textFadeAnimation.value,
                        child: Transform.translate(
                          offset: Offset(0, _textSlideAnimation.value),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ShaderMask(
                                shaderCallback: (bounds) {
                                  return const LinearGradient(
                                    colors: [
                                      Colors.white,
                                      Color(0xFFE0F2FE),
                                      Color(0xFF38BDF8),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ).createShader(bounds);
                                },
                                child: Text(
                                  AppStrings.appName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 44,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.5,
                                    shadows: [
                                      Shadow(
                                        color: Color(0x7700E5FF),
                                        blurRadius: 22,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Opacity(
                                opacity: _taglineFadeAnimation.value,
                                child: Text(
                                  AppStrings.tagline,
                                  style: TextStyle(
                                    color: const Color(0xFF94A3B8).withOpacity(0.95),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 48),

                  // Loading Spinner
                  AnimatedBuilder(
                    animation: _taglineFadeAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _taglineFadeAnimation.value,
                        child: const _AnimatedLoadingSpinner(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Helper model for constellation node particles
class _ParticleNode {
  double x;
  double y;
  double vx;
  double vy;
  double size;
  double baseOpacity;
  double orbitAngle;
  double orbitRadius;

  _ParticleNode({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.baseOpacity,
    required this.orbitAngle,
    required this.orbitRadius,
  });
}

/// Helper model for build-phase energy explosion particles
class _BurstParticle {
  final double dx;
  final double dy;
  final double size;
  final Color color;

  _BurstParticle({
    required this.dx,
    required this.dy,
    required this.size,
    required this.color,
  });
}

/// CustomPainter for Background Constellations & Energy Particle Vortex
class _ParticleSystemPainter extends CustomPainter {
  final List<_ParticleNode> particles;
  final List<_BurstParticle> burstParticles;
  final double overallProgress;
  final double startProgress;
  final double buildProgress;
  final double resolveProgress;

  _ParticleSystemPainter({
    required this.particles,
    required this.burstParticles,
    required this.overallProgress,
    required this.startProgress,
    required this.buildProgress,
    required this.resolveProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 40);

    final linePaint = Paint()
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()..style = PaintingStyle.fill;

    // 1. Draw Constellation Network in Start & Resolve phases
    final nodePositions = <Offset>[];

    for (var particle in particles) {
      // Update coordinates
      particle.x += particle.vx;
      particle.y += particle.vy;

      if (particle.x < 0) particle.x = 1.0;
      if (particle.x > 1.0) particle.x = 0;
      if (particle.y < 0) particle.y = 1.0;
      if (particle.y > 1.0) particle.y = 0;

      Offset pos = Offset(particle.x * size.width, particle.y * size.height);

      // In Build phase (0.3 -> 0.7), pull particles toward center in a spiral
      if (buildProgress > 0 && resolveProgress < 0.5) {
        final spiralT = buildProgress;
        final currentDist = Offset(pos.dx - center.dx, pos.dy - center.dy);
        final angle = math.atan2(currentDist.dy, currentDist.dx) + spiralT * math.pi * 3;
        final dist = currentDist.distance * (1.0 - spiralT * 0.75);

        pos = Offset(
          center.dx + math.cos(angle) * dist,
          center.dy + math.sin(angle) * dist,
        );
      }

      nodePositions.add(pos);

      // Draw particle dot
      final alpha = (particle.baseOpacity * (1.0 - buildProgress * 0.4)).clamp(0.0, 1.0);
      dotPaint.color = const Color(0xFF38BDF8).withOpacity(alpha);
      canvas.drawCircle(pos, particle.size, dotPaint);
    }

    // Draw connecting constellation lines
    final lineAlphaBase = (0.25 * (1.0 - buildProgress)).clamp(0.0, 1.0);
    if (lineAlphaBase > 0.01) {
      for (int i = 0; i < nodePositions.length; i++) {
        for (int j = i + 1; j < nodePositions.length; j++) {
          final p1 = nodePositions[i];
          final p2 = nodePositions[j];
          final dist = (p1 - p2).distance;

          if (dist < 110) {
            final alpha = ((1.0 - dist / 110) * lineAlphaBase).clamp(0.0, 1.0);
            linePaint.color = const Color(0xFF00E5FF).withOpacity(alpha);
            canvas.drawLine(p1, p2, linePaint);
          }
        }
      }
    }

    // 2. Build Phase Burst Particles (Sparkles exploding from center)
    if (buildProgress > 0.2 && resolveProgress < 0.8) {
      final burstT = ((buildProgress - 0.2) / 0.8).clamp(0.0, 1.0);
      final burstAlpha = (math.sin(burstT * math.pi) * 0.85).clamp(0.0, 1.0);

      for (var bp in burstParticles) {
        final currentPos = Offset(
          center.dx + bp.dx * burstT,
          center.dy + bp.dy * burstT,
        );

        dotPaint.color = bp.color.withOpacity(burstAlpha);
        canvas.drawCircle(currentPos, bp.size * (1.0 - burstT * 0.3), dotPaint);

        // Glow halo for burst particle
        dotPaint.color = bp.color.withOpacity(burstAlpha * 0.3);
        canvas.drawCircle(currentPos, bp.size * 2.2, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleSystemPainter oldDelegate) => true;
}

/// CustomPainter for the Linkora Logo Emblem (Interlocking glowing gradient loops)
class _LinkoraLogoPainter extends CustomPainter {
  final double glowIntensity;
  final double buildProgress;

  _LinkoraLogoPainter({
    required this.glowIntensity,
    required this.buildProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Save canvas state
    canvas.save();

    // Subtle breathing/pulse transformation
    final pulse = math.sin(buildProgress * math.pi * 2) * 0.04;
    canvas.translate(center.dx, center.dy);
    canvas.scale(1.0 + pulse);
    canvas.translate(-center.dx, -center.dy);

    // 1. Ambient Radial Aura / Glow behind the logo
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF00F2FE).withOpacity(0.45 * glowIntensity),
          const Color(0xFF38BDF8).withOpacity(0.20 * glowIntensity),
          const Color(0xFF00E5FF).withOpacity(0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.75));

    canvas.drawCircle(center, size.width * 0.75, glowPaint);

    // 2. Draw the Linkora Interlocking Loops Path
    // The emblem is a stylized 'S' / 'infinity' rounded stadium loop tilted 35 degrees
    final strokeWidth = size.width * 0.16;

    final pathGradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF00F2FE), // Bright Cyan
        Color(0xFF38BDF8), // Electric Light Blue
        Color(0xFF2563EB), // Rich Vivid Blue
        Color(0xFF0D9488), // Deep Teal
      ],
      stops: [0.0, 0.35, 0.75, 1.0],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final loopPaint = Paint()
      ..shader = pathGradient
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Glowing Blur Shadow for Logo Loops
    final shadowPaint = Paint()
      ..shader = pathGradient
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 16.0 * glowIntensity);

    // Build Logo Path in rotated local coordinate space
    final path = Path();

    final w = size.width;
    final h = size.height;

    // Outer Stadium Arc Loop (Top-Right to Bottom-Left)
    path.moveTo(w * 0.30, h * 0.65);
    path.cubicTo(
      w * 0.15, h * 0.45,
      w * 0.25, h * 0.18,
      w * 0.52, h * 0.22,
    );
    path.cubicTo(
      w * 0.78, h * 0.26,
      w * 0.88, h * 0.52,
      w * 0.70, h * 0.78,
    );
    path.cubicTo(
      w * 0.58, h * 0.92,
      w * 0.38, h * 0.88,
      w * 0.32, h * 0.72,
    );

    // Inner Interlocking Counter Arc (Bottom-Left to Top-Right)
    final pathInner = Path();
    pathInner.moveTo(w * 0.70, h * 0.35);
    pathInner.cubicTo(
      w * 0.85, h * 0.55,
      w * 0.75, h * 0.82,
      w * 0.48, h * 0.78,
    );
    pathInner.cubicTo(
      w * 0.22, h * 0.74,
      w * 0.12, h * 0.48,
      w * 0.30, h * 0.22,
    );
    pathInner.cubicTo(
      w * 0.42, h * 0.08,
      w * 0.62, h * 0.12,
      w * 0.68, h * 0.28,
    );

    // Rotate logo canvas -28 degrees
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.48);
    canvas.translate(-center.dx, -center.dy);

    // Draw Glow Shadow
    canvas.drawPath(path, shadowPaint);
    canvas.drawPath(pathInner, shadowPaint);

    // Draw Main Gradient Loops
    canvas.drawPath(path, loopPaint);
    canvas.drawPath(pathInner, loopPaint);

    // Glossy Inner Line Highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.55 * glowIntensity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final highlightPath = Path();
    highlightPath.moveTo(w * 0.32, h * 0.60);
    highlightPath.cubicTo(
      w * 0.20, h * 0.45,
      w * 0.28, h * 0.22,
      w * 0.50, h * 0.25,
    );

    canvas.drawPath(highlightPath, highlightPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LinkoraLogoPainter oldDelegate) {
    return oldDelegate.glowIntensity != glowIntensity ||
        oldDelegate.buildProgress != buildProgress;
  }
}

/// CustomPainter for City Skyline Vector Silhouette at Bottom
class _CitySkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Deep Navy Base Paint for Buildings
    final buildingPaint = Paint()
      ..color = const Color(0xFF0F1B33)
      ..style = PaintingStyle.fill;

    final frontBuildingPaint = Paint()
      ..color = const Color(0xFF0A1224)
      ..style = PaintingStyle.fill;

    final windowPaint = Paint()
      ..color = const Color(0x6638BDF8)
      ..style = PaintingStyle.fill;

    // 1. Layer 1 (Background Buildings Silhouette)
    final bgPath = Path();
    bgPath.moveTo(0, h);

    // Building 1
    bgPath.lineTo(0, h * 0.55);
    bgPath.lineTo(w * 0.06, h * 0.55);
    // Building 2 with spire
    bgPath.lineTo(w * 0.06, h * 0.40);
    bgPath.lineTo(w * 0.10, h * 0.40);
    bgPath.lineTo(w * 0.10, h * 0.28); // Spire
    bgPath.lineTo(w * 0.11, h * 0.28);
    bgPath.lineTo(w * 0.11, h * 0.40);
    bgPath.lineTo(w * 0.15, h * 0.40);
    // Building 3
    bgPath.lineTo(w * 0.15, h * 0.60);
    bgPath.lineTo(w * 0.22, h * 0.60);
    // Skyscraper 4 (Tallest Center-Left)
    bgPath.lineTo(w * 0.22, h * 0.20);
    bgPath.lineTo(w * 0.25, h * 0.12); // Slanted roof
    bgPath.lineTo(w * 0.32, h * 0.12);
    bgPath.lineTo(w * 0.32, h * 0.65);
    // Building 5
    bgPath.lineTo(w * 0.38, h * 0.65);
    bgPath.lineTo(w * 0.38, h * 0.48);
    bgPath.lineTo(w * 0.46, h * 0.48);
    // Skyscraper 6 (Center)
    bgPath.lineTo(w * 0.46, h * 0.18);
    bgPath.lineTo(w * 0.52, h * 0.18);
    bgPath.lineTo(w * 0.52, h * 0.08); // Antenna
    bgPath.lineTo(w * 0.53, h * 0.08);
    bgPath.lineTo(w * 0.53, h * 0.18);
    bgPath.lineTo(w * 0.58, h * 0.18);
    bgPath.lineTo(w * 0.58, h * 0.50);
    // Building 7
    bgPath.lineTo(w * 0.65, h * 0.50);
    bgPath.lineTo(w * 0.65, h * 0.32);
    bgPath.lineTo(w * 0.74, h * 0.32);
    // Building 8
    bgPath.lineTo(w * 0.74, h * 0.55);
    bgPath.lineTo(w * 0.82, h * 0.55);
    // Building 9 (Right Skyscraper)
    bgPath.lineTo(w * 0.82, h * 0.25);
    bgPath.lineTo(w * 0.90, h * 0.25);
    bgPath.lineTo(w * 0.90, h * 0.62);
    bgPath.lineTo(w, h * 0.62);
    bgPath.lineTo(w, h);
    bgPath.close();

    canvas.drawPath(bgPath, buildingPaint);

    // Draw Lit Windows on Skyscrapers
    final random = math.Random(42);
    for (int col = 0; col < 3; col++) {
      for (int row = 0; row < 8; row++) {
        if (random.nextDouble() > 0.4) {
          canvas.drawRect(
            Rect.fromLTWH(
              w * 0.24 + col * (w * 0.025),
              h * 0.22 + row * (h * 0.045),
              w * 0.015,
              h * 0.02,
            ),
            windowPaint,
          );
        }
      }
    }

    for (int col = 0; col < 3; col++) {
      for (int row = 0; row < 7; row++) {
        if (random.nextDouble() > 0.35) {
          canvas.drawRect(
            Rect.fromLTWH(
              w * 0.48 + col * (w * 0.028),
              h * 0.24 + row * (h * 0.045),
              w * 0.016,
              h * 0.022,
            ),
            windowPaint,
          );
        }
      }
    }

    // 2. Layer 2 (Foreground Low-rise Buildings & Tree Outlines)
    final fgPath = Path();
    fgPath.moveTo(0, h);
    fgPath.lineTo(0, h * 0.72);
    fgPath.lineTo(w * 0.12, h * 0.72);
    fgPath.lineTo(w * 0.12, h * 0.60);
    fgPath.lineTo(w * 0.20, h * 0.60);
    fgPath.lineTo(w * 0.28, h * 0.75);
    fgPath.lineTo(w * 0.42, h * 0.75);
    fgPath.lineTo(w * 0.42, h * 0.62);
    fgPath.lineTo(w * 0.54, h * 0.62);
    fgPath.lineTo(w * 0.62, h * 0.78);
    fgPath.lineTo(w * 0.78, h * 0.78);
    fgPath.lineTo(w * 0.78, h * 0.66);
    fgPath.lineTo(w * 0.88, h * 0.66);
    fgPath.lineTo(w, h * 0.75);
    fgPath.lineTo(w, h);
    fgPath.close();

    canvas.drawPath(fgPath, frontBuildingPaint);

    // Tree Foliage Outlines at Base
    final treePaint = Paint()
      ..color = const Color(0xFF070D1A)
      ..style = PaintingStyle.fill;

    for (double x = w * 0.02; x < w; x += w * 0.12) {
      canvas.drawCircle(Offset(x, h * 0.88), w * 0.035, treePaint);
      canvas.drawCircle(Offset(x + w * 0.025, h * 0.86), w * 0.04, treePaint);
    }

    // Top Gradient Overlay to blend skyline into deep space background
    final overlayPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF050B18),
          Colors.transparent,
        ],
        stops: [0.0, 0.45],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), overlayPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Animated Loading Dots Circle Widget
class _AnimatedLoadingSpinner extends StatefulWidget {
  const _AnimatedLoadingSpinner();

  @override
  State<_AnimatedLoadingSpinner> createState() => _AnimatedLoadingSpinnerState();
}

class _AnimatedLoadingSpinnerState extends State<_AnimatedLoadingSpinner>
    with SingleTickerProviderStateMixin {
  late AnimationController _spinnerController;

  @override
  void initState() {
    super.initState();
    _spinnerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _spinnerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _spinnerController,
      builder: (context, child) {
        return SizedBox(
          width: 32,
          height: 32,
          child: CustomPaint(
            painter: _DotsSpinnerPainter(progress: _spinnerController.value),
          ),
        );
      },
    );
  }
}

class _DotsSpinnerPainter extends CustomPainter {
  final double progress;

  _DotsSpinnerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    const dotCount = 8;

    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < dotCount; i++) {
      final angle = (i * (2 * math.pi / dotCount)) + (progress * 2 * math.pi);
      final dotOffset = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      // Rotational opacity decay
      final opacity = ((i + 1) / dotCount).clamp(0.2, 1.0);
      dotPaint.color = const Color(0xFF38BDF8).withOpacity(opacity);

      final dotRadius = 1.8 + (opacity * 1.4);
      canvas.drawCircle(dotOffset, dotRadius, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DotsSpinnerPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
