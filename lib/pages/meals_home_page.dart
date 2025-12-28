// ✅ File: lib/pages/meals_home_page.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Ensure these files exist in your project path
import 'app_orders_page.dart';
import 'cart_page.dart';
import 'cart_store.dart';
import 'profile_page.dart';

class MealsHomePage extends StatefulWidget {
  final String userId;
  final String username;

  const MealsHomePage({
    super.key,
    required this.userId,
    required this.username,
  });

  @override
  State<MealsHomePage> createState() => _MealsHomePageState();
}

class _MealsHomePageState extends State<MealsHomePage> {
  int _selectedIndex = 0;
  late final PageController _heroController;
  Timer? _heroTimer;
  int _heroIndex = 0;

  // Future to store the API response
  late Future<String> _apiUsername;

  // ---------------- BRAND: CAMPUS LIFE ----------------
  static const String _appName = "Campus Life";
  static const String _logoAsset = "assets/logo/Untitled design (3).png";

  // ---------------- COLORS ----------------
  static const Color _ink = Color(0xFF0F172A);
  static const Color _muted = Color(0xFF64748B);
  static const Color _card = Color(0xFFFFFFFF);
  static const Color _border = Color(0xFFE7E5E4);

  static const Color _brandA = Color(0xFF4F46E5);
  static const Color _brandB = Color(0xFF06B6D4);
  static const Color _accent = Color(0xFFF97316);
  static const Color _good = Color(0xFF22C55E);

  static const Color _bgTop = Color(0xFFF8FAFC);
  static const Color _bgBottom = Color(0xFFFFFBF0);

  final CartStore _cart = CartStore.instance;

  // ---------------- DATA ----------------
  final List<_HeroCard> _heroCards = const [
    _HeroCard(
        title: "Today’s Campus Special",
        imageUrl: "https://images.unsplash.com/photo-1546069901-ba9599a7e63c?q=80&w=500&auto=format&fit=crop"),
    _HeroCard(
        title: "Canteen Picks • Hot & Fresh",
        imageUrl: "https://images.unsplash.com/photo-1504674900247-0877df9cc836?q=80&w=500&auto=format&fit=crop"),
    _HeroCard(
        title: "Healthy Corner • Light & Clean",
        imageUrl: "https://images.unsplash.com/photo-1498837167922-ddd27525d352?q=80&w=500&auto=format&fit=crop"),
  ];

  final List<_RecommendedItem> _recommended = const [
    _RecommendedItem(
        title: "Classic Pancakes",
        price: "₹ 120",
        imageUrl: "https://images.unsplash.com/photo-1567620905732-2d1ec7bb7445?w=200&auto=format&fit=crop"),
    _RecommendedItem(
        title: "Chicken Salad",
        price: "₹ 150",
        imageUrl: "https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=200&auto=format&fit=crop"),
    _RecommendedItem(
        title: "Pasta Carbonara",
        price: "₹ 200",
        imageUrl: "https://images.unsplash.com/photo-1473093226795-af9932fe5856?w=200&auto=format&fit=crop"),
    _RecommendedItem(
        title: "Fruit Salad",
        price: "₹ 80",
        imageUrl: "https://images.unsplash.com/photo-1490818387583-1baba5e638af?w=200&auto=format&fit=crop"),
  ];

  @override
  void initState() {
    super.initState();
    _apiUsername = _getUsernameFromApi();
    _heroController = PageController(viewportFraction: 0.84, initialPage: 0);

    _heroTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_heroController.hasClients || _selectedIndex != 0) return;
      final next = (_heroIndex + 1) % _heroCards.length;
      _heroController.animateToPage(
        next,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  Future<String> _getUsernameFromApi() async {
    try {
      final response = await http.get(Uri.parse('http://localhost:9090/api/login'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['username'] ?? widget.username;
      }
    } catch (e) {
      debugPrint("Error fetching username: $e");
    }
    return widget.username;
  }

  @override
  void dispose() {
    _heroTimer?.cancel();
    _heroController.dispose();
    super.dispose();
  }

  double _parseRupee(String s) {
    final onlyDigits = s.replaceAll(RegExp(r"[^0-9.]"), "");
    return double.tryParse(onlyDigits.isEmpty ? "0" : onlyDigits) ?? 0;
  }

  void _addToCartAndOpen(_RecommendedItem item) {
    _cart.addItem(
      title: item.title,
      imageUrl: item.imageUrl,
      price: _parseRupee(item.price),
    );
    setState(() => _selectedIndex = 3);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${item.title} added to cart"), duration: const Duration(milliseconds: 900)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgTop, _bgBottom],
          ),
        ),
        child: SafeArea(
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              _homeTab(),
              const AppOrdersPage(),
              const _ScanPlaceholder(),
              const CartPage(),
              const ProfilePage(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomNav(),
    );
  }

  Widget _bottomNav() {
    return AnimatedBuilder(
      animation: _cart,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            border: Border(top: BorderSide(color: _border.withOpacity(0.9), width: 1)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 18, offset: const Offset(0, -6))],
          ),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                _NavItem(label: "Home", selected: _selectedIndex == 0, selectedIcon: Icons.home_filled, unselectedIcon: Icons.home_outlined, onTap: () => setState(() => _selectedIndex = 0)),
                _NavItem(label: "Orders", selected: _selectedIndex == 1, selectedIcon: Icons.receipt_long, unselectedIcon: Icons.receipt_long_outlined, onTap: () => setState(() => _selectedIndex = 1)),
                _NavItem(label: "Scan", selected: _selectedIndex == 2, selectedIcon: Icons.qr_code_2, unselectedIcon: Icons.qr_code_2_outlined, onTap: () => setState(() => _selectedIndex = 2)),
                _NavItem(label: "Cart", selected: _selectedIndex == 3, selectedIcon: Icons.shopping_bag, unselectedIcon: Icons.shopping_bag_outlined, badgeCount: _cart.itemCount, onTap: () => setState(() => _selectedIndex = 3)),
                _NavItem(label: "Account", selected: _selectedIndex == 4, selectedIcon: Icons.person, unselectedIcon: Icons.person_outline, onTap: () => setState(() => _selectedIndex = 4)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _homeTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 90),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _slimHeader(),
            _searchBar(),
            _heroCarouselNoOverflow(),
            _sectionTitle("Categories"),
            _categoriesRow(),
            _sectionTitle("Recommended"),
            const SizedBox(height: 2),
            ..._recommended.map(_recommendedRow),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _slimHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_brandA.withOpacity(0.16), _brandB.withOpacity(0.14), Colors.white.withOpacity(0.55)],
          ),
          border: Border.all(color: _border.withOpacity(0.9), width: 1),
        ),
        child: Row(
          children: [
            SizedBox(
              height: 34, width: 34,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(_logoAsset, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [_brandA, _brandB]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.school, color: Colors.white, size: 18),
                )),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(_appName, style: TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w900)),
                  Text("Campus Food Service", style: TextStyle(color: _muted, fontSize: 11, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: FutureBuilder<String>(
                future: _apiUsername,
                builder: (context, snapshot) {
                  String name = snapshot.hasData ? snapshot.data! : "...";
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.75),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: _border),
                      ),
                      child: Text(
                        "Hi, $name!",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _ink, fontSize: 12.5, fontWeight: FontWeight.w900),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => setState(() => _selectedIndex = 4),
              child: Container(
                height: 40, width: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [_brandA, _brandB]),
                ),
                child: const Center(child: Icon(Icons.person, color: Colors.white, size: 20)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _border),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 16, offset: const Offset(0, 10))],
        ),
        child: Row(
          children: [
            const SizedBox(width: 14),
            Icon(Icons.search, color: _brandA.withOpacity(0.95), size: 20),
            const SizedBox(width: 10),
            const Expanded(
              child: TextField(
                decoration: InputDecoration(hintText: "Search meals...", border: InputBorder.none),
                style: TextStyle(color: _ink, fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroCarouselNoOverflow() {
    return SizedBox(
      height: 235,
      child: Column(
        children: [
          SizedBox(
            height: 190,
            child: PageView.builder(
              controller: _heroController,
              itemCount: _heroCards.length,
              onPageChanged: (i) => setState(() => _heroIndex = i),
              itemBuilder: (context, index) {
                final c = _heroCards[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          c.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: _border, child: const Icon(Icons.fastfood, color: Colors.white70)),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomLeft,
                              end: Alignment.topRight,
                              colors: [Colors.black.withOpacity(0.55), Colors.transparent],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          left: 14,
                          right: 14,
                          child: Text(
                            c.title,
                            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_heroCards.length, (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              height: 5, width: i == _heroIndex ? 16 : 5,
              decoration: BoxDecoration(color: i == _heroIndex ? _brandA : _border, borderRadius: BorderRadius.circular(9)),
            )),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          Container(
            height: 18, width: 6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: const LinearGradient(colors: [_brandA, _brandB]),
            ),
          ),
          const SizedBox(width: 10),
          Text(title, style: const TextStyle(color: _ink, fontSize: 18, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _categoriesRow() {
    final categories = const [
      _Cat(icon: Icons.wb_sunny_outlined, label: "Breakfast", color: _accent),
      _Cat(icon: Icons.wb_twilight_outlined, label: "Lunch", color: _good),
      _Cat(icon: Icons.nightlight_outlined, label: "Dinner", color: _brandA),
      _Cat(icon: Icons.ramen_dining_outlined, label: "Snacks", color: _brandB),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: categories.map((c) => Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _CategoryChip(icon: c.icon, label: c.label, color: c.color),
          )).toList(),
        ),
      ),
    );
  }

  Widget _recommendedRow(_RecommendedItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                item.imageUrl,
                width: 58,
                height: 58,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: _border, child: const Icon(Icons.restaurant, size: 20)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: const TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(item.price, style: const TextStyle(color: _accent, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
            FilledButton(
              onPressed: () => _addToCartAndOpen(item),
              style: FilledButton.styleFrom(backgroundColor: _accent, shape: const StadiumBorder()),
              child: const Text("Add"),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- HELPERS ----------------

class _CategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _CategoryChip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final bool selected;
  final IconData selectedIcon;
  final IconData unselectedIcon;
  final VoidCallback onTap;
  final int badgeCount;

  const _NavItem({
    required this.label,
    required this.selected,
    required this.selectedIcon,
    required this.unselectedIcon,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF4F46E5) : const Color(0xFF64748B);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(selected ? selectedIcon : unselectedIcon, color: color),
                if (badgeCount > 0)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      child: Text('$badgeCount', style: const TextStyle(color: Colors.white, fontSize: 10)),
                    ),
                  ),
              ],
            ),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}

class _ScanPlaceholder extends StatelessWidget {
  const _ScanPlaceholder();
  @override
  Widget build(BuildContext context) {
    return const Center(child: Text("QR Scanner Coming Soon", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))));
  }
}

// ---------------- MODELS ----------------

class _HeroCard {
  final String title;
  final String imageUrl;
  const _HeroCard({required this.title, required this.imageUrl});
}

class _RecommendedItem {
  final String title;
  final String price;
  final String imageUrl;
  const _RecommendedItem({required this.title, required this.price, required this.imageUrl});
}

class _Cat {
  final IconData icon;
  final String label;
  final Color color;
  const _Cat({required this.icon, required this.label, required this.color});
}