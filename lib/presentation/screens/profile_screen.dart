import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../core/utils/validators.dart';
import '../providers/auth_provider.dart';
import '../providers/nav_provider.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';
import 'admin/admin_screen.dart';
import 'orders_screen.dart';

/// Profile দেখা ও edit (read-my-profile, update-my-profile), My Orders, Logout
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _first, _last, _phone, _city, _address;

  @override
  void initState() {
    super.initState();
    final u = ref.read(authProvider).valueOrNull;
    _first = TextEditingController(text: u?.firstName ?? '');
    _last = TextEditingController(text: u?.lastName ?? '');
    _phone = TextEditingController(text: u?.phone ?? '');
    _city = TextEditingController(text: u?.city ?? '');
    _address = TextEditingController(text: u?.address ?? '');
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _phone, _city, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    await ref.read(authProvider.notifier).updateProfile({
      'first_name': _first.text.trim(),
      'last_name': _last.text.trim(),
      'phone': _phone.text.trim(),
      'city': _city.text.trim(),
      'address': _address.text.trim(),
    });
    if (mounted) showMessage(context, 'Profile update হয়েছে');
  }

  Future<void> _logout() async {
    ref.read(navIndexProvider.notifier).state = 0;
    await ref.read(authProvider.notifier).logout();
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).valueOrNull;
    final email = user?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), leading: const BackButton()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _form,
          child: Column(children: [
            const CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.primaryLight,
              child: Icon(Icons.person, size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(email, style: const TextStyle(color: AppColors.textLight, fontSize: 13)),
            const SizedBox(height: 18),
            AppTextField(controller: _first, hint: 'First Name', validator: requiredField),
            const SizedBox(height: 12),
            AppTextField(controller: _last, hint: 'Last Name', validator: requiredField),
            const SizedBox(height: 12),
            AppTextField(controller: _phone, hint: 'Mobile', keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            AppTextField(controller: _city, hint: 'City'),
            const SizedBox(height: 12),
            AppTextField(controller: _address, hint: 'Shipping Address', maxLines: 3),
            const SizedBox(height: 18),
            PrimaryButton(label: 'Update Profile', onPressed: _save),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => pushPage(context, const OrdersScreen()),
              icon: const Icon(Icons.receipt_long_outlined, size: 18),
              label: const Text('My Orders'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
              ),
            ),
            if (user?.isAdmin ?? false)
              OutlinedButton.icon(
                onPressed: () => pushPage(context, const AdminScreen()),
                icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
                label: const Text('Admin Panel'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                ),
              ),
            TextButton(
              onPressed: _logout,
              child: const Text('Logout', style: TextStyle(color: AppColors.danger)),
            ),
          ]),
        ),
      ),
    );
  }
}
