// ✅ File: lib/pages/select_payment_page.dart
import 'package:flutter/material.dart';
import 'payment_success_page.dart';

class SelectPaymentPage extends StatefulWidget {
  final double amount;
  const SelectPaymentPage({super.key, this.amount = 450.00});

  @override
  State<SelectPaymentPage> createState() => _SelectPaymentPageState();
}

class _SelectPaymentPageState extends State<SelectPaymentPage> {
  // ---------------- BRAND: CAMPUS LIFE ----------------
  static const String _appName = "Campus Life";

  // ---------------- COLOURS (colourful + professional) ----------------
  static const Color _ink = Color(0xFF0F172A); // slate-900
  static const Color _muted = Color(0xFF64748B); // slate-500
  static const Color _border = Color(0xFFE7E5E4);

  static const Color _brandA = Color(0xFF4F46E5); // indigo
  static const Color _brandB = Color(0xFF06B6D4); // cyan
  static const Color _accent = Color(0xFFF97316); // orange

  static const Color _bgTop = Color(0xFFF8FAFC);
  static const Color _bgBottom = Color(0xFFFFFBF0);

  // ✅ Payment selection
  int _selected = 0; // 0=UPI,1=Card,2=NetBanking
  bool _payOnDelivery = false;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = size.width;

    final horizontal = (w >= 480) ? 24.0 : 16.0;
    final cardH = (w >= 480) ? 220.0 : 195.0;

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
          child: Column(
            children: [
              // ✅ Colourful header
              Padding(
                padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 8),
                child: _header(context),
              ),

              // ✅ Content scroll
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      // ✅ Amount banner card
                      Padding(
                        padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 10),
                        child: _AmountBanner(
                          height: cardH,
                          amountText: "₹${widget.amount.toStringAsFixed(2)}",
                        ),
                      ),

                      // ✅ Payment options (colourful tiles)
                      _PaymentTile(
                        horizontal: horizontal,
                        title: "Pay via UPI",
                        subtitle: "Google Pay • PhonePe • Paytm",
                        icon: Icons.currency_rupee,
                        tintA: _brandA,
                        tintB: _brandB,
                        selected: _selected == 0,
                        onTap: () => setState(() => _selected = 0),
                      ),
                      _DividerLine(horizontal: horizontal),

                      _PaymentTile(
                        horizontal: horizontal,
                        title: "Add New Card",
                        subtitle: "Visa • MasterCard • Rupay",
                        icon: Icons.credit_card,
                        tintA: _accent,
                        tintB: _brandA,
                        selected: _selected == 1,
                        onTap: () => setState(() => _selected = 1),
                      ),
                      _DividerLine(horizontal: horizontal),

                      _PaymentTile(
                        horizontal: horizontal,
                        title: "Net Banking",
                        subtitle: "All major banks supported",
                        icon: Icons.account_balance,
                        tintA: _brandB,
                        tintB: _accent,
                        selected: _selected == 2,
                        onTap: () => setState(() => _selected = 2),
                      ),

                      const SizedBox(height: 6),

                      // ✅ Pay on delivery toggle card
                      Padding(
                        padding: EdgeInsets.fromLTRB(horizontal, 6, horizontal, 6),
                        child: _ToggleTile(
                          title: "Pay on Delivery",
                          subtitle: "Pay at pickup / delivery",
                          icon: Icons.payments_outlined,
                          value: _payOnDelivery,
                          onChanged: (v) => setState(() => _payOnDelivery = v),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: horizontal),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.78),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: _border.withOpacity(0.9), width: 1),
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.verified_user, color: _muted, size: 18),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "100% Safe & Secure Payments • Campus Life",
                                  style: TextStyle(
                                    color: _muted,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // ✅ Bottom Pay Now button (fixed)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.92),
                  border: Border(top: BorderSide(color: _border.withOpacity(0.9), width: 1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 18,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 14),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    height: 50,
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _handlePayNow,
                      style: FilledButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                        elevation: 1,
                      ),
                      child: const Text(
                        "Pay Now",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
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
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.pop(context),
            child: Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.75),
                border: Border.all(color: _border.withOpacity(0.9), width: 1),
              ),
              child: const Center(
                child: Icon(Icons.arrow_back, color: _ink),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Select Payment",
                  style: TextStyle(
                    color: _ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  "Campus Life • Fast checkout",
                  style: TextStyle(
                    color: _muted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.75),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _border.withOpacity(0.9), width: 1),
            ),
            child: const Text(
              _appName,
              style: TextStyle(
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

  void _handlePayNow() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PaymentSuccessPage()),
    );
  }
}

class _AmountBanner extends StatelessWidget {
  final double height;
  final String amountText;
  const _AmountBanner({required this.height, required this.amountText});

  static const Color _brandA = Color(0xFF4F46E5);
  static const Color _brandB = Color(0xFF06B6D4);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              "https://lh3.googleusercontent.com/aida-public/AB6AXuDhiPu-7luC-2wTkJGb2rG_Kn_cOAIfE36rr2SiNto6jfTUu2gd9pq9vWA7kijCY1thlRxgL_2nYxb7C8xfCARaCRmI-bgUvAIFdshOAWLFwfV6H54oARalUgyLEhxOXTftnJEBFb3RMOzf70AG_i_xiJGMtI0xQ0z0VNpZYOQA77K5TNPvvmP0x8xxIenk8tobhjZ3zGCS9c_K4SWfvH2iz-1LsBwPZzavJaVwynlfjDXmqr3py9J70gwItoZQGHhvNurnIUYZD50",
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(color: const Color(0xFFE7E5E4)),
            ),

            // ✅ Colourful overlay
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                    colors: [
                      Colors.black.withOpacity(0.55),
                      _brandA.withOpacity(0.20),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.55, 1.0],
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
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white.withOpacity(0.20)),
                    ),
                    child: const Text(
                      "Campus Checkout",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    amountText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "Total Amount to Pay",
                    style: TextStyle(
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
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  final double horizontal;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  // colourful tint per tile
  final Color tintA;
  final Color tintB;

  const _PaymentTile({
    required this.horizontal,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.tintA,
    required this.tintB,
  });

  static const Color _ink = Color(0xFF0F172A);
  static const Color _muted = Color(0xFF64748B);
  static const Color _border = Color(0xFFE7E5E4);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.fromLTRB(horizontal, 10, horizontal, 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.92),
            borderRadius: BorderRadius.circular(18),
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
              // icon block
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: [tintA.withOpacity(0.22), tintB.withOpacity(0.18)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(color: tintA.withOpacity(0.18)),
                ),
                child: Icon(icon, color: _ink, size: 24),
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // radio selection
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 26,
                width: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? tintA : _border,
                    width: 2,
                  ),
                  color: selected ? tintA.withOpacity(0.10) : Colors.transparent,
                ),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: selected ? 12 : 0,
                    width: selected ? 12 : 0,
                    decoration: BoxDecoration(
                      color: tintA,
                      shape: BoxShape.circle,
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: tintA.withOpacity(0.35),
                                blurRadius: 10,
                                offset: const Offset(0, 6),
                              ),
                            ]
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  static const Color _ink = Color(0xFF0F172A);
  static const Color _muted = Color(0xFF64748B);
  static const Color _border = Color(0xFFE7E5E4);
  static const Color _accent = Color(0xFFF97316);
  static const Color _brandA = Color(0xFF4F46E5);
  static const Color _brandB = Color(0xFF06B6D4);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(18),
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
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                colors: [_brandA.withOpacity(0.18), _brandB.withOpacity(0.16)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(icon, color: _ink, size: 22),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  title,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),

          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: _accent,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFE7E5E4),
          ),
        ],
      ),
    );
  }
}

class _DividerLine extends StatelessWidget {
  final double horizontal;
  const _DividerLine({required this.horizontal});

  static const Color _border = Color(0xFFE7E5E4);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontal),
      child: Divider(height: 12, thickness: 1, color: _border.withOpacity(0.75)),
    );
  }
}
