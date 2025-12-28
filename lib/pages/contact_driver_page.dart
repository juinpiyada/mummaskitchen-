import 'package:flutter/material.dart';

class ContactDriverPage extends StatefulWidget {
  final String driverName;
  final String driverPhone;
  final String driverPhotoUrl;
  final String restaurantName;
  final String deliveryEta;

  const ContactDriverPage({
    super.key,
    required this.driverName,
    required this.driverPhone,
    required this.driverPhotoUrl,
    required this.restaurantName,
    required this.deliveryEta,
  });

  @override
  State<ContactDriverPage> createState() => _ContactDriverPageState();
}

class _ContactDriverPageState extends State<ContactDriverPage> {
  // 🎨 Keep same theme
  static const Color _accent = Color(0xFFE07A1F);
  static const Color _accentDark = Color(0xFFCC6A18);
  static const Color _text = Color(0xFF1C1C1C);
  static const Color _muted = Color(0xFF6E6E6E);

  final TextEditingController _msg = TextEditingController();

  @override
  void dispose() {
    _msg.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final w = size.width;

    final horizontal = (w >= 480) ? 18.0 : 14.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _topBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 18),
                child: Column(
                  children: [
                    _driverHeaderCard(),
                    const SizedBox(height: 12),
                    _quickActions(),
                    const SizedBox(height: 12),
                    _messageBox(),
                    const SizedBox(height: 12),
                    _orderInfoCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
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
              "Contact Driver",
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
  // DRIVER HEADER CARD
  // =========================================================
  Widget _driverHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundImage: NetworkImage(widget.driverPhotoUrl),
            onBackgroundImageError: (_, __) {},
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.driverName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: _text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.driverPhone,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _muted,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: _accent.withOpacity(0.35)),
                      ),
                      child: Text(
                        "ETA: ${widget.deliveryEta}",
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: _text,
                        ),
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

  // =========================================================
  // QUICK ACTIONS
  // =========================================================
  Widget _quickActions() {
    return Row(
      children: [
        Expanded(
          child: _actionBtn(
            icon: Icons.call,
            label: "Call",
            onTap: () => _toast("Calling ${widget.driverName}..."),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionBtn(
            icon: Icons.chat_bubble,
            label: "Message",
            onTap: () => _toast("Opening messages..."),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionBtn(
            icon: Icons.whatshot, // WhatsApp-like feel (no extra package)
            label: "WhatsApp",
            onTap: () => _toast("Opening WhatsApp..."),
          ),
        ),
      ],
    );
  }

  Widget _actionBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 14,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: Colors.black.withOpacity(0.05)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: _accent),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: _text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // MESSAGE BOX (SEND QUICK NOTE)
  // =========================================================
  Widget _messageBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Send a quick note",
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: _text,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _msg,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: "Example: Please come near the main gate.",
              hintStyle: const TextStyle(color: _muted),
              filled: true,
              fillColor: Colors.grey.withOpacity(0.06),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.black.withOpacity(0.08)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.black.withOpacity(0.08)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _accent, width: 1.4),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: () {
                final t = _msg.text.trim();
                if (t.isEmpty) {
                  _toast("Type a message first.");
                  return;
                }
                _toast("Message sent to ${widget.driverName}");
                _msg.clear();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Send Message",
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // ORDER INFO CARD
  // =========================================================
  Widget _orderInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Order details",
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w900,
              color: _text,
            ),
          ),
          const SizedBox(height: 10),
          _infoRow("Restaurant", widget.restaurantName),
          const SizedBox(height: 8),
          _infoRow("Driver", widget.driverName),
          const SizedBox(height: 8),
          _infoRow("ETA", widget.deliveryEta),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _accent.withOpacity(0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _accent.withOpacity(0.25)),
            ),
            child: const Text(
              "Tip: Keep your phone reachable. Driver may call you at arrival.",
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: _text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String k, String v) {
    return Row(
      children: [
        SizedBox(
          width: 92,
          child: Text(
            k,
            style: const TextStyle(
              color: _muted,
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
            ),
          ),
        ),
        Expanded(
          child: Text(
            v,
            style: const TextStyle(
              color: _text,
              fontWeight: FontWeight.w900,
              fontSize: 12.8,
            ),
          ),
        ),
      ],
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }
}
