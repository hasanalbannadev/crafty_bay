import '../constants/api_constants.dart';

/// Helpers that read data out of API responses.
/// They tolerate small shape differences such as {data: ...} or {data: {items: [...]}}.

dynamic unwrap(dynamic body) {
  var d = body;
  while (d is Map && d['data'] != null) {
    d = d['data'];
  }
  return d;
}

/// Reads a list of objects from a response
List<Map<String, dynamic>> asList(dynamic body) {
  final d = unwrap(body);
  dynamic list = d;
  if (d is Map) {
    list = d.values
        .cast<dynamic>()
        .firstWhere((v) => v is List, orElse: () => <dynamic>[]);
  }
  if (list is! List) return [];
  return list
      .whereType<Map>()
      .map((e) => Map<String, dynamic>.from(e))
      .toList();
}

/// Reads one object from a response. Uses it from inside any of `keys` when present
Map<String, dynamic> asMap(dynamic body, [List<String> keys = const []]) {
  final d = unwrap(body);
  if (d is! Map) return {};
  for (final k in keys) {
    if (d[k] is Map) return Map<String, dynamic>.from(d[k] as Map);
  }
  return Map<String, dynamic>.from(d);
}

/// Finds a string at any depth of a response (e.g. a token or a payment url)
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

/// `_id`, or the plain id string when the server did not populate it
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

const _imageKeys = [
  'url',
  'secure_url',
  'photo_url',
  'image_url',
  'photo',
  'image',
  'src',
  'path',
];

/// Turns a relative path into a full URL (the API may return `/uploads/a.png`).
String absoluteUrl(String value) {
  final v = value.trim();
  if (v.isEmpty || v.startsWith('http') || v.startsWith('data:')) return v;
  if (v.startsWith('//')) return 'https:$v';
  return '${ApiConstants.origin}${v.startsWith('/') ? '' : '/'}$v';
}

/// Finds one image URL in a value that may be a String, a Map or a List.
String imageUrl(dynamic v) {
  if (v is String) return absoluteUrl(v);
  if (v is List) {
    for (final e in v) {
      final r = imageUrl(e);
      if (r.isNotEmpty) return r;
    }
  }
  if (v is Map) {
    for (final k in _imageKeys) {
      final r = imageUrl(v[k]);
      if (r.isNotEmpty) return r;
    }
  }
  return '';
}

/// Returns the first image found under any of [keys] of [json].
String firstImage(Map<String, dynamic> json, List<String> keys) {
  for (final k in keys) {
    final r = imageUrl(json[k]);
    if (r.isNotEmpty) return r;
  }
  return '';
}

/// Collects every image URL from a list (or a single value).
List<String> imageList(dynamic v) {
  final items = v is List ? v : (v == null ? const [] : [v]);
  return items.map(imageUrl).where((e) => e.isNotEmpty).toList();
}
