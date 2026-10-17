import 'package:flutter/material.dart';
import '../common/app_colors.dart';
import '../common/app_string.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedBottomIndex = 0;
  bool _isWishlisted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header & Search Area (Fixed Header)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 8),
              child: Column(
                children: [
                  _buildTopHeaderBar(),
                  const SizedBox(height: 14),
                  _buildSearchBar(),
                ],
              ),
            ),

            // Scrollable Main Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top 4 Action Shortcut Grid (Buy, Sell, Find Job, Hire Worker)
                    _buildTopActionShortcuts(),

                    const SizedBox(height: 20),

                    // Promotional Banner ("Grow Together with Linkora")
                    _buildPromotionalBanner(),

                    const SizedBox(height: 22),

                    // Popular Categories Section
                    _buildPopularCategoriesSection(),

                    const SizedBox(height: 24),

                    // Recommended for You Section
                    _buildRecommendedSection(),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  /// 1. Top Header Bar (Location + Notification + User Avatar)
  Widget _buildTopHeaderBar() {
    return Row(
      children: [
        // Location Selector
        InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: Color(0xFF1E293B),
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  AppStrings.locationDefault,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF1E293B),
                  size: 22,
                ),
              ],
            ),
          ),
        ),

        const Spacer(),

        // Notification Bell Icon with Badge
        Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Color(0xFF1E293B),
                  size: 22,
                ),
                onPressed: () {},
              ),
            ),
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444), // Red notification dot
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(width: 12),

        // User Avatar
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primaryCyan, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryCyan.withOpacity(0.25),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipOval(
            child: CustomPaint(
              painter: _UserAvatarPainter(),
            ),
          ),
        ),
      ],
    );
  }

  /// 2. Search Bar
  Widget _buildSearchBar() {
    return Container(
      width: double.infinity,
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: Color(0xFF64748B),
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: AppStrings.searchHint,
                hintStyle: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 3. Top 4 Action Shortcuts Grid (Buy, Sell, Find Job, Hire Worker)
  Widget _buildTopActionShortcuts() {
    return Row(
      children: [
        Expanded(
          child: _buildShortcutCard(
            label: AppStrings.buyAction,
            icon: Icons.shopping_cart_rounded,
            iconColor: const Color(0xFF2563EB),
            bgColor: const Color(0xFFEFF6FF),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildShortcutCard(
            label: AppStrings.sellAction,
            icon: Icons.shopping_bag_rounded,
            iconColor: const Color(0xFF0D9488),
            bgColor: const Color(0xFFCCFBF1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildShortcutCard(
            label: AppStrings.findJobAction,
            icon: Icons.work_rounded,
            iconColor: const Color(0xFF1D4ED8),
            bgColor: const Color(0xFFE0F2FE),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildShortcutCard(
            label: AppStrings.hireWorkerAction,
            icon: Icons.groups_rounded,
            iconColor: const Color(0xFF3B82F6),
            bgColor: const Color(0xFFEEF2FF),
          ),
        ),
      ],
    );
  }

  Widget _buildShortcutCard({
    required String label,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      height: 96,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: iconColor.withOpacity(0.12), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: iconColor.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 4. Promotional Banner ("Grow Together with Linkora")
  Widget _buildPromotionalBanner() {
    return Container(
      width: double.infinity,
      height: 128,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF93C5FD),
            Color(0xFFBFDBFE),
            Color(0xFFE0F2FE),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3B82F6).withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Text Details
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppStrings.bannerTitle,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.bannerSubtitle,
                    style: const TextStyle(
                      color: Color(0xFF334155),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Right Vector Illustration
            Positioned(
              right: -10,
              top: 0,
              bottom: 0,
              width: 140,
              child: CustomPaint(
                painter: _BannerIllustrationPainter(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 5. Popular Categories Section
  Widget _buildPopularCategoriesSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.popularCategories,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(
              onPressed: () {},
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                AppStrings.seeAll,
                style: const TextStyle(
                  color: Color(0xFF2563EB),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(
              child: _buildCategoryItem(
                label: AppStrings.electronics,
                icon: Icons.tv_rounded,
                badgeColor: const Color(0xFF3B82F6),
              ),
            ),
            Expanded(
              child: _buildCategoryItem(
                label: AppStrings.vehicles,
                icon: Icons.directions_car_filled_rounded,
                badgeColor: const Color(0xFFF59E0B),
              ),
            ),
            Expanded(
              child: _buildCategoryItem(
                label: AppStrings.jobs,
                icon: Icons.work_rounded,
                badgeColor: const Color(0xFF2563EB),
              ),
            ),
            Expanded(
              child: _buildCategoryItem(
                label: AppStrings.services,
                icon: Icons.groups_rounded,
                badgeColor: const Color(0xFF10B981),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCategoryItem({
    required String label,
    required IconData icon,
    required Color badgeColor,
  }) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: badgeColor.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF1E293B),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// 6. Recommended for You Section (Sony Headphones Card)
  Widget _buildRecommendedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.recommendedForYou,
          style: const TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 14),

        // Product Card (Matching image)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Product Image (Sony Headphones)
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: CustomPaint(
                  painter: _HeadphonesPainter(),
                ),
              ),

              const SizedBox(width: 14),

              // Product Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // "For Sale" Green Pill Tag
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'For Sale',
                            style: TextStyle(
                              color: Color(0xFF15803D),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        // Heart / Wishlist Icon
                        IconButton(
                          icon: Icon(
                            _isWishlisted ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: _isWishlisted ? const Color(0xFFEF4444) : const Color(0xFF64748B),
                            size: 22,
                          ),
                          onPressed: () {
                            setState(() {
                              _isWishlisted = !_isWishlisted;
                            });
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      'Sony Headphones',
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    const Text(
                      '₹3,999',
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 4),

                    const Row(
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          color: Color(0xFF64748B),
                          size: 14,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Bengaluru • 2 km',
                          style: TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 7. Bottom Navigation Bar
  Widget _buildBottomNavigationBar() {
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: const Color(0xFFE2E8F0), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.home_rounded, AppStrings.homeTab),
          _buildNavItem(1, Icons.storefront_rounded, AppStrings.marketplaceTab),
          _buildNavItem(2, Icons.work_outline_rounded, AppStrings.jobsTab),
          _buildNavItem(3, Icons.chat_bubble_outline_rounded, AppStrings.chatsTab),
          _buildNavItem(4, Icons.person_outline_rounded, AppStrings.profileTab),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _selectedBottomIndex == index;
    final color = isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B);

    return InkWell(
      onTap: () {
        setState(() {
          _selectedBottomIndex = index;
        });
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// CustomPainter for User Avatar Graphic
class _UserAvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final bgPaint = Paint()..color = const Color(0xFFFDBA74);
    canvas.drawCircle(center, size.width / 2, bgPaint);

    final hairPaint = Paint()..color = const Color(0xFF451A03);
    canvas.drawCircle(Offset(center.dx, center.dy - 6), 14, hairPaint);

    final skinPaint = Paint()..color = const Color(0xFFFED7AA);
    canvas.drawCircle(Offset(center.dx, center.dy - 2), 11, skinPaint);

    final shirtPaint = Paint()..color = const Color(0xFF1E3A8A);
    final shirtPath = Path();
    shirtPath.moveTo(0, size.height);
    shirtPath.lineTo(size.width, size.height);
    shirtPath.lineTo(size.width * 0.8, size.height * 0.65);
    shirtPath.lineTo(size.width * 0.2, size.height * 0.65);
    shirtPath.close();
    canvas.drawPath(shirtPath, shirtPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// CustomPainter for Banner Character Illustration
class _BannerIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);

    // Leaves
    final leafPaint = Paint()..color = const Color(0xFF16A34A);
    canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.7), 20, leafPaint);
    canvas.drawCircle(Offset(size.width * 0.35, size.height * 0.8), 24, leafPaint);

    // Character Head
    final headPaint = Paint()..color = const Color(0xFFFDBA74);
    canvas.drawCircle(Offset(center.dx + 10, center.dy - 18), 16, headPaint);

    final hairPaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx + 10, center.dy - 20), radius: 17),
      3.14,
      3.14,
      true,
      hairPaint,
    );

    // Yellow Top
    final shirtPaint = Paint()..color = const Color(0xFFEAB308);
    final shirtPath = Path();
    shirtPath.moveTo(center.dx - 10, size.height);
    shirtPath.lineTo(center.dx + 35, size.height);
    shirtPath.lineTo(center.dx + 25, center.dy);
    shirtPath.lineTo(center.dx - 5, center.dy);
    shirtPath.close();
    canvas.drawPath(shirtPath, shirtPaint);

    // Laptop
    final laptopPaint = Paint()..color = const Color(0xFF6366F1);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx - 22, center.dy + 8, 36, 22),
        const Radius.circular(4),
      ),
      laptopPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// CustomPainter for Sony Headphones Product Image
class _HeadphonesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final bandPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    // Headband Arc
    canvas.drawArc(
      Rect.fromCircle(center: Offset(center.dx, center.dy + 4), radius: 28),
      3.14,
      3.14,
      false,
      bandPaint,
    );

    // Earcups
    final cupPaint = Paint()..color = const Color(0xFF0F172A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx - 36, center.dy, 18, 28),
        const Radius.circular(8),
      ),
      cupPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(center.dx + 18, center.dy, 18, 28),
        const Radius.circular(8),
      ),
      cupPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
