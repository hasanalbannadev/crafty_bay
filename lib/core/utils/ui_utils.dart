import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// নতুন page খোলার shortcut
/// `name` দিলে route এর নাম থাকে (login এর পর্দাগুলো একসাথে বন্ধ করতে লাগে)
Future<T?> pushPage<T>(BuildContext context, Widget page, {String? name}) =>
    Navigator.of(context).push<T>(MaterialPageRoute(
      settings: RouteSettings(name: name),
      builder: (_) => page,
    ));

/// নিচে ছোট message (snackbar) দেখায়
void showMessage(BuildContext context, Object message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message.toString()),
      backgroundColor: error ? AppColors.danger : AppColors.primary,
      behavior: SnackBarBehavior.floating,
    ));
}

String money(double v) => '\$${v.toStringAsFixed(v % 1 == 0 ? 0 : 2)}';

/// Product এর color (নাম অথবা hex) থেকে Flutter Color বানায়
Color colorFromName(String value) {
  const Map<String, Color> names = {
    'black': Colors.black,
    'white': Colors.white,
    'red': Colors.red,
    'blue': Colors.blue,
    'green': Colors.green,
    'yellow': Colors.yellow,
    'orange': Colors.orange,
    'brown': Color(0xFF795548),
    'grey': Colors.grey,
    'gray': Colors.grey,
    'pink': Colors.pink,
    'purple': Colors.purple,
    'silver': Color(0xFFC0C0C0),
  };
  final v = value.trim().toLowerCase();
  if (names.containsKey(v)) return names[v]!;

  final hex = v.replaceAll('#', '');
  final n = int.tryParse(hex, radix: 16);
  if (n != null && (hex.length == 6 || hex.length == 8)) {
    return Color(hex.length == 6 ? 0xFF000000 | n : n);
  }
  return Colors.grey;
}
