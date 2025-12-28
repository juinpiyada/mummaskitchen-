// ✅ File: lib/pages/payment_success_page.dart
import 'dart:math';
import 'package:flutter/material.dart';

// ✅ ADD THIS IMPORT
import 'track_order_page.dart';

class PaymentSuccessPage extends StatefulWidget {
  const PaymentSuccessPage({super.key});

  @override
  State<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage>
    with TickerProviderStateMixin {
  // ✅ Theme colors (same as your app)
  static const Color _primaryText = Color(0xFF181310);
  static const Color _softBg = Color(0xFFF5F1F0);
  static const Color _softBorder = Color(0xFFF5F1F0);
  static const Color _accent = Color(0xFFE65100);

  late final AnimationController _checkCtrl;
  late final AnimationController _pulseCtrl;

  late final Animation<double> _checkAnim;
  late final Animation<double> _popAnim;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    _checkCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);

    _checkAnim = CurvedAnimation(
      parent: _checkCtrl,
      curve: Curves.easeOutCubic,
    );

    _popAnim = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _checkCtrl, curve: Curves.elasticOut),
    );

    _pulseAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _checkCtrl.forward();
  }

  @override
  void dispose() {
    _checkCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = size.width;

    // ✅ Mobile responsive paddings + hero height
    final horizontal = (w >= 480) ? 24.0 : 16.0;
    final heroH = (w >= 480) ? 260.0 : 220.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ✅ Top header (UNCHANGED)
            Padding(
              padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 8),
              child: Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.pop(context),
                    child: const SizedBox(
                      height: 44,
                      width: 44,
                      child: Center(
                        child: Icon(Icons.arrow_back, color: _primaryText),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        "Mumma's Kitchen",
                        style: TextStyle(
                          color: _primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
            ),

            // ✅ Scrollable content (mobile friendly)
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  children: [
                    // ✅ Animated Success Hero
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: SizedBox(
                        height: heroH,
                        width: double.infinity,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_checkCtrl, _pulseCtrl]),
                          builder: (_, __) {
                            return Transform.scale(
                              scale: _popAnim.value,
                              child: _SuccessHero(
                                pulse: _pulseAnim.value,
                                checkProgress: _checkAnim.value,
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ✅ Title
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: const Text(
                        "Payment Successful!",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _primaryText,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.6,
                          height: 1.15,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // ✅ Subtitle
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: const Text(
                        "Mumma has started preparing your meal.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: _primaryText,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // ✅ Order card (UNCHANGED)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: horizontal),
                      child: const _OrderCard(
                        time: "12:30 PM",
                        orderId: "#ORD-12345",
                        amount: "₹450.00",
                      ),
                    ),

                    const SizedBox(height: 14),
                  ],
                ),
              ),
            ),

            // ✅ Bottom action buttons (Track Order updated)
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: _softBorder, width: 1)),
              ),
              padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 14),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    SizedBox(
                      height: 48,
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          // ✅ OPEN TrackOrderPage
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TrackOrderPage(),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Track Order",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 48,
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          Navigator.popUntil(context, (route) => route.isFirst);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _softBg,
                          foregroundColor: _primaryText,
                          shape: const StadiumBorder(),
                          elevation: 0,
                        ),
                        child: const Text(
                          "Back to Home",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// ✅ Animated success hero (no network image)
// =====================================================
class _SuccessHero extends StatelessWidget {
  final double pulse; // 0..1
  final double checkProgress; // 0..1

  const _SuccessHero({
    required this.pulse,
    required this.checkProgress,
  });

  @override
  Widget build(BuildContext context) {
    final glow = 0.10 + (0.18 * pulse);
    final ring = 0.18 + (0.22 * pulse);

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF0E1D19),
              const Color(0xFF0B1412).withOpacity(0.96),
              const Color(0xFF0E1D19),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _GlowPainter(pulse: pulse),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _ParticlesPainter(pulse: pulse),
              ),
            ),

            Center(
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [
                      Color(0xFFB9FFD2),
                      Color(0xFF62F3A2),
                      Color(0xFF18C37A),
                    ],
                    radius: 0.95,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF18C37A).withOpacity(glow),
                      blurRadius: 40,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Center(
                      child: Container(
                        width: 150 + (18 * pulse),
                        height: 150 + (18 * pulse),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withOpacity(ring),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: CustomPaint(
                        size: const Size(90, 90),
                        painter: _CheckPainter(progress: checkProgress),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: 110,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.35),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double progress; // 0..1
  _CheckPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0B1412)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final p1 = Offset(size.width * 0.18, size.height * 0.52);
    final p2 = Offset(size.width * 0.42, size.height * 0.72);
    final p3 = Offset(size.width * 0.82, size.height * 0.30);

    final t1 = (progress / 0.45).clamp(0.0, 1.0);
    final t2 = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);

    final s1 = Offset.lerp(p1, p2, t1)!;
    canvas.drawLine(p1, s1, paint);

    if (progress > 0.45) {
      final s2 = Offset.lerp(p2, p3, t2)!;
      canvas.drawLine(p2, s2, paint);
    }

    final white = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawLine(p1, Offset.lerp(p1, p2, t1)!, white);
    if (progress > 0.45) {
      canvas.drawLine(p2, Offset.lerp(p2, p3, t2)!, white);
    }
  }

  @override
  bool shouldRepaint(covariant _CheckPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _GlowPainter extends CustomPainter {
  final double pulse;
  _GlowPainter({required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.55, size.height * 0.40);
    final radius = (min(size.width, size.height) * 0.75) + (24 * pulse);

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF62F3A2).withOpacity(0.22 + (0.10 * pulse)),
          const Color(0xFF18C37A).withOpacity(0.10 + (0.06 * pulse)),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _GlowPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}

class _ParticlesPainter extends CustomPainter {
  final double pulse;
  _ParticlesPainter({required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(12);
    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 28; i++) {
      final x = rnd.nextDouble() * size.width;
      final baseY = rnd.nextDouble() * size.height;
      final drift = sin((pulse * 2 * pi) + (i * 0.35)) * 10;
      final y = (baseY - (pulse * 18) + drift).clamp(0.0, size.height);

      final r = 1.2 + rnd.nextDouble() * 2.6;
      final a = 0.10 + rnd.nextDouble() * 0.22;

      dotPaint.color = (rnd.nextBool()
              ? const Color(0xFFB9FFD2)
              : const Color(0xFF62F3A2))
          .withOpacity(a);

      canvas.drawCircle(Offset(x, y), r, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlesPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}

// =====================================================
// ✅ Order Card (UNCHANGED)
// =====================================================
class _OrderCard extends StatelessWidget {
  final String time;
  final String orderId;
  final String amount;

  const _OrderCard({
    required this.time,
    required this.orderId,
    required this.amount,
  });

  static const Color _softBg = Color(0xFFF5F1F0);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        children: [
          SizedBox(
            height: 190,
            width: double.infinity,
            child: Image.network(
              "https://lh3.googleusercontent.com/aida-public/AB6AXuDxvj-xs2DkKXS7Gc8G9i4SHVZBb2aHmW24xbjtrvW2UkahGZoAuXmP9Vk30JVyLsckgg8PvWM_2b17BjE8rndQGowDXvrl9Vu17RvzQm8MVSiy2BybfIyiUmWWfTxbpkHGgmF1O-t7vWMDoQlf5njCuT-jXPiFU9KElF6dStoqUrcj1Mhjg0uztHJ3nZdIRUSrSrDNvFX8RUC1DSuEreDn37sbw9DXpv4DRky9dXBrPfMOVwkF5Jl2_hncz97sUblHAklyLrlA7es",
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: _softBg),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.45),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.75],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Order ID: $orderId",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Amount Paid: $amount",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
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
