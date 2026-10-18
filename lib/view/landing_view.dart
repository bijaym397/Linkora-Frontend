import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../common/app_colors.dart';
import '../common/app_string.dart';
import '../common/sp_helper.dart';
import 'home_view.dart';
import 'login_view.dart';

class LandingView extends StatefulWidget {
  const LandingView({super.key});

  @override
  State<LandingView> createState() => _LandingViewState();
}

class _LandingViewState extends State<LandingView> {
  late final PageController _pageController;
  Timer? _autoScrollTimer;
  int _currentPage = 0;

  final List<_OnboardingItem> _slides = [
    _OnboardingItem(
      title: AppStrings.onboardingTitle1,
      description: AppStrings.onboardingDesc1,
      accentColor: AppColors.primaryCyan,
      secondaryColor: AppColors.primaryBlue,
      type: _SlideType.welcome,
    ),
    _OnboardingItem(
      title: AppStrings.onboardingTitle2,
      description: AppStrings.onboardingDesc2,
      accentColor: AppColors.buySellPurpleLight,
      secondaryColor: AppColors.buySellPurple,
      type: _SlideType.buySell,
    ),
    _OnboardingItem(
      title: AppStrings.onboardingTitle3,
      description: AppStrings.onboardingDesc3,
      accentColor: AppColors.findJobBlueLight,
      secondaryColor: AppColors.findJobBlue,
      type: _SlideType.findJob,
    ),
    _OnboardingItem(
      title: AppStrings.onboardingTitle4,
      description: AppStrings.onboardingDesc4,
      accentColor: AppColors.hireWorkerTealLight,
      secondaryColor: AppColors.smartSearchCyan,
      type: _SlideType.hireAndSearch,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoScrollTimer();
  }

  void _startAutoScrollTimer() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(const Duration(milliseconds: 3800), (timer) {
      if (!mounted) return;
      final nextPage = (_currentPage + 1) % _slides.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _resetAutoScrollTimer() {
    _startAutoScrollTimer();
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _onNextPressed() {
    if (_currentPage < _slides.length - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() async {
    _autoScrollTimer?.cancel();
    await SPHelper.setIsFirstTime(false);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const LoginView(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  void _navigateToLogin() {
    _autoScrollTimer?.cancel();
    if (!mounted) return;
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const LoginView(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentSlide = _slides[_currentPage];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background Gradient Animation
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.0, -0.3),
                radius: 1.3,
                colors: [
                  currentSlide.accentColor.withOpacity(0.18),
                  AppColors.backgroundSecondary,
                  AppColors.background,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top Action Bar with Skip Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Header Brand Pill
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceDark,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.cardBorder, width: 1),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: currentSlide.accentColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              AppStrings.appName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Skip Button
                      TextButton(
                        onPressed: _finishOnboarding,
                        child: const Text(
                          AppStrings.skip,
                          style: TextStyle(
                            color: Color(0xFFFFC107), // Golden accent like reference image
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 4-Page Auto Scrolling Slider Content
                Expanded(
                  child: Listener(
                    onPointerDown: (_) => _resetAutoScrollTimer(),
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _slides.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                        _resetAutoScrollTimer();
                      },
                      itemBuilder: (context, index) {
                        final slide = _slides[index];
                        return _buildSlidePage(slide);
                      },
                    ),
                  ),
                ),

                // Bottom Controls: Page Indicators + Next/Get Started Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Animated Indicator Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          _slides.length,
                          (index) => GestureDetector(
                            onTap: () {
                              _pageController.animateToPage(
                                index,
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeInOut,
                              );
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 350),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: _currentPage == index ? 32.0 : 8.0,
                              height: 8.0,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                color: _currentPage == index
                                    ? slideColorForIndex(index)
                                    : Colors.white24,
                                boxShadow: _currentPage == index
                                    ? [
                                        BoxShadow(
                                          color: slideColorForIndex(index).withOpacity(0.6),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : [],
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Main Button ("Next" or "Get Started")
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              colors: [
                                currentSlide.accentColor,
                                currentSlide.secondaryColor,
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: currentSlide.accentColor.withOpacity(0.45),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: _onNextPressed,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _currentPage == _slides.length - 1
                                      ? AppStrings.getStarted
                                      : AppStrings.next,
                                  style: const TextStyle(
                                    color: Color(0xFF020617),
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  _currentPage == _slides.length - 1
                                      ? Icons.stars_rounded
                                      : Icons.arrow_forward_rounded,
                                  color: const Color(0xFF020617),
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color slideColorForIndex(int index) {
    return _slides[index].accentColor;
  }

  Widget _buildSlidePage(_OnboardingItem slide) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 3D Illustration Graphics
          Expanded(
            flex: 6,
            child: Center(
              child: CustomPaint(
                size: const Size(260, 260),
                painter: _SlideIllustrationPainter(
                  type: slide.type,
                  accentColor: slide.accentColor,
                  secondaryColor: slide.secondaryColor,
                ),
              ),
            ),
          ),

          // Title & Description Text Block
          Expanded(
            flex: 4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [
                      Colors.white,
                      slide.accentColor.withOpacity(0.9),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ).createShader(bounds),
                  child: Text(
                    slide.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    slide.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.5,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _SlideType { welcome, buySell, findJob, hireAndSearch }

class _OnboardingItem {
  final String title;
  final String description;
  final Color accentColor;
  final Color secondaryColor;
  final _SlideType type;

  _OnboardingItem({
    required this.title,
    required this.description,
    required this.accentColor,
    required this.secondaryColor,
    required this.type,
  });
}

/// Dedicated CustomPainter rendering 3D-styled graphics for each slide page
class _SlideIllustrationPainter extends CustomPainter {
  final _SlideType type;
  final Color accentColor;
  final Color secondaryColor;

  _SlideIllustrationPainter({
    required this.type,
    required this.accentColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Glowing Radial Background Aura
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withOpacity(0.35),
          secondaryColor.withOpacity(0.12),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: size.width * 0.55));

    canvas.drawCircle(center, size.width * 0.55, auraPaint);

    switch (type) {
      case _SlideType.welcome:
        _drawWelcomeGraphic(canvas, size, center);
        break;
      case _SlideType.buySell:
        _drawBuySellGraphic(canvas, size, center);
        break;
      case _SlideType.findJob:
        _drawFindJobGraphic(canvas, size, center);
        break;
      case _SlideType.hireAndSearch:
        _drawHireAndSearchGraphic(canvas, size, center);
        break;
    }
  }

  void _drawWelcomeGraphic(Canvas canvas, Size size, Offset center) {
    // 3D Glowing Coin / Linkora Emblem
    final coinPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          accentColor,
          secondaryColor,
          const Color(0xFF00E5FF),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromCircle(center: center, radius: 70));

    // Base Coin Disk
    canvas.drawCircle(center, 65, coinPaint);

    // Inner Ring Contour
    final ringPaint = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, 54, ringPaint);

    // Linkora Stylized 'S' Emblem inside coin
    final logoPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(center.dx - 22, center.dy + 18);
    path.cubicTo(
      center.dx - 38, center.dy - 10,
      center.dx - 10, center.dy - 32,
      center.dx + 4, center.dy - 16,
    );
    path.cubicTo(
      center.dx + 20, center.dy,
      center.dx + 38, center.dy + 20,
      center.dx + 18, center.dy + 30,
    );

    canvas.drawPath(path, logoPaint);

    // Orbiting Glowing Particle Nodes
    final dotPaint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 6; i++) {
      final angle = i * (math.pi / 3);
      final dotPos = Offset(
        center.dx + 88 * math.cos(angle),
        center.dy + 88 * math.sin(angle),
      );
      dotPaint.color = accentColor.withOpacity(0.8);
      canvas.drawCircle(dotPos, 6, dotPaint);
      dotPaint.color = accentColor.withOpacity(0.25);
      canvas.drawCircle(dotPos, 12, dotPaint);
    }
  }

  void _drawBuySellGraphic(Canvas canvas, Size size, Offset center) {
    final paint = Paint()..style = PaintingStyle.fill;

    // 3D Marketplace Smartphone Frame
    paint.color = const Color(0xFF1E1B4B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx - 42, center.dy - 65, 84, 130),
        const Radius.circular(16),
      ),
      paint,
    );

    // Smartphone Screen Gradient
    paint.shader = LinearGradient(
      colors: [accentColor, secondaryColor],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromLTWH(center.dx - 38, center.dy - 60, 76, 120));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx - 38, center.dy - 60, 76, 120),
        const Radius.circular(12),
      ),
      paint,
    );
    paint.shader = null;

    // Shopping Cart Badge floating top-right
    paint.color = Colors.white;
    canvas.drawCircle(Offset(center.dx + 42, center.dy - 35), 24, paint);
    paint.color = accentColor;
    canvas.drawCircle(Offset(center.dx + 42, center.dy - 35), 20, paint);

    // Cart Icon Representation
    final cartPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final cartPath = Path();
    cartPath.moveTo(center.dx + 32, center.dy - 40);
    cartPath.lineTo(center.dx + 38, center.dy - 40);
    cartPath.lineTo(center.dx + 44, center.dy - 30);
    cartPath.lineTo(center.dx + 52, center.dy - 30);
    canvas.drawPath(cartPath, cartPaint);

    // Product Sneakers / Tag floating bottom-left
    paint.color = const Color(0xFF38BDF8);
    canvas.drawCircle(Offset(center.dx - 45, center.dy + 35), 20, paint);
  }

  void _drawFindJobGraphic(Canvas canvas, Size size, Offset center) {
    final paint = Paint()..style = PaintingStyle.fill;

    // 3D Laptop Device
    paint.color = const Color(0xFF1E293B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx - 55, center.dy - 35, 110, 68),
        const Radius.circular(10),
      ),
      paint,
    );

    // Laptop Display Screen
    paint.shader = LinearGradient(
      colors: [accentColor, secondaryColor],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromLTWH(center.dx - 50, center.dy - 30, 100, 58));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx - 50, center.dy - 30, 100, 58),
        const Radius.circular(6),
      ),
      paint,
    );
    paint.shader = null;

    // Laptop Base
    paint.color = const Color(0xFF334155);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx - 68, center.dy + 33, 136, 12),
        const Radius.circular(6),
      ),
      paint,
    );

    // Floating Career / Briefcase Badge
    paint.color = const Color(0xFF2563EB);
    canvas.drawCircle(Offset(center.dx + 48, center.dy - 40), 22, paint);

    // Briefcase handle
    final handlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRect(
      Rect.fromLTWH(center.dx + 40, center.dy - 46, 16, 12),
      handlePaint,
    );
  }

  void _drawHireAndSearchGraphic(Canvas canvas, Size size, Offset center) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Worker Hardhat Graphic
    paint.color = const Color(0xFFF59E0B);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx - 22, center.dy - 10), radius: 36),
      3.14,
      3.14,
      true,
      paint,
    );

    // Hardhat Brim
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx - 62, center.dy - 12, 80, 10),
        const Radius.circular(5),
      ),
      paint,
    );

    // Wrench Tool
    final toolPaint = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(center.dx - 52, center.dy + 12),
      Offset(center.dx - 18, center.dy + 48),
      toolPaint,
    );

    // Smart Search Magnifying Glass
    final lensPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;

    canvas.drawCircle(Offset(center.dx + 28, center.dy - 10), 30, lensPaint);

    final glassFill = Paint()..color = accentColor.withOpacity(0.2);
    canvas.drawCircle(Offset(center.dx + 28, center.dy - 10), 26, glassFill);

    final handleLine = Paint()
      ..color = secondaryColor
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(center.dx + 48, center.dy + 12),
      Offset(center.dx + 68, center.dy + 36),
      handleLine,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
