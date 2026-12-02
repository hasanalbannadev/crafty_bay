import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Guest এর cart এর এক লাইন (শুধু product id + পছন্দ, দাম server থেকে আনা হয়)
class LocalCartLine {
  final String id, productId, color, size;
  final int quantity;

  const LocalCartLine({
    required this.id,
    required this.productId,
    required this.quantity,
    this.color = '',
    this.size = '',
  });

  LocalCartLine withQuantity(int q) => LocalCartLine(
      id: id, productId: productId, quantity: q, color: color, size: size);

  Map<String, dynamic> toJson() => {
        'id': id,
        'productId': productId,
        'quantity': quantity,
        'color': color,
        'size': size,
      };

  factory LocalCartLine.fromJson(Map<String, dynamic> j) => LocalCartLine(
        id: '${j['id']}',
        productId: '${j['productId']}',
        quantity: (j['quantity'] as num?)?.toInt() ?? 1,
        color: '${j['color'] ?? ''}',
        size: '${j['size'] ?? ''}',
      );
}

/// Login ছাড়া cart ফোনের SharedPreferences এ থাকে
class LocalCartDataSource {
  static const _key = 'guest_cart';
  final SharedPreferences _prefs;
  const LocalCartDataSource(this._prefs);

  List<LocalCartLine> read() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => LocalCartLine.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return []; // নষ্ট data হলে খালি cart
    }
  }

  Future<void> write(List<LocalCartLine> lines) => _prefs.setString(
      _key, jsonEncode(lines.map((l) => l.toJson()).toList()));

  Future<void> clear() => _prefs.remove(_key);
}
