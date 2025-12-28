import 'package:flutter/material.dart';
import 'contact_driver_page.dart';

class TrackOrderPage extends StatefulWidget {
  const TrackOrderPage({super.key});

  @override
  State<TrackOrderPage> createState() => _TrackOrderPageState();
}

class _TrackOrderPageState extends State<TrackOrderPage> {
  // 🎨 Colors (same feel as screenshot)
  static const Color _accent = Color(0xFFE07A1F); // orange
  static const Color _accentDark = Color(0xFFCC6A18);
  static const Color _text = Color(0xFF1C1C1C);
  static const Color _muted = Color(0xFF6E6E6E);

  // ✅ Demo data (can be dynamic later)
  final String _restaurantName = "The Pasta Place";
  final String _restaurantEta = "15-20 min";
  final String _deliveryEta = "10-15 min";

  final String _driverName = "Marco Rossi";
  final String _driverSub = "On his way with your order.";
  final String _driverPhone = "+91 90000 00000";
  final String _driverPhoto =
      "https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=200&q=60";

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ---------------- MAP (background) ----------------
          Positioned.fill(
            child: Stack(
              children: [
                Image.network(
                  "https://images.unsplash.com/photo-1524661135-423995f22d0b?auto=format&fit=crop&w=1200&q=60",
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Container(color: Colors.grey.shade200),
                ),
                Container(color: Colors.white.withOpacity(0.10)),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _RoutePainter(accent: _accent),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ✅ FIX: give SafeArea/Column full constraints so it won't overflow
          Positioned.fill(
            child: SafeArea(
              child: Column(
                children: [
                  _topBar(context),

                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: (w >= 480) ? 18 : 14,
                    ),
                    child: _restaurantCard(),
                  ),

                  const SizedBox(height: 8),

                  Expanded(
                    child: Stack(
                      children: [
                        Positioned(
                          left: (w >= 480) ? 24 : 16,
                          top: 40,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Estimated Delivery:",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: _text,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _deliveryEta,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: _text,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Bottom status + driver area
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              (w >= 480) ? 18 : 14,
                              0,
                              (w >= 480) ? 18 : 14,
                              10,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _statusStepper(),
                                const SizedBox(height: 12),
                                _driverCard(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // TOP BAR
  // =========================================================
  Widget _topBar(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_accent, _accentDark],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const Expanded(
            child: Text(
              "Track Order",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  // =========================================================
  // RESTAURANT CARD
  // =========================================================
  Widget _restaurantCard() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              "https://images.unsplash.com/photo-1523986371872-9d3ba2e2f5f0?auto=format&fit=crop&w=400&q=60",
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 60,
                height: 60,
                color: Colors.grey.shade200,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _restaurantName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: _text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _restaurantEta,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _text,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  "Tracking your driver...",
                  style: TextStyle(
                    fontSize: 12.5,
                    color: _muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // STATUS STEPPER
  // =========================================================
  Widget _statusStepper() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.96),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 16,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          _stepDot(active: true, icon: Icons.radio_button_checked),
          const SizedBox(width: 10),
          const Text(
            "Order Placed",
            style: TextStyle(fontWeight: FontWeight.w800, color: _text),
          ),
          const SizedBox(width: 16),
          Expanded(child: Container(height: 2, color: _accent.withOpacity(0.35))),
          const SizedBox(width: 16),
          _stepDot(active: true, icon: Icons.check_circle),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              "Driver is Coming",
              style: TextStyle(fontWeight: FontWeight.w800, color: _text),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.chevron_right, color: _muted),
        ],
      ),
    );
  }

  Widget _stepDot({required bool active, required IconData icon}) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: active ? _accent.withOpacity(0.14) : Colors.grey.withOpacity(0.12),
        shape: BoxShape.circle,
        border: Border.all(
          color: active ? _accent : Colors.grey.withOpacity(0.5),
          width: 2,
        ),
      ),
      child: Icon(icon, size: 18, color: active ? _accent : Colors.grey),
    );
  }

  // =========================================================
  // DRIVER CARD
  // =========================================================
  Widget _driverCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.98),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundImage: NetworkImage(_driverPhoto),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Driver: $_driverName",
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: _text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _driverSub,
                      style: const TextStyle(fontSize: 12.5, color: _muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              // ✅ CONNECTED TO NEW PAGE
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ContactDriverPage(
                      driverName: _driverName,
                      driverPhone: _driverPhone,
                      driverPhotoUrl: _driverPhoto,
                      restaurantName: _restaurantName,
                      deliveryEta: _deliveryEta,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                "Contact Driver",
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================
// Simple route painter overlay (fake path + markers)
// ===========================================================
class _RoutePainter extends CustomPainter {
  final Color accent;
  _RoutePainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = accent
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final a = Offset(size.width * 0.22, size.height * 0.55);
    final b = Offset(size.width * 0.62, size.height * 0.62);
    final c = Offset(size.width * 0.78, size.height * 0.40);

    final path = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy);

    canvas.drawPath(path, p);

    _marker(canvas, a, accent);
    _marker(canvas, b, accent);
    _marker(canvas, c, accent);

    final car = Paint()..color = Colors.white;
    final carBorder = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final carPos = Offset(size.width * 0.55, size.height * 0.61);
    canvas.drawCircle(carPos, 10, car);
    canvas.drawCircle(carPos, 10, carBorder);

    final cap = Paint()..color = accent;
    canvas.drawRect(
      Rect.fromCenter(center: carPos.translate(0, -2), width: 10, height: 6),
      cap,
    );
  }

  void _marker(Canvas canvas, Offset c, Color color) {
    final fill = Paint()..color = Colors.white;
    final ring = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(c, 12, fill);
    canvas.drawCircle(c, 12, ring);

    final dot = Paint()..color = color;
    canvas.drawCircle(c, 4, dot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
