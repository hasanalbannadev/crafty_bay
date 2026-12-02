import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../screens/profile_screen.dart';
import '../screens/search_screen.dart';
import 'app_logo.dart';
import 'login_guard.dart';

/// Home এর উপরের অংশ: logo, তিনটা গোল icon, আর search box
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    const noBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
      borderSide: BorderSide.none,
    );

    return Column(children: [
      Row(children: [
        const AppLogo(size: 26, horizontal: true),
        const Spacer(),
        _RoundIcon(Icons.person_outline, () async {
          if (await ensureLoggedIn(context) && context.mounted) {
            pushPage(context, const ProfileScreen());
          }
        }),
        const SizedBox(width: 8),
        _RoundIcon(Icons.call_outlined, () => showMessage(context, 'Support শীঘ্রই আসছে')),
        const SizedBox(width: 8),
        _RoundIcon(Icons.notifications_none, () => showMessage(context, 'কোনো নতুন notification নেই')),
      ]),
      const SizedBox(height: 14),
      TextField(
        textInputAction: TextInputAction.search,
        onSubmitted: (q) => pushPage(context, SearchScreen(initialQuery: q)),
        decoration: const InputDecoration(
          hintText: 'Search',
          prefixIcon: Icon(Icons.search, color: AppColors.text),
          filled: true,
          fillColor: AppColors.fieldFill,
          border: noBorder,
          enabledBorder: noBorder,
          focusedBorder: noBorder,
        ),
      ),
    ]);
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIcon(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          color: AppColors.fieldFill,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: AppColors.textLight),
      ),
    );
  }
}
