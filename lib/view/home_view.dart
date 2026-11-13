import 'package:flutter/material.dart';
import '../common/app_colors.dart';
import '../common/app_string.dart';
import '../common/sp_helper.dart';
import '../models/category_models.dart';
import '../services/auth_service.dart';
import '../services/category_service.dart';
import 'admin_category_view.dart';
import 'login_view.dart';
import 'search_view.dart';
import 'sell_product_listing_view.dart';
import 'terms_conditions_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with TickerProviderStateMixin {
  int _selectedBottomIndex = 0;
  bool _isWishlisted = false;
  String _selectedMainCategoryId = 'all';

  late final AnimationController _fabPulseController;
  late final Animation<double> _fabPulseAnimation;

  @override
  void initState() {
    super.initState();

    _fabPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _fabPulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(
        parent: _fabPulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _fabPulseController.dispose();
    super.dispose();
  }

  void _openGlobalSearch([String query = 'laptop']) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SearchView(initialQuery: query),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.05),
                end: Offset.zero,
              ).animate(
                CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                ),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      // Animated Page Switcher between 4 main tabs
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.02, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: _buildSelectedTabPage(_selectedBottomIndex),
        ),
      ),

      // Circular Floating Action Button with Glowing Circular Border Ring
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: ScaleTransition(
        scale: _fabPulseAnimation,
        child: Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [
                AppColors.primaryCyan,
                AppColors.primaryLightBlue,
                AppColors.primaryBlue,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryCyan.withOpacity(0.45),
                blurRadius: 16,
                spreadRadius: 2,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.background,
              border: Border.all(
                color: AppColors.primaryCyan,
                width: 2.5,
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const SellProductListingView(),
                    ),
                  );
                },
                child: const Center(
                  child: Icon(
                    Icons.add_rounded,
                    color: AppColors.primaryCyan,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),

      // 4-Item Bottom Navigation Bar
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  /// Returns the corresponding view widget for each of the 4 bottom tabs
  Widget _buildSelectedTabPage(int index) {
    final isLogin = SPHelper.getIsLogin();

    switch (index) {
      case 0:
        return _buildHomeTabPage();
      case 1:
        return isLogin
            ? _buildFavoriteTabPage()
            : _buildGuestLoginRequiredPrompt('Favorites', Icons.favorite_rounded);
      case 2:
        return isLogin
            ? _buildChatTabPage()
            : _buildGuestLoginRequiredPrompt('Chats & Messages', Icons.chat_bubble_rounded);
      case 3:
        return _buildProfileTabPage();
      default:
        return _buildHomeTabPage();
    }
  }

  /// Animated Prompt Banner shown when Guest Users attempt to access Login-only Features
  Widget _buildGuestLoginRequiredPrompt(String featureName, IconData icon) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.85 + (0.15 * value),
          child: Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withOpacity(0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Glowing Icon Badge
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.primaryCyan,
                        AppColors.primaryLightBlue,
                        AppColors.primaryBlue,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryCyan.withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 36),
                ),

                const SizedBox(height: 20),

                // Title
                const Text(
                  'Sign In Required',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 10),

                // Subtitle
                Text(
                  'Please sign in to access your $featureName and unlock all marketplace features.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 28),

                // "Sign In Now" Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: AppColors.primaryGradient,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x6600F2FE),
                          blurRadius: 16,
                          offset: Offset(0, 4),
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
                      onPressed: () {
                        Navigator.of(context).push(
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) =>
                                const LoginView(),
                            transitionsBuilder:
                                (context, animation, secondaryAnimation, child) {
                              return FadeTransition(
                                  opacity: animation, child: child);
                            },
                            transitionDuration:
                                const Duration(milliseconds: 400),
                          ),
                        );
                      },
                      child: const Text(
                        'Sign In Now',
                        style: TextStyle(
                          color: Color(0xFF020617),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= TAB 0: HOME TAB PAGE =================
  Widget _buildHomeTabPage() {
    return Column(
      key: const ValueKey('home_tab'),
      children: [
        // Fixed Top Header & Search Bar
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

        // Scrollable Home Feed
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopActionShortcuts(),
                const SizedBox(height: 20),
                _buildPromotionalBanner(),
                const SizedBox(height: 22),
                _buildPopularCategoriesSection(),
                const SizedBox(height: 24),
                _buildRecommendedSection(),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ================= TAB 1: FAVORITE TAB PAGE =================
  Widget _buildFavoriteTabPage() {
    return Column(
      key: const ValueKey('favorite_tab'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Icon(Icons.favorite_rounded, color: Color(0xFFEF4444), size: 28),
              const SizedBox(width: 10),
              Text(
                AppStrings.favoriteTab,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            physics: const BouncingScrollPhysics(),
            children: [
              _buildRecommendedSection(),
            ],
          ),
        ),
      ],
    );
  }

  // ================= TAB 2: CHAT TAB PAGE =================
  Widget _buildChatTabPage() {
    return Column(
      key: const ValueKey('chat_tab'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              const Icon(Icons.chat_bubble_rounded, color: Color(0xFF2563EB), size: 28),
              const SizedBox(width: 10),
              Text(
                AppStrings.chatTab,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            physics: const BouncingScrollPhysics(),
            itemCount: 4,
            itemBuilder: (context, index) {
              final names = ['Ankit Kumar', 'Priya Sharma', 'Rahul Verma', 'Sneha Patel'];
              final messages = [
                'Is the Sony Headphones still available?',
                'I am interested in hiring a technician.',
                'Can we negotiate the price?',
                'Thanks for the quick response!'
              ];
              final times = ['2m ago', '1h ago', '3h ago', '1d ago'];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primaryLightBlue.withOpacity(0.2),
                      child: Text(
                        names[index][0],
                        style: const TextStyle(
                          color: Color(0xFF2563EB),
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                names[index],
                                style: const TextStyle(
                                  color: Color(0xFF0F172A),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                times[index],
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            messages[index],
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ================= TAB 3: PROFILE TAB PAGE =================
  Widget _buildProfileTabPage() {
    final name = SPHelper.getFullName().isNotEmpty
        ? SPHelper.getFullName()
        : 'Linkora User';
    final email = SPHelper.getEmailID().isNotEmpty
        ? SPHelper.getEmailID()
        : 'user@linkora.com';
    final userImage = SPHelper.getUserImage();
    final isLogin = SPHelper.getIsLogin();

    return SingleChildScrollView(
      key: const ValueKey('profile_tab'),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Profile Avatar
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primaryCyan, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryCyan.withOpacity(0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child: userImage.isNotEmpty
                  ? Image.network(
                      userImage,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => CustomPaint(
                        painter: _UserAvatarPainter(),
                      ),
                    )
                  : CustomPaint(
                      painter: _UserAvatarPainter(),
                    ),
            ),
          ),
          const SizedBox(height: 14),

          // Name
          Text(
            name,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),

          // Email
          Text(
            email,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 10),

          // Login Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: isLogin
                  ? const Color(0xFFDCFCE7)
                  : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isLogin
                    ? const Color(0xFF16A34A).withOpacity(0.3)
                    : const Color(0xFFD97706).withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isLogin ? Icons.verified_rounded : Icons.account_circle_outlined,
                  size: 14,
                  color: isLogin ? const Color(0xFF15803D) : const Color(0xFFB45309),
                ),
                const SizedBox(width: 6),
                Text(
                  isLogin ? 'Logged In via Google' : 'Guest Account',
                  style: TextStyle(
                    color: isLogin ? const Color(0xFF15803D) : const Color(0xFFB45309),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // Admin Category Management Menu Tile (Only visible if User UID is in `admins` collection)
          FutureBuilder<bool>(
            future: AuthService().checkIsAdmin(SPHelper.getUserID()),
            builder: (context, snapshot) {
              final isAdmin = snapshot.data ?? false;
              if (!isAdmin) return const SizedBox.shrink();

              return _buildProfileMenuTile(
                Icons.admin_panel_settings_outlined,
                'Manage Categories & Subcategories',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const AdminCategoryView()),
                  );
                },
              );
            },
          ),
          _buildProfileMenuTile(Icons.person_outline_rounded, AppStrings.myProfile),
          _buildProfileMenuTile(Icons.favorite_outline_rounded, AppStrings.myWishlist),
          _buildProfileMenuTile(Icons.star_outline_rounded, AppStrings.rateApp),
          _buildProfileMenuTile(Icons.share_outlined, AppStrings.shareFriends),
          _buildProfileMenuTile(
            Icons.description_outlined,
            AppStrings.termsConditions,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const TermsConditionsView()),
              );
            },
          ),
          _buildProfileMenuTile(
            isLogin ? Icons.logout_rounded : Icons.login_rounded,
            isLogin ? AppStrings.logout : AppStrings.login,
            isRed: isLogin,
            onTap: () async {
              if (isLogin) {
                await AuthService().signOut();
              }
              if (!mounted) return;
              Navigator.of(context).pushReplacement(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => const LoginView(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  transitionDuration: const Duration(milliseconds: 500),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileMenuTile(
    IconData icon,
    String title, {
    bool isRed = false,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isRed ? const Color(0xFFEF4444) : const Color(0xFF1E293B),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isRed ? const Color(0xFFEF4444) : const Color(0xFF0F172A),
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Color(0xFF94A3B8)),
        onTap: onTap ?? () {},
      ),
    );
  }

  /// 1. Top Header Bar
  Widget _buildTopHeaderBar() {
    final isLogin = SPHelper.getIsLogin();
    final userImage = SPHelper.getUserImage();
    final name = SPHelper.getFullName();
    final initialLetter = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Row(
      children: [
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
        Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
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
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 12),

        // User Avatar Button -> Tapping navigates to Profile Tab
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedBottomIndex = 3; // Navigate to Profile Tab
            });
          },
          child: Container(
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
              child: _buildAvatarChild(isLogin, userImage, initialLetter),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAvatarChild(bool isLogin, String userImage, String initialLetter) {
    if (!isLogin) {
      // Guest User: show current default avatar painter
      return CustomPaint(painter: _UserAvatarPainter());
    }

    if (userImage.isNotEmpty) {
      // Logged in with profile photo URL
      return Image.network(
        userImage,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildInitialAvatar(initialLetter),
      );
    }

    // Logged in without photo: show First Letter of Name
    return _buildInitialAvatar(initialLetter);
  }

  Widget _buildInitialAvatar(String initialLetter) {
    return Container(
      color: const Color(0xFF2563EB),
      child: Center(
        child: Text(
          initialLetter,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// 2. Search Bar
  Widget _buildSearchBar() {
    return GestureDetector(
      onTap: () => _openGlobalSearch('laptop'),
      child: Container(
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
            Text(
              AppStrings.searchHint,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3. Main Categories (All, Electronics, Vehicles, Jobs, Services, etc.)
  Widget _buildTopActionShortcuts() {
    return StreamBuilder<List<CategoryModel>>(
      stream: CategoryService().streamCategories(),
      builder: (context, snapshot) {
        final categories = (snapshot.hasData && snapshot.data!.isNotEmpty)
            ? snapshot.data!
            : [
                CategoryModel(id: 'all', name: 'All', iconName: 'all', colorHex: '#2563EB', order: 0),
                ...CategoryService.defaultCategories,
              ];

        return SizedBox(
          height: 96,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final isSelected = _selectedMainCategoryId == cat.id;

              return Container(
                width: 76,
                margin: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      if (_selectedMainCategoryId == cat.id && cat.id != 'all') {
                        _selectedMainCategoryId = 'all'; // Unselect back to 'All'
                      } else {
                        _selectedMainCategoryId = cat.id; // Select category
                      }
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? cat.badgeColor.withOpacity(0.18)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected ? cat.badgeColor : const Color(0xFFE2E8F0),
                        width: isSelected ? 2.0 : 1.0,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: cat.badgeColor.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isSelected ? cat.badgeColor : Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            cat.iconData,
                            color: isSelected ? Colors.white : cat.badgeColor,
                            size: 22,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          cat.name,
                          style: TextStyle(
                            color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF475569),
                            fontSize: 12,
                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.bold,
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
            },
          ),
        );
      },
    );
  }

  /// 4. Promotional Banner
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
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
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

  /// 5. Sub Categories Section (Horizontal ListView)
  Widget _buildPopularCategoriesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedMainCategoryId == 'all'
                  ? 'All Sub Categories'
                  : 'Sub Categories',
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            TextButton(
              onPressed: () => _openGlobalSearch(_selectedMainCategoryId),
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
        StreamBuilder<List<SubcategoryModel>>(
          stream: CategoryService().streamSubcategories(_selectedMainCategoryId),
          builder: (context, snapshot) {
            final subcategories = snapshot.hasData ? snapshot.data! : <SubcategoryModel>[];

            if (subcategories.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                ),
                child: const Center(
                  child: Text(
                    'No subcategories found for this category',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            }

            return SizedBox(
              height: 86,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: subcategories.length,
                itemBuilder: (context, index) {
                  final subcat = subcategories[index];
                  return Container(
                    width: 76,
                    margin: const EdgeInsets.only(right: 12),
                    child: InkWell(
                      onTap: () => _openGlobalSearch(subcat.name.toLowerCase()),
                      borderRadius: BorderRadius.circular(14),
                      child: Column(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2563EB),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF2563EB).withOpacity(0.22),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(subcat.iconData, color: Colors.white, size: 24),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            subcat.name,
                            style: const TextStyle(
                              color: Color(0xFF1E293B),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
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
      onTap: () => _openGlobalSearch(label.toLowerCase()),
      borderRadius: BorderRadius.circular(14),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: badgeColor,
              borderRadius: BorderRadius.circular(16),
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
          ),
        ],
      ),
    );
  }

  /// 6. Recommended Section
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
        GestureDetector(
          onTap: () => _openGlobalSearch('headphones'),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
            ),
            child: Row(
              children: [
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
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
                          IconButton(
                            icon: Icon(
                              _isWishlisted
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: _isWishlisted
                                  ? const Color(0xFFEF4444)
                                  : const Color(0xFF64748B),
                              size: 22,
                            ),
                            onPressed: () {
                              setState(() {
                                _isWishlisted = !_isWishlisted;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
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
        ),
      ],
    );
  }

  /// 7. Bottom Navigation Bar (4 Items: Home, Favorite, Chat, Profile)
  Widget _buildBottomNavigationBar() {
    return BottomAppBar(
      height: 68,
      color: Colors.white,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.home_rounded, AppStrings.homeTab),
          _buildNavItem(1, Icons.favorite_rounded, AppStrings.favoriteTab),
          const SizedBox(width: 48), // Gap for central circular FAB
          _buildNavItem(2, Icons.chat_bubble_rounded, AppStrings.chatTab),
          _buildNavItem(3, Icons.person_rounded, AppStrings.profileTab),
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
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 2),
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
