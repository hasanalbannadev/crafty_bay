import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/nav_provider.dart';

/// App bar of the Categories / Cart / Wish tabs. The back arrow goes to the Home tab
class TabAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;

  const TabAppBar({super.key, required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBar(
      title: Text(title),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        onPressed: () => ref.read(navIndexProvider.notifier).state = 0,
      ),
    );
  }
}
