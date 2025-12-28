// ✅ File: lib/pages/order_actions/campus_life_actions_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// =======================================================
///  CAMPUS LIFE ACTIONS (Colourful + Professional UI)
///  - Uses the same API idea as your Order Actions module
///  - BUT UI labels are changed to "Campus Life"
///  - Payload/JSON parsing supports BOTH keys:
///      order_id  OR  campus_life_id
/// =======================================================

class CampusLifeActionsPage extends StatefulWidget {
  final int campusLifeId;

  /// Example:
  /// If mounted like: app.use("/api/app-order-actions", router)
  /// then baseUrl: "http://localhost:9090/api/app-order-actions"
  final String baseUrl;

  const CampusLifeActionsPage({
    super.key,
    required this.campusLifeId,
    required this.baseUrl,
  });

  @override
  State<CampusLifeActionsPage> createState() => _CampusLifeActionsPageState();
}

class _CampusLifeActionsPageState extends State<CampusLifeActionsPage> {
  bool _loading = true;
  String? _error;
  List<CampusLifeAction> _items = [];

  // ---------- Campus Life Theme Tokens ----------
  static const Color _bgTop = Color(0xFFF6F9FF);
  static const Color _bgBottom = Color(0xFFFFFFFF);

  static const Color _ink = Color(0xFF0F172A); // slate-900
  static const Color _muted = Color(0xFF64748B); // slate-500
  static const Color _cardBorder = Color(0xFFE9EEF7);

  static const Color _brand1 = Color(0xFF2563EB); // blue
  static const Color _brand2 = Color(0xFF06B6D4); // cyan
  static const Color _brand3 = Color(0xFF8B5CF6); // violet
  static const Color _brand4 = Color(0xFFF97316); // orange

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  // ---------------- API ----------------

  Uri _urlGetByCampus(int campusLifeId) => Uri.parse("${widget.baseUrl}/$campusLifeId");
  Uri _urlCreate() => Uri.parse(widget.baseUrl);
  Uri _urlUpdate(int id) => Uri.parse("${widget.baseUrl}/$id");
  Uri _urlDelete(int id) => Uri.parse("${widget.baseUrl}/$id");

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final res = await http.get(_urlGetByCampus(widget.campusLifeId));

      // 404 = no actions -> show empty state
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

      final data = jsonDecode(res.body);
      final list = (data as List).map((e) => CampusLifeAction.fromJson(e)).toList();

      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _createAction({
    required String text,
    required String type,
    required bool primary,
  }) async {
    // ✅ Supports both backend keys (order_id OR campus_life_id)
    final payload = {
      "campus_life_id": widget.campusLifeId,
      "order_id": widget.campusLifeId, // keep compatibility if your backend is still "order_id"
      "action_text": text,
      "action_type": type,
      "action_primary": primary,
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

  Future<void> _updateAction(
    CampusLifeAction item, {
    required String text,
    required String type,
    required bool primary,
  }) async {
    final payload = {
      "action_text": text,
      "action_type": type,
      "action_primary": primary,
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

  Future<void> _deleteAction(CampusLifeAction item) async {
    final res = await http.delete(_urlDelete(item.id));
    if (res.statusCode != 200) {
      throw Exception("DELETE failed: ${res.statusCode} ${res.body}");
    }
  }

  // ---------------- UI helpers ----------------

  Color _typeColor(String type) {
    final t = type.trim().toLowerCase();
    if (t == "success" || t == "completed" || t == "done") return const Color(0xFF16A34A); // green
    if (t == "warning" || t == "pending" || t == "hold") return const Color(0xFFF59E0B); // amber
    if (t == "danger" || t == "failed" || t == "cancelled") return const Color(0xFFEF4444); // red
    if (t == "info" || t == "note") return const Color(0xFF2563EB); // blue
    return const Color(0xFF8B5CF6); // violet
  }

  String _prettyTime(DateTime? dt) {
    if (dt == null) return "—";
    final d = dt.toLocal();
    String two(int n) => n.toString().padLeft(2, "0");
    return "${d.year}-${two(d.month)}-${two(d.day)}  ${two(d.hour)}:${two(d.minute)}";
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openCreateSheet() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ActionEditorSheet(
        title: "Add Campus Life Update",
        accent: _brand3,
        initialText: "",
        initialType: "info",
        initialPrimary: false,
        onSave: (text, type, primary) async {
          Navigator.pop(context);
          try {
            await _createAction(text: text, type: type, primary: primary);
            _snack("✅ Update added");
            await _fetch();
          } catch (e) {
            _snack("❌ ${e.toString()}");
          }
        },
      ),
    );
  }

  Future<void> _openEditSheet(CampusLifeAction item) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ActionEditorSheet(
        title: "Edit Update #${item.id}",
        accent: _typeColor(item.actionType),
        initialText: item.actionText,
        initialType: item.actionType,
        initialPrimary: item.actionPrimary,
        onSave: (text, type, primary) async {
          Navigator.pop(context);
          try {
            await _updateAction(item, text: text, type: type, primary: primary);
            _snack("✅ Update saved");
            await _fetch();
          } catch (e) {
            _snack("❌ ${e.toString()}");
          }
        },
      ),
    );
  }

  Future<void> _confirmDelete(CampusLifeAction item) async {
    final accent = _typeColor(item.actionType);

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
                color: accent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.delete_outline, color: accent),
            ),
            const SizedBox(width: 10),
            const Expanded(child: Text("Delete this update?")),
          ],
        ),
        content: Text(
          "This will permanently remove update #${item.id}.\n\n“${item.actionText}”",
          style: const TextStyle(height: 1.35),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: accent,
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
        await _deleteAction(item);
        _snack("🗑️ Update deleted");
        await _fetch();
      } catch (e) {
        _snack("❌ ${e.toString()}");
      }
    }
  }

  Widget _gradientFab({required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_brand3, _brand1, _brand2],
          ),
          boxShadow: [
            BoxShadow(
              color: _brand3.withOpacity(0.22),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, color: Colors.white),
            SizedBox(width: 10),
            Text(
              "Add Update",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF2563EB),
            Color(0xFF8B5CF6),
            Color(0xFF06B6D4),
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            Container(
              height: 44,
              width: 44,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.25)),
              ),
              child: const Icon(Icons.campaign_rounded, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Campus Life Updates",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Campus Life ID: ${widget.campusLifeId}",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.92),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: "Refresh",
              onPressed: _fetch,
              icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionCard(CampusLifeAction a) {
    final accent = _typeColor(a.actionType);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            // top colorful strip
            Container(
              height: 7,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    accent,
                    _brand3.withOpacity(0.9),
                    _brand2.withOpacity(0.9),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: accent.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: accent.withOpacity(0.22)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.bolt_rounded, size: 16, color: accent),
                            const SizedBox(width: 6),
                            Text(
                              (a.actionType.isEmpty ? "INFO" : a.actionType).toUpperCase(),
                              style: TextStyle(
                                color: accent,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (a.actionPrimary)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _brand4.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: _brand4.withOpacity(0.24)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.star_rounded, size: 16, color: _brand4),
                              SizedBox(width: 6),
                              Text(
                                "HIGHLIGHT",
                                style: TextStyle(
                                  color: _brand4,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          "#${a.id}",
                          style: const TextStyle(
                            color: _ink,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    a.actionText,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 15,
                      height: 1.35,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.schedule_rounded, size: 16, color: _muted.withOpacity(0.9)),
                      const SizedBox(width: 6),
                      Text(
                        _prettyTime(a.createdAt),
                        style: const TextStyle(
                          color: _muted,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: "Edit",
                        onPressed: () => _openEditSheet(a),
                        icon: Icon(Icons.edit_rounded, color: accent),
                      ),
                      IconButton(
                        tooltip: "Delete",
                        onPressed: () => _confirmDelete(a),
                        icon: const Icon(Icons.delete_rounded, color: Color(0xFFEF4444)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgBottom,
      floatingActionButton: _gradientFab(onTap: _openCreateSheet),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgTop, _bgBottom],
          ),
        ),
        child: Column(
          children: [
            _header(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _fetch,
                child: _loading
                    ? const _LoadingView()
                    : (_error != null)
                        ? _ErrorView(error: _error!, onRetry: _fetch)
                        : (_items.isEmpty)
                            ? _EmptyView(onAdd: _openCreateSheet)
                            : ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(14, 12, 14, 96),
                                itemCount: _items.length,
                                itemBuilder: (context, i) => _actionCard(_items[i]),
                              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Model ----------------

class CampusLifeAction {
  final int id;
  final int campusLifeId; // (order_id OR campus_life_id)
  final String actionText;
  final String actionType;
  final bool actionPrimary;
  final DateTime? createdAt;

  CampusLifeAction({
    required this.id,
    required this.campusLifeId,
    required this.actionText,
    required this.actionType,
    required this.actionPrimary,
    required this.createdAt,
  });

  factory CampusLifeAction.fromJson(Map<String, dynamic> json) {
    DateTime? dt;
    try {
      final raw = json["created_at"] ?? json["createdAt"];
      if (raw != null) dt = DateTime.tryParse(raw.toString());
    } catch (_) {}

    int toInt(dynamic v) => (v is int) ? v : int.tryParse("${v ?? 0}") ?? 0;

    // ✅ Support both keys from backend
    final campusId = toInt(json["campus_life_id"] ?? json["order_id"] ?? json["campusLifeId"]);

    return CampusLifeAction(
      id: toInt(json["id"]),
      campusLifeId: campusId,
      actionText: (json["action_text"] ?? json["actionText"] ?? "").toString(),
      actionType: (json["action_type"] ?? json["actionType"] ?? "info").toString(),
      actionPrimary: (json["action_primary"] ?? json["actionPrimary"] ?? false) == true,
      createdAt: dt,
    );
  }
}

// ---------------- Editor Sheet ----------------

class _ActionEditorSheet extends StatefulWidget {
  final String title;
  final Color accent;

  final String initialText;
  final String initialType;
  final bool initialPrimary;

  final Future<void> Function(String text, String type, bool primary) onSave;

  const _ActionEditorSheet({
    required this.title,
    required this.accent,
    required this.initialText,
    required this.initialType,
    required this.initialPrimary,
    required this.onSave,
  });

  @override
  State<_ActionEditorSheet> createState() => _ActionEditorSheetState();
}

class _ActionEditorSheetState extends State<_ActionEditorSheet> {
  late final TextEditingController _text;
  String _type = "info";
  bool _primary = false;
  bool _saving = false;

  final List<String> _types = const [
    "info",
    "note",
    "success",
    "warning",
    "danger",
    "pending",
    "completed",
    "cancelled",
  ];

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: widget.initialText);
    _type = widget.initialType.trim().isEmpty ? "info" : widget.initialType.trim().toLowerCase();
    _primary = widget.initialPrimary;
    if (!_types.contains(_type)) _type = "info";
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _text.text.trim();
    if (text.isEmpty) {
      _toast("Please write update text");
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onSave(text, _type, _primary);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;

    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 22,
              offset: const Offset(0, -6),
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
                  color: const Color(0xFFE2E8F0),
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
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          widget.accent.withOpacity(0.95),
                          widget.accent.withOpacity(0.55),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.task_alt_rounded, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _text,
                maxLines: 3,
                style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700),
                decoration: InputDecoration(
                  labelText: "Update text",
                  labelStyle: const TextStyle(color: Color(0xFF64748B)),
                  filled: true,
                  fillColor: const Color(0xFFF1F5F9),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: widget.accent.withOpacity(0.95), width: 1.6),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _type,
                      dropdownColor: Colors.white,
                      iconEnabledColor: const Color(0xFF0F172A),
                      items: _types
                          .map(
                            (t) => DropdownMenuItem(
                              value: t,
                              child: Text(
                                t.toUpperCase(),
                                style: const TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w800),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _saving ? null : (v) => setState(() => _type = (v ?? "info")),
                      decoration: InputDecoration(
                        labelText: "Update type",
                        labelStyle: const TextStyle(color: Color(0xFF64748B)),
                        filled: true,
                        fillColor: const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: widget.accent.withOpacity(0.95), width: 1.6),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Color(0xFFF97316)),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              "Highlight",
                              style: TextStyle(
                                color: Color(0xFF0F172A),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Switch(
                            value: _primary,
                            onChanged: _saving ? null : (v) => setState(() => _primary = v),
                          ),
                        ],
                      ),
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
                        foregroundColor: const Color(0xFF0F172A),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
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
}

// ---------------- States ----------------

class _LoadingView extends StatelessWidget {
  const _LoadingView();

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
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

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
            color: const Color(0xFFFEF2F2),
            border: Border.all(color: const Color(0xFFFCA5A5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Something went wrong",
                style: TextStyle(color: Color(0xFF991B1B), fontWeight: FontWeight.w900, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                error,
                style: const TextStyle(color: Color(0xFF7F1D1D), height: 1.3),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text("Retry"),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyView extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyView({required this.onAdd});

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
                const Color(0xFF2563EB).withOpacity(0.10),
                const Color(0xFF8B5CF6).withOpacity(0.10),
                const Color(0xFF06B6D4).withOpacity(0.08),
                Colors.white,
              ],
            ),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "No updates yet",
                style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w900, fontSize: 18),
              ),
              const SizedBox(height: 8),
              const Text(
                "Add your first Campus Life update (notes, status, reminders, follow-ups).",
                style: TextStyle(color: Color(0xFF64748B), height: 1.35, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onAdd,
                style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6)),
                icon: const Icon(Icons.add_rounded),
                label: const Text("Add Update"),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
