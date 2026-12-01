import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bottom navigation এর বর্তমান tab (0 Home, 1 Categories, 2 Cart, 3 Wish)
final navIndexProvider = StateProvider<int>((ref) => 0);
