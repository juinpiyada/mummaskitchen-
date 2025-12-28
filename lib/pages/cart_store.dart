import 'package:flutter/foundation.dart';

class CartItemModel {
  final String id; // use title as id
  final String title;
  final String imageUrl;
  final double price;
  int qty;

  CartItemModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.qty,
  });
}

class CartStore extends ChangeNotifier {
  CartStore._();
  static final CartStore instance = CartStore._();

  final Map<String, CartItemModel> _items = {};

  List<CartItemModel> get items => _items.values.toList();

  int get itemCount => _items.values.fold(0, (s, i) => s + i.qty);

  double get subtotal =>
      _items.values.fold(0.0, (s, i) => s + (i.price * i.qty));

  double get taxesAndCharges => _items.isEmpty ? 0.0 : 2.50; // flat charge
  double get grandTotal => subtotal + taxesAndCharges;

  void addItem({
    required String title,
    required String imageUrl,
    required double price,
  }) {
    final id = title.trim();
    if (_items.containsKey(id)) {
      _items[id]!.qty += 1;
    } else {
      _items[id] = CartItemModel(
        id: id,
        title: title,
        imageUrl: imageUrl,
        price: price,
        qty: 1,
      );
    }
    notifyListeners();
  }

  void inc(String id) {
    if (!_items.containsKey(id)) return;
    _items[id]!.qty += 1;
    notifyListeners();
  }

  void dec(String id) {
    if (!_items.containsKey(id)) return;
    final it = _items[id]!;
    if (it.qty > 1) {
      it.qty -= 1;
    } else {
      _items.remove(id);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
