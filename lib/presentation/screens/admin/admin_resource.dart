import 'package:flutter_riverpod/flutter_riverpod.dart';

enum FieldKind { text, number, list }

/// Admin form এর একটা ঘর। `createOnly` ঘর edit এ পাঠানো হয় না (API update এ নেই)
class AdminField {
  final String key, label;
  final FieldKind kind;
  final bool required, createOnly;

  const AdminField(
    this.key,
    this.label, {
    this.kind = FieldKind.text,
    this.required = false,
    this.createOnly = false,
  });
}

/// তালিকার এক লাইন: id, লেখা, আর form এ ভরার মান
class AdminRow {
  final String id, title, subtitle;
  final Map<String, String> values;

  const AdminRow({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.values = const {},
  });
}

/// একটা admin বিভাগ (Brand / Category / Product / Slide) কীভাবে চলে তার বর্ণনা
class AdminResource {
  final String title;
  final List<AdminField> fields;
  final Future<List<AdminRow>> Function(WidgetRef ref) load;
  final Future<void> Function(WidgetRef ref, Map<String, dynamic> body) create;
  final Future<void> Function(WidgetRef ref, String id, Map<String, dynamic> body)?
      update;
  final Future<void> Function(WidgetRef ref, String id) delete;

  /// Edit খোলার সময় server থেকে ঐ একটার সর্বশেষ তথ্য আনে (read-brand / read-category /
  /// read-product-by-slug)। না থাকলে তালিকার তথ্যই চলে।
  final Future<AdminRow> Function(WidgetRef ref, AdminRow row)? refresh;

  const AdminResource({
    required this.title,
    required this.fields,
    required this.load,
    required this.create,
    required this.delete,
    this.update,
    this.refresh,
  });
}

/// Form এর লেখা থেকে API body বানায়: number → string ("12000"), list → কমা দিয়ে ভাগ
Map<String, dynamic> buildBody(
  List<AdminField> fields,
  Map<String, String> input, {
  required bool creating,
}) {
  final body = <String, dynamic>{};
  for (final f in fields) {
    if (f.createOnly && !creating) continue;
    final v = (input[f.key] ?? '').trim();
    if (v.isEmpty) continue;
    body[f.key] = f.kind == FieldKind.list
        ? v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList()
        : v;
  }
  return body;
}
