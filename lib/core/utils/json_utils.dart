/// API response থেকে data বের করার helper।
/// Response এর গঠন একটু আলাদা হলেও ({data: ...}, {data: {items: [...]}} ইত্যাদি) কাজ করবে।

dynamic unwrap(dynamic body) {
  var d = body;
  while (d is Map && d['data'] != null) {
    d = d['data'];
  }
  return d;
}

/// Response থেকে object এর list বের করে
List<Map<String, dynamic>> asList(dynamic body) {
  final d = unwrap(body);
  dynamic list = d;
  if (d is Map) {
    list = d.values.firstWhere((v) => v is List, orElse: () => <dynamic>[]);
  }
  if (list is! List) return [];
  return list
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
}

/// Response থেকে একটা object বের করে। `keys` এ দেওয়া নামের ভিতরে থাকলে সেটাই নেয়
Map<String, dynamic> asMap(dynamic body, [List<String> keys = const []]) {
  final d = unwrap(body);
  if (d is! Map) return {};
  for (final k in keys) {
    if (d[k] is Map) return Map<String, dynamic>.from(d[k] as Map);
  }
  return Map<String, dynamic>.from(d);
}

/// Response এর যেকোনো গভীরতায় থাকা string খুঁজে বের করে (যেমন token, payment url)
String? findString(dynamic node, List<String> keys) {
  if (node is Map) {
    for (final e in node.entries) {
      final v = e.value;
      if (keys.contains(e.key) && v is String && v.isNotEmpty) return v;
    }
    for (final v in node.values) {
      final r = findString(v, keys);
      if (r != null) return r;
    }
  } else if (node is List) {
    for (final v in node) {
      final r = findString(v, keys);
      if (r != null) return r;
    }
  }
  return null;
}

/// `_id` অথবা populate না হলে সরাসরি id string
String? idOf(dynamic v) {
  if (v is Map) return (v['_id'] ?? v['id'])?.toString();
  return v?.toString();
}

String str(dynamic v) => v == null ? '' : v.toString();

double toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse(str(v)) ?? 0;

int toInt(dynamic v) => v is num ? v.toInt() : int.tryParse(str(v)) ?? 0;

List<String> toStringList(dynamic v) =>
    v is List ? v.map((e) => e.toString()).toList() : <String>[];
