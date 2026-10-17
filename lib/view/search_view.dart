import 'package:flutter/material.dart';
import '../common/app_colors.dart';
import '../common/app_string.dart';

class SearchView extends StatefulWidget {
  final String initialQuery;

  const SearchView({
    super.key,
    this.initialQuery = 'laptop',
  });

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _searchController;
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;

  int _selectedCategoryIndex = 0;
  final List<String> _categories = [
    AppStrings.searchCategoryAll,
    AppStrings.searchCategoryProducts,
    AppStrings.searchCategoryBuy,
    AppStrings.searchCategoryJobs,
    AppStrings.searchCategoryWorkers,
  ];

  final Set<int> _wishlistedItems = {};

  final List<_SearchResultItem> _allResults = [
    _SearchResultItem(
      id: 1,
      title: 'Dell Laptop i5',
      price: '₹28,000',
      location: 'Bengaluru • 3 km',
      isForSale: true,
      category: AppStrings.searchCategoryProducts,
      imageType: _LaptopImageType.dell,
    ),
    _SearchResultItem(
      id: 2,
      title: 'Looking for Laptop',
      price: 'Budget: ₹25,000',
      location: 'Bengaluru • 5 km',
      isForSale: false,
      category: AppStrings.searchCategoryBuy,
      imageType: _LaptopImageType.looking,
    ),
    _SearchResultItem(
      id: 3,
      title: 'HP Laptop',
      price: '₹32,000',
      location: 'Bengaluru • 6 km',
      isForSale: true,
      category: AppStrings.searchCategoryProducts,
      imageType: _LaptopImageType.hp,
    ),
    _SearchResultItem(
      id: 4,
      title: 'MacBook Air M1',
      price: '₹54,000',
      location: 'Bengaluru • 8 km',
      isForSale: true,
      category: AppStrings.searchCategoryProducts,
      imageType: _LaptopImageType.macbook,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animController.dispose();
    super.dispose();
  }

  List<_SearchResultItem> get _filteredResults {
    if (_selectedCategoryIndex == 0) return _allResults;
    final selectedCat = _categories[_selectedCategoryIndex];
    return _allResults.where((item) => item.category == selectedCat).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              // Top Bar (Back Button + Search Bar + Filter Options Icon)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 16, 8),
                child: Row(
                  children: [
                    // Back Button
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Color(0xFF0F172A),
                        size: 20,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 4),

                    // Search Input Box
                    Expanded(
                      child: Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF4FE),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              color: Color(0xFF64748B),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                style: const TextStyle(
                                  color: Color(0xFF0F172A),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            if (_searchController.text.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _searchController.clear();
                                  });
                                },
                                child: const Icon(
                                  Icons.cancel_rounded,
                                  color: Color(0xFF94A3B8),
                                  size: 18,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Filter Sliders Icon Button
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: Color(0xFF0F172A),
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Category Tabs (All, Products, Buy, Jobs, Workers)
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedCategoryIndex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategoryIndex = index;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 22),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _categories[index],
                              style: TextStyle(
                                color: isSelected
                                    ? const Color(0xFF2563EB)
                                    : const Color(0xFF475569),
                                fontSize: 15,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            // Underline Indicator for active tab
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              height: 3,
                              width: isSelected ? 24 : 0,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2563EB),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const Divider(color: Color(0xFFE2E8F0), height: 1),

              const SizedBox(height: 12),

              // Filter Pills Row (Location v, Price v, Sort v)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _buildFilterPill(AppStrings.filterLocation),
                    const SizedBox(width: 10),
                    _buildFilterPill(AppStrings.filterPrice),
                    const SizedBox(width: 10),
                    _buildFilterPill(AppStrings.filterSort),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Search Results Animated List
              Expanded(
                child: _filteredResults.isEmpty
                    ? const Center(
                        child: Text(
                          'No results found',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        physics: const BouncingScrollPhysics(),
                        itemCount: _filteredResults.length,
                        itemBuilder: (context, index) {
                          final item = _filteredResults[index];
                          return TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0.0, end: 1.0),
                            duration: Duration(milliseconds: 400 + (index * 120)),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              return Transform.translate(
                                offset: Offset(0, 30 * (1.0 - value)),
                                child: Opacity(
                                  opacity: value,
                                  child: child,
                                ),
                              );
                            },
                            child: _buildResultCard(item),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF1E293B),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF64748B),
            size: 18,
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(_SearchResultItem item) {
    final isWishlisted = _wishlistedItems.contains(item.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Laptop Image Area
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: CustomPaint(
              painter: _LaptopImagePainter(type: item.imageType),
            ),
          ),

          const SizedBox(width: 14),

          // Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Tag Badge ("For Sale" or "Buy")
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: item.isForSale
                            ? const Color(0xFFDCFCE7) // Light Green
                            : const Color(0xFFECE9FE), // Light Purple
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        item.isForSale ? AppStrings.forSale : AppStrings.forBuy,
                        style: TextStyle(
                          color: item.isForSale
                              ? const Color(0xFF15803D)
                              : const Color(0xFF6D28D9),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),

                    // Favorite / Wishlist Heart Icon
                    IconButton(
                      icon: Icon(
                        isWishlisted
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isWishlisted
                            ? const Color(0xFFEF4444)
                            : const Color(0xFF64748B),
                        size: 22,
                      ),
                      onPressed: () {
                        setState(() {
                          if (isWishlisted) {
                            _wishlistedItems.remove(item.id);
                          } else {
                            _wishlistedItems.add(item.id);
                          }
                        });
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // Title
                Text(
                  item.title,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                // Price / Budget
                Text(
                  item.price,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 4),

                // Location & Distance
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: Color(0xFF64748B),
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item.location,
                      style: const TextStyle(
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
    );
  }
}

enum _LaptopImageType { dell, looking, hp, macbook }

class _SearchResultItem {
  final int id;
  final String title;
  final String price;
  final String location;
  final bool isForSale;
  final String category;
  final _LaptopImageType imageType;

  _SearchResultItem({
    required this.id,
    required this.title,
    required this.price,
    required this.location,
    required this.isForSale,
    required this.category,
    required this.imageType,
  });
}

/// CustomPainter to render realistic Laptop graphics for search result cards
class _LaptopImagePainter extends CustomPainter {
  final _LaptopImageType type;

  _LaptopImagePainter({required this.type});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final screenPaint = Paint()..style = PaintingStyle.fill;
    final bodyPaint = Paint()..color = const Color(0xFF334155);

    switch (type) {
      case _LaptopImageType.dell:
      case _LaptopImageType.hp:
        // Open Laptop Display Screen
        screenPaint.shader = const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(center.dx - 32, center.dy - 35, 64, 44));

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(center.dx - 32, center.dy - 35, 64, 44),
            const Radius.circular(6),
          ),
          screenPaint,
        );

        // Screen Bezel Outer Frame
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(center.dx - 35, center.dy - 38, 70, 48),
            const Radius.circular(8),
          ),
          Paint()
            ..color = const Color(0xFF0F172A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );

        // Laptop Keyboard Base
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(center.dx - 42, center.dy + 10, 84, 12),
            const Radius.circular(4),
          ),
          bodyPaint,
        );
        break;

      case _LaptopImageType.looking:
      case _LaptopImageType.macbook:
        // Dark Sleek Laptop
        screenPaint.shader = const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF2563EB)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(center.dx - 34, center.dy - 32, 68, 46));

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(center.dx - 34, center.dy - 32, 68, 46),
            const Radius.circular(6),
          ),
          screenPaint,
        );

        // Laptop Base
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(center.dx - 44, center.dy + 14, 88, 10),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFF1E293B),
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
