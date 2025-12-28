// ✅ File: lib/pages/cart_page.dart
import 'package:flutter/material.dart';
import 'cart_store.dart';

// ✅ Add these pages (you already have them)
import 'select_payment_page.dart';
import 'payment_success_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  // ✅ Campus Life theme (colorful + professional)
  static const Color _text = Color(0xFF0F172A); // slate-900
  static const Color _muted = Color(0xFF64748B); // slate-500

  static const Color _primary = Color(0xFF2563EB); // blue-600
  static const Color _secondary = Color(0xFF7C3AED); // violet-600
  static const Color _accent = Color(0xFF06B6D4); // cyan-500
  static const Color _success = Color(0xFF22C55E); // green-500
  static const Color _danger = Color(0xFFEF4444); // red-500

  static const Color _surface = Colors.white;
  static const Color _stroke = Color(0xFFE2E8F0); // slate-200

  static const Color _bgTop = Color(0xFFF6F8FF);
  static const Color _bgBottom = Color(0xFFF3FAFF);

  final CartStore _cart = CartStore.instance;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _cart,
      builder: (context, _) {
        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_bgTop, _bgBottom],
            ),
          ),
          child: Column(
            children: [
              _topBar(),
              Expanded(
                child: _cart.items.isEmpty ? _emptyState() : _cartList(),
              ),
              _bottomBar(),
            ],
          ),
        );
      },
    );
  }

  Widget _topBar() {
    final enabled = _cart.items.isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_primary, _secondary],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.18), width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // left placeholder (kept to preserve layout symmetry)
            const SizedBox(width: 48),

            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.school_rounded, color: Colors.white, size: 18),
                  SizedBox(width: 8),
                  Text(
                    "Campus Life Cart",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(
              width: 48,
              child: Align(
                alignment: Alignment.centerRight,
                child: IgnorePointer(
                  ignoring: !enabled,
                  child: Opacity(
                    opacity: enabled ? 1 : 0.45,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: enabled ? _cart.clear : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.22),
                          ),
                        ),
                        child: const Text(
                          "Clear",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartList() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 14),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Row(
            children: const [
              Icon(Icons.shopping_cart_checkout_rounded, size: 18, color: _text),
              SizedBox(width: 8),
              Text(
                "Items",
                style: TextStyle(
                  color: _text,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
        ),
        ..._cart.items.map(_cartRow),
        const SizedBox(height: 10),
        _sectionTitle("Bill Summary"),
        _billCard(),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Row(
        children: [
          Container(
            height: 10,
            width: 10,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [_accent, _secondary]),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              color: _text,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartRow(CartItemModel item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _stroke, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          // left color strip
          Container(
            width: 6,
            height: 84,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                bottomLeft: Radius.circular(18),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_primary, _accent],
              ),
            ),
          ),
          const SizedBox(width: 10),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 58,
                height: 58,
                child: Image.network(
                  item.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFF1F5F9),
                    child: const Icon(Icons.fastfood_rounded, color: _muted),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _text,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.1,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: _stroke),
                        ),
                        child: Text(
                          "₹ ${item.price.toStringAsFixed(0)}",
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.verified_rounded, size: 16, color: _success),
                      const SizedBox(width: 4),
                      const Text(
                        "Campus Fresh",
                        style: TextStyle(
                          color: _muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 10),

          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _qtyControl(
              qty: item.qty,
              onMinus: () => _cart.dec(item.id),
              onPlus: () => _cart.inc(item.id),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyControl({
    required int qty,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration: BoxDecoration(
        color: _surface,
        border: Border.all(color: _stroke, width: 1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _miniBtn("-", onMinus, tint: _primary),
          SizedBox(
            width: 28,
            child: Center(
              child: Text(
                "$qty",
                style: const TextStyle(
                  color: _text,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          _miniBtn("+", onPlus, tint: _secondary),
        ],
      ),
    );
  }

  Widget _miniBtn(String label, VoidCallback onTap, {required Color tint}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 30,
        width: 30,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tint.withOpacity(0.18), tint.withOpacity(0.08)],
          ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: tint.withOpacity(0.25)),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: tint,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }

  Widget _billCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF8FAFF)],
        ),
        border: Border.all(color: _stroke, width: 1),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 14,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _billRow("Item Total", "₹ ${_cart.subtotal.toStringAsFixed(0)}"),
          const SizedBox(height: 8),
          _billRow("Taxes & Charges", "₹ ${_cart.taxesAndCharges.toStringAsFixed(0)}"),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, thickness: 1, color: _stroke),
          ),
          _billRow(
            "Grand Total",
            "₹ ${_cart.grandTotal.toStringAsFixed(0)}",
            strong: true,
          ),
        ],
      ),
    );
  }

  Widget _billRow(String left, String right, {bool strong = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            left,
            style: TextStyle(
              color: strong ? _text : _muted,
              fontSize: 14,
              fontWeight: strong ? FontWeight.w900 : FontWeight.w600,
            ),
          ),
        ),
        Container(
          padding: strong
              ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
              : EdgeInsets.zero,
          decoration: strong
              ? BoxDecoration(
                  gradient: const LinearGradient(colors: [_primary, _secondary]),
                  borderRadius: BorderRadius.circular(999),
                )
              : null,
          child: Text(
            right,
            style: TextStyle(
              color: strong ? Colors.white : _text,
              fontSize: 14,
              fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  // ✅ UPDATED: Checkout -> Payment options -> SelectPaymentPage / PaymentSuccessPage
  Widget _bottomBar() {
    final enabled = _cart.items.isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: _stroke, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Color(0x11000000),
            blurRadius: 16,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 52,
          width: double.infinity,
          child: IgnorePointer(
            ignoring: !enabled,
            child: Opacity(
              opacity: enabled ? 1 : 0.55,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: enabled ? _openPaymentSheet : null,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: enabled
                        ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [_primary, _secondary],
                          )
                        : const LinearGradient(
                            colors: [Color(0xFFE2E8F0), Color(0xFFE2E8F0)],
                          ),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: enabled
                        ? const [
                            BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 14,
                              offset: Offset(0, 8),
                            ),
                          ]
                        : const [],
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    enabled
                        ? "Checkout • ₹ ${_cart.grandTotal.toStringAsFixed(0)}"
                        : "Cart is empty",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.2,
                      color: enabled ? Colors.white : _muted,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ✅ Payment options (modal bottom sheet)
  void _openPaymentSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return _PaymentBottomSheet(
          amount: _cart.grandTotal,
          onPayNow: () async {
            Navigator.pop(context); // close sheet
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SelectPaymentPage(amount: _cart.grandTotal),
              ),
            );
          },
          onCOD: () async {
            Navigator.pop(context);
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PaymentSuccessPage()),
            );
            _cart.clear();
          },
        );
      },
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 86,
              width: 86,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [_primary, _secondary]),
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 16,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: const Icon(Icons.shopping_bag_rounded, size: 40, color: Colors.white),
            ),
            const SizedBox(height: 14),
            const Text(
              "Your Campus Cart is empty",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _text,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "Add meals or essentials to continue checkout.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ✅ Bottom sheet widget (Campus Life: colorful + premium)
class _PaymentBottomSheet extends StatelessWidget {
  final double amount;
  final VoidCallback onPayNow;
  final VoidCallback onCOD;

  const _PaymentBottomSheet({
    required this.amount,
    required this.onPayNow,
    required this.onCOD,
  });

  static const Color _text = Color(0xFF0F172A);
  static const Color _muted = Color(0xFF64748B);
  static const Color _primary = Color(0xFF2563EB);
  static const Color _secondary = Color(0xFF7C3AED);
  static const Color _accent = Color(0xFF06B6D4);
  static const Color _stroke = Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final pad = (w >= 480) ? 20.0 : 16.0;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        padding: EdgeInsets.fromLTRB(pad, 12, pad, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(color: _stroke),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 18,
              offset: Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // handle
            Container(
              height: 4,
              width: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Container(
                  height: 36,
                  width: 36,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [_primary, _secondary]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.lock_rounded, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    "Choose Payment",
                    style: TextStyle(
                      color: _text,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [_accent, _secondary]),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    "₹ ${amount.toStringAsFixed(0)}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            _optTile(
              icon: Icons.qr_code_2_rounded,
              title: "UPI / Cards / Net Banking",
              subtitle: "Pay securely online",
              tintA: _primary,
              tintB: _accent,
              onTap: onPayNow,
            ),
            const SizedBox(height: 10),
            _optTile(
              icon: Icons.payments_rounded,
              title: "Cash on Delivery (COD)",
              subtitle: "Pay when delivered",
              tintA: _secondary,
              tintB: _primary,
              onTap: onCOD,
            ),

            const SizedBox(height: 14),

            SizedBox(
              height: 52,
              width: double.infinity,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onPayNow,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_primary, _secondary],
                    ),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 14,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    "Continue to Pay",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.2,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),
            const Text(
              "Safe • Secure • Campus Verified",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _optTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color tintA,
    required Color tintB,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _stroke, width: 1),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0E000000),
              blurRadius: 12,
              offset: Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [tintA.withOpacity(0.18), tintB.withOpacity(0.10)]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: tintA.withOpacity(0.22)),
              ),
              child: Icon(icon, color: _text, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _text,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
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
            const SizedBox(width: 10),
            const Icon(Icons.chevron_right_rounded, color: _muted),
          ],
        ),
      ),
    );
  }
}
