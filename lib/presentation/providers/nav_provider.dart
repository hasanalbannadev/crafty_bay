import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Current bottom navigation tab (0 Home, 1 Categories, 2 Cart, 3 Wish)
final navIndexProvider = StateProvider<int>((ref) => 0);
