// ✅ File: lib/pages/app_orders_page.dart
import 'package:flutter/material.dart';

class AppOrdersPage extends StatefulWidget {
  const AppOrdersPage({super.key});

  @override
  State<AppOrdersPage> createState() => _AppOrdersPageState();
}

class _AppOrdersPageState extends State<AppOrdersPage> {
  // 0 = Active, 1 = Past
  int _tab = 0;

  // ---------------- BRAND: CAMPUS LIFE ----------------
  static const String _appName = "Campus Life";

  // ---------------- COLOURS (colourful + professional) ----------------
  static const Color _ink = Color(0xFF0F172A); // slate-900
  static const Color _muted = Color(0xFF64748B); // slate-500
  static const Color _border = Color(0xFFE7E5E4);
  static const Color _card = Colors.white;

  static const Color _brandA = Color(0xFF4F46E5); // indigo
  static const Color _brandB = Color(0xFF06B6D4); // cyan
  static const Color _accent = Color(0xFFF97316); // orange

  static const Color _bgTop = Color(0xFFF8FAFC);
  static const Color _bgBottom = Color(0xFFFFFBF0);

  final List<_OrderCardModel> _activeOrders = const [
    _OrderCardModel(
      orderId: "#12345",
      restaurant: "Spice Delight Kitchen",
      orderedOn: "15th May",
      imageUrl:
          "https://lh3.googleusercontent.com/aida-public/AB6AXuDVNLUw4odkY8FMT-bMqS306tC2W7ufZxxsQW_UrJNgQko0B0mbri2XBU0nEXzgVlRSJbaFDj38c_YUQ-4eEGVkJ6_F5PUdSvEDLLEHn_7r8i0xRetNj6bjlr_L8f7YkoilekKNKN57bz2iActEUQ9T_3yLkN8vQ15vyaPw9z7AIIyYFZ5gb7gr9BQjQE2Pe6SKwJHWmmfCifYaQmyNJyw2f2xuIx3z5hVC6msP1Una3ER3-hntFH4Xo8jpnbjFAtZaxGQiR0qoJuM",
    ),
    _OrderCardModel(
      orderId: "#67890",
      restaurant: "Tandoori Nights",
      orderedOn: "10th May",
      imageUrl:
          "https://lh3.googleusercontent.com/aida-public/AB6AXuBwIfSktxZomA4Hk3vxQ-_hOV8KpfuGSx4YXl7VqDmD86Y2XsHm46zV2Gv0G554-sqitVxsoVi-ve7P-xOkgWkd_eMRPeFff3d4k90TWJOG5IB6cnKd5-pLMYLjuqzRDbGa951gT96PabE8Ezs30I-4dEJISbrx7AaYxjJmhj10C6aMU_7eWuFsORO03YXlTTy6JO4vCRberpxGVZcfVqxy10mSm9YNahVGufCKpGJLmWcm2xAFW_W3-xHgCGcKj8TCWo6PGZYy5qg",
    ),
  ];

  final List<_OrderCardModel> _pastOrders = const [
    _OrderCardModel(
      orderId: "#11220",
      restaurant: "Cafe Aroma",
      orderedOn: "2nd May",
      imageUrl:
          "https://images.unsplash.com/photo-1551218808-94e220e084d2?auto=format&fit=crop&w=1200&q=60",
    ),
    _OrderCardModel(
      orderId: "#11205",
      restaurant: "Green Bowl Co.",
      orderedOn: "28th Apr",
      imageUrl:
          "https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=1200&q=60",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final list = _tab == 0 ? _activeOrders : _pastOrders;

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
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              // ✅ Colourful professional header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: _header(),
              ),

              // ✅ Active / Past toggle (colourful pill)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: _segmentedToggle(),
              ),

              // ✅ Orders list
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: Column(
                  children: [
                    for (final o in list) _orderTile(context, o),
                    if (list.isEmpty) _emptyState(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _brandA.withOpacity(0.16),
            _brandB.withOpacity(0.14),
            Colors.white.withOpacity(0.60),
          ],
        ),
        border: Border.all(color: _border.withOpacity(0.9), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          // left icon
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [_brandA, _brandB],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: _brandA.withOpacity(0.20),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.receipt_long, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),

          // title
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "My Orders",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  "Campus Life • Track & re-order fast",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _muted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          // right badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.75),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _border.withOpacity(0.9), width: 1),
            ),
            child: Text(
              _appName,
              style: const TextStyle(
                color: _ink,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmentedToggle() {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.85),
            Colors.white.withOpacity(0.70),
          ],
        ),
        border: Border.all(color: _border.withOpacity(0.9), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _segButton(
              label: "Active",
              selected: _tab == 0,
              onTap: () => setState(() => _tab = 0),
            ),
          ),
          Expanded(
            child: _segButton(
              label: "Past",
              selected: _tab == 1,
              onTap: () => setState(() => _tab = 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: selected
              ? const LinearGradient(
                  colors: [_brandA, _brandB],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: selected ? null : Colors.transparent,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: _brandA.withOpacity(0.22),
                    blurRadius: 14,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: selected ? Colors.white : _muted,
            fontSize: 13,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }

  Widget _orderTile(BuildContext context, _OrderCardModel o) {
    final screenW = MediaQuery.sizeOf(context).width;

    // ✅ Responsive image width like HTML right side block
    final double imgW = (screenW * 0.30).clamp(110.0, 150.0);
    final double imgH = imgW * 9 / 16; // keep 16:9

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _border.withOpacity(0.9), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Left info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _brandB.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: _brandB.withOpacity(0.22)),
                        ),
                        child: Text(
                          "Order ${o.orderId}",
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _accent.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: _accent.withOpacity(0.22)),
                        ),
                        child: Text(
                          "Ordered: ${o.orderedOn}",
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Text(
                    o.restaurant,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 6),

                  const Text(
                    "Campus delivery / pickup available",
                    style: TextStyle(
                      color: _muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      SizedBox(
                        height: 34,
                        child: FilledButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.my_location, size: 16),
                          label: const Text(
                            "Track",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.2,
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: _accent,
                            foregroundColor: Colors.white,
                            elevation: 1,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: const StadiumBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 34,
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.refresh, size: 16),
                          label: const Text(
                            "Re-order",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.2,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _ink,
                            side: BorderSide(color: _border.withOpacity(0.9), width: 1),
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            backgroundColor: Colors.white.withOpacity(0.70),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 14),

            // ✅ Right image (rounded, aspect video) + colourful frame
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [_brandA, _brandB],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: imgW,
                  height: imgH,
                  child: Image.network(
                    o.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: _border),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border.withOpacity(0.9), width: 1),
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [_brandA.withOpacity(0.18), _brandB.withOpacity(0.16)],
              ),
            ),
            child: const Icon(Icons.inbox_outlined, color: _muted),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "No orders here yet.\nPlace your first campus order!",
              style: TextStyle(
                color: _ink,
                fontSize: 14,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCardModel {
  final String orderId;
  final String restaurant;
  final String orderedOn;
  final String imageUrl;

  const _OrderCardModel({
    required this.orderId,
    required this.restaurant,
    required this.orderedOn,
    required this.imageUrl,
  });
}
