import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../core/utils/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_logo.dart';
import '../widgets/app_text_field.dart';
import '../widgets/login_guard.dart';
import '../widgets/primary_button.dart';
import 'otp_screen.dart';

/// "Complete Profile" পর্দা: signup API call করে, তারপর OTP পর্দায় যায়
class CompleteProfileScreen extends ConsumerStatefulWidget {
  final String email;
  final String password;

  const CompleteProfileScreen({
    super.key,
    required this.email,
    required this.password,
  });

  @override
  ConsumerState<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();

  @override
  void dispose() {
    for (final c in [_first, _last, _phone, _city, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _complete() async {
    if (!_form.currentState!.validate()) return;
    await ref.read(authProvider.notifier).signup({
      'first_name': _first.text.trim(),
      'last_name': _last.text.trim(),
      'email': widget.email,
      'password': widget.password,
      'phone': _phone.text.trim(),
      'city': _city.text.trim(),
      'address': _address.text.trim(),
    });
    if (!mounted) return;
    pushPage(
      context,
      OtpScreen(email: widget.email, password: widget.password),
      name: authRoute,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Form(
          key: _form,
          child: Column(children: [
            const AppLogo(size: 40),
            const SizedBox(height: 14),
            const Text('Complete Profile',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            const Text('Get started with us with your details',
                style: TextStyle(fontSize: 12, color: AppColors.textLight)),
            const SizedBox(height: 22),
            AppTextField(controller: _first, hint: 'First Name', validator: requiredField),
            const SizedBox(height: 12),
            AppTextField(controller: _last, hint: 'Last Name', validator: requiredField),
            const SizedBox(height: 12),
            AppTextField(
              controller: _phone,
              hint: 'Mobile',
              keyboardType: TextInputType.phone,
              validator: requiredField,
            ),
            const SizedBox(height: 12),
            AppTextField(controller: _city, hint: 'City', validator: requiredField),
            const SizedBox(height: 12),
            AppTextField(
              controller: _address,
              hint: 'Shipping Address',
              maxLines: 4,
              validator: requiredField,
            ),
            const SizedBox(height: 18),
            PrimaryButton(label: 'Complete', onPressed: _complete),
            const SizedBox(height: 24),
          ]),
        ),
      ),
    );
  }
}
