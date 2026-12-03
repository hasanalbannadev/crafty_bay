import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../core/utils/validators.dart';
import '../widgets/app_logo.dart';
import '../widgets/app_text_field.dart';
import '../widgets/login_guard.dart';
import '../widgets/primary_button.dart';
import 'otp_screen.dart';

/// "Welcome Back" screen: the user types an email and continues to the OTP screen.
class EmailScreen extends ConsumerStatefulWidget {
  const EmailScreen({super.key});

  @override
  ConsumerState<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends ConsumerState<EmailScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _next() {
    if (!_form.currentState!.validate()) return;
    pushPage(context, OtpScreen(email: _email.text.trim()), name: authRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Form(
          key: _form,
          child: Column(children: [
            const SizedBox(height: 60),
            const AppLogo(size: 52),
            const SizedBox(height: 26),
            const Text('Welcome Back',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('Please Enter Your Email Address',
                style: TextStyle(fontSize: 12, color: AppColors.textLight)),
            const SizedBox(height: 26),
            AppTextField(
              controller: _email,
              hint: 'Email Address',
              keyboardType: TextInputType.emailAddress,
              validator: emailField,
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Next', onPressed: _next),
          ]),
        ),
      ),
    );
  }
}
