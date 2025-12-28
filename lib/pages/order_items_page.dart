// ✅ File: lib/pages/order_items/order_items_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AppOrderItemsPage extends StatefulWidget {
  final int orderId;

  /// Example:
  /// If mounted like: app.use("/api/app-order-items", router)
  /// then baseUrl = "http://localhost:9090/api/app-order-items"
  final String baseUrl;

  const AppOrderItemsPage({
    super.key,
    required this.orderId,
    required this.baseUrl,
  });

  @override
  State<AppOrderItemsPage> createState() => _AppOrderItemsPageState();
}

class _AppOrderItemsPageState extends State<AppOrderItemsPage> {
  bool _loading = true;
  String? _error;
  List<OrderItem> _items = [];

  // ---------------- THEME (Premium + colorful but professional) ----------------
  static const Color _bg = Color(0xFFFFFBF0); // premium light
  static const Color _text = Color(0xFF181310);
  static const Color _muted = Color(0xFF8D6E5E);

  static const Color _card = Colors.white;
  static const Color _border = Color(0xFFEFE7E3);

  static const Color _accentAmber = Color(0xFFD97706);
  static const Color _accentBlue = Color(0xFF2563EB);
  static const Color _accentPink = Color(0xFFDB2777);
  static const Color _accentGreen = Color(0xFF16A34A);

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  // ---------------- API ----------------

  Uri _urlGetByOrder(int orderId) => Uri.parse("${widget.baseUrl}/$orderId");
  Uri _urlCreate() => Uri.parse(widget.baseUrl);
  Uri _urlUpdate(int id) => Uri.parse("${widget.baseUrl}/$id");
  Uri _urlDelete(int id) => Uri.parse("${widget.baseUrl}/$id");

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await http.get(_urlGetByOrder(widget.orderId));

      // Your API returns 404 when no items -> treat as empty list
      if (res.statusCode == 404) {
        setState(() {
          _items = [];
          _loading = false;
        });
        return;
      }

      if (res.statusCode != 200) {
        throw Exception("GET failed: ${res.statusCode} ${res.body}");
      }

      final data = jsonDecode(res.body) as List;
      setState(() {
        _items = data.map((e) => OrderItem.fromJson(e)).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _createItem({
    required String name,
    required int qty,
    required double price,
  }) async {
    final payload = {
      "order_id": widget.orderId,
      "item_name": name,
      "qty": qty,
      "unit_price": price,
    };

    final res = await http.post(
      _urlCreate(),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(payload),
    );

    if (res.statusCode != 201) {
      throw Exception("POST failed: ${res.statusCode} ${res.body}");
    }
  }

  Future<void> _updateItem(
    OrderItem item, {
    required String name,
    required int qty,
    required double price,
  }) async {
    final payload = {
      "item_name": name,
      "qty": qty,
      "unit_price": price,
    };

    final res = await http.put(
      _urlUpdate(item.id),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(payload),
    );

    if (res.statusCode != 200) {
      throw Exception("PUT failed: ${res.statusCode} ${res.body}");
    }
  }

  Future<void> _deleteItem(OrderItem item) async {
    final res = await http.delete(_urlDelete(item.id));
    if (res.statusCode != 200) {
      throw Exception("DELETE failed: ${res.statusCode} ${res.body}");
    }
  }

  // ---------------- UI helpers ----------------

  String _prettyTime(DateTime? dt) {
    if (dt == null) return "—";
    final d = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, "0");
    return "${two(d.day)}-${two(d.month)}-${d.year}  ${two(d.hour)}:${two(d.minute)}";
  }

  double _orderTotal() {
    double total = 0;
    for (final it in _items) {
      total += (it.qty * it.unitPrice);
    }
    return total;
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Color _stripeColorByIndex(int i) {
    final colors = [_accentAmber, _accentBlue, _accentPink, _accentGreen];
    return colors[i % colors.length];
  }

  Future<void> _openCreateSheet() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ItemEditorSheet(
        title: "Add Order Item",
        accent: _accentAmber,
        initialName: "",
        initialQty: 1,
        initialPrice: 0.0,
        onSave: (name, qty, price) async {
          Navigator.pop(context);
          try {
            await _createItem(name: name, qty: qty, price: price);
            _snack("✅ Item added");
            await _fetch();
          } catch (e) {
            _snack("❌ ${e.toString()}");
          }
        },
      ),
    );
  }

  Future<void> _openEditSheet(OrderItem item) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ItemEditorSheet(
        title: "Edit Item",
        accent: _accentBlue,
        initialName: item.itemName,
        initialQty: item.qty,
        initialPrice: item.unitPrice,
        onSave: (name, qty, price) async {
          Navigator.pop(context);
          try {
            await _updateItem(item, name: name, qty: qty, price: price);
            _snack("✅ Item updated");
            await _fetch();
          } catch (e) {
            _snack("❌ ${e.toString()}");
          }
        },
      ),
    );
  }

  Future<void> _confirmDelete(OrderItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Container(
              height: 34,
              width: 34,
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.delete_outline, color: Colors.red),
            ),
            const SizedBox(width: 10),
            const Expanded(child: Text("Delete this item?")),
          ],
        ),
        content: Text(
          "This will remove:\n\n• ${item.itemName}\n• Item ID: #${item.id}",
          style: const TextStyle(height: 1.35),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (ok == true) {
      try {
        await _deleteItem(item);
        _snack("🗑️ Item deleted");
        await _fetch();
      } catch (e) {
        _snack("❌ ${e.toString()}");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        surfaceTintColor: _bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          color: _text,
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Order Items",
              style: TextStyle(color: _text, fontWeight: FontWeight.w900),
            ),
            Text(
              "Order #${widget.orderId}",
              style: TextStyle(fontSize: 12, color: _muted.withOpacity(0.95), fontWeight: FontWeight.w700),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: "Refresh",
            onPressed: _fetch,
            icon: const Icon(Icons.refresh_rounded),
            color: _text,
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateSheet,
        backgroundColor: _accentAmber,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text("Add Item", style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: _accentAmber,
          onRefresh: _fetch,
          child: _loading
              ? const _LoadingViewLight()
              : (_error != null)
                  ? _ErrorViewLight(error: _error!, onRetry: _fetch)
                  : Column(
                      children: [
                        // ✅ Professional summary (colorful gradient header)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: _border),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 18,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  _accentAmber.withOpacity(0.20),
                                  _accentBlue.withOpacity(0.14),
                                  Colors.white.withOpacity(0.85),
                                ],
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  height: 46,
                                  width: 46,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        _accentAmber.withOpacity(0.95),
                                        _accentBlue.withOpacity(0.85),
                                      ],
                                    ),
                                  ),
                                  child: const Icon(Icons.shopping_bag_rounded, color: Colors.white),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Items: ${_items.length}",
                                        style: const TextStyle(
                                          color: _text,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "Total: ₹${_orderTotal().toStringAsFixed(2)}",
                                        style: const TextStyle(
                                          color: _text,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        "Swipe down to refresh",
                                        style: TextStyle(
                                          color: _muted.withOpacity(0.95),
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                OutlinedButton.icon(
                                  onPressed: _openCreateSheet,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: _text,
                                    side: BorderSide(color: _border),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text("Quick Add", style: TextStyle(fontWeight: FontWeight.w900)),
                                ),
                              ],
                            ),
                          ),
                        ),

                        Expanded(
                          child: _items.isEmpty
                              ? _EmptyViewLight(onAdd: _openCreateSheet)
                              : ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 90),
                                  itemCount: _items.length,
                                  itemBuilder: (context, i) {
                                    final it = _items[i];
                                    final lineTotal = it.qty * it.unitPrice;
                                    final stripe = _stripeColorByIndex(i);

                                    return _OrderItemCard(
                                      stripe: stripe,
                                      item: it,
                                      prettyTime: _prettyTime(it.createdAt),
                                      lineTotal: lineTotal,
                                      onEdit: () => _openEditSheet(it),
                                      onDelete: () => _confirmDelete(it),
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
}

// ✅ Each item shown in its own professional colorful box/card
class _OrderItemCard extends StatelessWidget {
  final Color stripe;
  final OrderItem item;
  final String prettyTime;
  final double lineTotal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _OrderItemCard({
    required this.stripe,
    required this.item,
    required this.prettyTime,
    required this.lineTotal,
    required this.onEdit,
    required this.onDelete,
  });

  static const Color _text = Color(0xFF181310);
  static const Color _muted = Color(0xFF8D6E5E);
  static const Color _border = Color(0xFFEFE7E3);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // outer gradient ring (subtle)
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  stripe.withOpacity(0.28),
                  Colors.white,
                  stripe.withOpacity(0.12),
                ],
              ),
              border: Border.all(color: _border),
            ),
            child: Container(
              margin: const EdgeInsets.all(1.2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  // left stripe
                  Container(
                    width: 7,
                    height: 120,
                    decoration: BoxDecoration(
                      color: stripe,
                      borderRadius: const BorderRadius.horizontal(left: Radius.circular(18)),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.itemName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _text,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: stripe.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: stripe.withOpacity(0.35)),
                                ),
                                child: Text(
                                  "#${item.id}",
                                  style: TextStyle(
                                    color: stripe.withOpacity(0.95),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _pill("QTY", "${item.qty}", stripe),
                              _pill("UNIT", "₹${item.unitPrice.toStringAsFixed(2)}", stripe),
                              _pill("TOTAL", "₹${lineTotal.toStringAsFixed(2)}", stripe, strong: true),
                            ],
                          ),

                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(Icons.schedule_rounded, size: 16, color: _muted.withOpacity(0.95)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  prettyTime,
                                  style: TextStyle(
                                    color: _muted.withOpacity(0.95),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: "Edit",
                                onPressed: onEdit,
                                icon: Icon(Icons.edit_rounded, color: stripe.withOpacity(0.95)),
                              ),
                              IconButton(
                                tooltip: "Delete",
                                onPressed: onDelete,
                                icon: const Icon(Icons.delete_rounded, color: Colors.red),
                              ),
                            ],
                          ),
                        ],
                      ),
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

  static Widget _pill(String label, String value, Color stripe, {bool strong = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: stripe.withOpacity(0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: stripe.withOpacity(0.25)),
      ),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 12),
          children: [
            TextSpan(
              text: "$label: ",
              style: TextStyle(
                color: const Color(0xFF181310).withOpacity(0.70),
                fontWeight: FontWeight.w900,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                color: const Color(0xFF181310),
                fontWeight: strong ? FontWeight.w900 : FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Model ----------------

class OrderItem {
  final int id;
  final int orderId;
  final String itemName;
  final int qty;
  final double unitPrice;
  final DateTime? createdAt;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.itemName,
    required this.qty,
    required this.unitPrice,
    required this.createdAt,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    DateTime? dt;
    try {
      final raw = json["created_at"];
      if (raw != null) dt = DateTime.tryParse(raw.toString());
    } catch (_) {}

    return OrderItem(
      id: (json["id"] ?? 0) is int ? json["id"] : int.tryParse("${json["id"]}") ?? 0,
      orderId: (json["order_id"] ?? 0) is int ? json["order_id"] : int.tryParse("${json["order_id"]}") ?? 0,
      itemName: (json["item_name"] ?? "").toString(),
      qty: (json["qty"] ?? 0) is int ? json["qty"] : int.tryParse("${json["qty"]}") ?? 0,
      unitPrice: (json["unit_price"] ?? 0) is num
          ? (json["unit_price"] as num).toDouble()
          : double.tryParse("${json["unit_price"]}") ?? 0.0,
      createdAt: dt,
    );
  }
}

// ---------------- Editor Sheet (premium + colorful) ----------------

class _ItemEditorSheet extends StatefulWidget {
  final String title;
  final Color accent;

  final String initialName;
  final int initialQty;
  final double initialPrice;

  final Future<void> Function(String name, int qty, double price) onSave;

  const _ItemEditorSheet({
    required this.title,
    required this.accent,
    required this.initialName,
    required this.initialQty,
    required this.initialPrice,
    required this.onSave,
  });

  @override
  State<_ItemEditorSheet> createState() => _ItemEditorSheetState();
}

class _ItemEditorSheetState extends State<_ItemEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _qty;
  late final TextEditingController _price;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _qty = TextEditingController(text: widget.initialQty.toString());
    _price = TextEditingController(text: widget.initialPrice.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    _price.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  int _parseQty(String s) => int.tryParse(s.trim()) ?? 0;
  double _parsePrice(String s) => double.tryParse(s.trim()) ?? 0.0;

  Future<void> _save() async {
    final name = _name.text.trim();
    final qty = _parseQty(_qty.text);
    final price = _parsePrice(_price.text);

    if (name.isEmpty) return _toast("Please enter item name");
    if (qty <= 0) return _toast("Qty must be > 0");
    if (price < 0) return _toast("Price must be >= 0");

    setState(() => _saving = true);
    try {
      await widget.onSave(name, qty, price);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.of(context).viewInsets;

    return Padding(
      padding: EdgeInsets.only(bottom: insets.bottom),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          color: const Color(0xFFFFFBF0),
          border: Border.all(color: const Color(0xFFEFE7E3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              blurRadius: 30,
              offset: const Offset(0, -10),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 5,
                width: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFF8D6E5E).withOpacity(0.25),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    height: 42,
                    width: 42,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          widget.accent.withOpacity(0.95),
                          const Color(0xFF2563EB).withOpacity(0.75),
                        ],
                      ),
                    ),
                    child: const Icon(Icons.fastfood_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: Color(0xFF181310),
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Color(0xFF181310)),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _name,
                style: const TextStyle(color: Color(0xFF181310), fontWeight: FontWeight.w800),
                decoration: _dec("Item name", widget.accent),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _qty,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Color(0xFF181310), fontWeight: FontWeight.w800),
                      decoration: _dec("Qty", widget.accent),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _price,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(color: Color(0xFF181310), fontWeight: FontWeight.w800),
                      decoration: _dec("Unit price", widget.accent),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF181310),
                        side: const BorderSide(color: Color(0xFFEFE7E3)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.close_rounded),
                      label: const Text("Cancel", style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: widget.accent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.save_rounded, color: Colors.white),
                      label: Text(
                        _saving ? "Saving..." : "Save",
                        style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _dec(String label, Color accent) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF8D6E5E), fontWeight: FontWeight.w700),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFEFE7E3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: accent.withOpacity(0.95), width: 1.6),
      ),
    );
  }
}

// ---------------- States (Light theme) ----------------

class _LoadingViewLight extends StatelessWidget {
  const _LoadingViewLight();

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(14),
      children: List.generate(
        6,
        (i) => Container(
          height: 118,
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEFE7E3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorViewLight extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorViewLight({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: Colors.red.withOpacity(0.06),
            border: Border.all(color: Colors.red.withOpacity(0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Something went wrong",
                style: TextStyle(color: Color(0xFF181310), fontWeight: FontWeight.w900, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                error,
                style: TextStyle(color: const Color(0xFF181310).withOpacity(0.80), height: 1.3),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onRetry,
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD97706)),
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                label: const Text("Retry", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyViewLight extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyViewLight({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFFD97706).withOpacity(0.16),
                const Color(0xFF2563EB).withOpacity(0.12),
                Colors.white.withOpacity(0.90),
              ],
            ),
            border: Border.all(color: const Color(0xFFEFE7E3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "No items yet",
                style: TextStyle(color: Color(0xFF181310), fontWeight: FontWeight.w900, fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                "Add items to this order (name, qty and price).",
                style: TextStyle(color: const Color(0xFF8D6E5E).withOpacity(0.95), height: 1.35, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onAdd,
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD97706)),
                icon: const Icon(Icons.add_rounded, color: Colors.white),
                label: const Text("Add Item", style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
