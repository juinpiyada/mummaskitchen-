import 'package:flutter/material.dart';

class MyAddressesPage extends StatefulWidget {
  const MyAddressesPage({super.key});

  @override
  State<MyAddressesPage> createState() => _MyAddressesPageState();
}

class _MyAddressesPageState extends State<MyAddressesPage> {
  static const Color _bg = Color(0xFFF7F6FF);
  static const Color _text = Color(0xFF14121A);
  static const Color _muted = Color(0xFF6F6A7A);
  static const Color _border = Color(0xFFEAE7F2);

  static const LinearGradient _grad = LinearGradient(
    colors: [Color(0xFF13A4FF), Color(0xFF6D5DF6), Color(0xFF9C59FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Demo addresses
  final List<Map<String, dynamic>> _addresses = [
    {
      "title": "Home",
      "line": "12B, Park Street, Kolkata, West Bengal",
      "pin": "700016",
      "default": true,
    },
    {
      "title": "Office",
      "line": "Salt Lake Sector V, Kolkata, West Bengal",
      "pin": "700091",
      "default": false,
    },
  ];

  void _addAddressDialog() {
    final title = TextEditingController();
    final line = TextEditingController();
    final pin = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        final bottom = MediaQuery.of(context).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: bottom),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 5,
                  width: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAE7F2),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  "Add Address",
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
                const SizedBox(height: 12),

                _field(controller: title, label: "Title (Home/Office)", icon: Icons.title),
                const SizedBox(height: 10),
                _field(controller: line, label: "Address Line", icon: Icons.location_on_outlined),
                const SizedBox(height: 10),
                _field(controller: pin, label: "Pincode", icon: Icons.pin_drop_outlined, keyboard: TextInputType.number),

                const SizedBox(height: 14),
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: _grad,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      if (title.text.trim().isEmpty ||
                          line.text.trim().isEmpty ||
                          pin.text.trim().isEmpty) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Please fill all fields")),
                        );
                        return;
                      }

                      setState(() {
                        _addresses.add({
                          "title": title.text.trim(),
                          "line": line.text.trim(),
                          "pin": pin.text.trim(),
                          "default": false,
                        });
                      });
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      "Save Address",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text("My Addresses"),
        centerTitle: true,
        elevation: 0,
        foregroundColor: _text,
        backgroundColor: Colors.white,
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: _grad,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: FloatingActionButton(
          onPressed: _addAddressDialog,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _HeaderCard(
            title: "Delivery Addresses",
            subtitle: "Add, edit and set default address",
            gradient: _grad,
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 14),

          ..._addresses.asMap().entries.map((e) {
            final idx = e.key;
            final a = e.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 16,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        gradient: _grad,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.home_outlined, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  a["title"].toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    color: _text,
                                  ),
                                ),
                              ),
                              if (a["default"] == true)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1EEFF),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: const Text(
                                    "DEFAULT",
                                    style: TextStyle(
                                      color: Color(0xFF6D5DF6),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            a["line"].toString(),
                            style: const TextStyle(
                              color: _muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "PIN: ${a["pin"]}",
                            style: const TextStyle(
                              color: _muted,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    for (final m in _addresses) {
                                      m["default"] = false;
                                    }
                                    _addresses[idx]["default"] = true;
                                  });
                                },
                                icon: const Icon(Icons.check_circle_outline),
                                label: const Text("Set Default"),
                              ),
                              const SizedBox(width: 6),
                              TextButton.icon(
                                onPressed: () {
                                  setState(() => _addresses.removeAt(idx));
                                },
                                icon: const Icon(Icons.delete_outline),
                                label: const Text("Delete"),
                                style: TextButton.styleFrom(
                                  foregroundColor: const Color(0xFFE64B4B),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboard,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
        filled: true,
        fillColor: const Color(0xFFF9F8FF),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF6D5DF6), width: 1.6),
        ),
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final IconData icon;

  const _HeaderCard({
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 18,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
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
