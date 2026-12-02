import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/ui_utils.dart';
import '../../core/utils/validators.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_logo.dart';
import '../widgets/app_text_field.dart';
import '../widgets/login_guard.dart';
import '../widgets/primary_button.dart';
import 'complete_profile_screen.dart';
import 'otp_screen.dart';

/// "Welcome Back" পর্দা। API তে login এর জন্য password লাগে, তাই email এর নিচে password ঘর আছে
class EmailScreen extends ConsumerStatefulWidget {
  const EmailScreen({super.key});

  @override
  ConsumerState<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends ConsumerState<EmailScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    final email = _email.text.trim();
    try {
      await ref.read(authProvider.notifier).login(email, _password.text);
      if (mounted) finishAuth(context);
    } on ApiException catch (e) {
      // Email verify করা না থাকলে OTP পর্দায় পাঠাই
      if (e.message.toLowerCase().contains('verif') && mounted) {
        pushPage(context, OtpScreen(email: email, password: _password.text),
            name: authRoute);
        return;
      }
      rethrow;
    }
  }

  void _createAccount() {
    if (!_form.currentState!.validate()) return;
    if (_password.text.length < 6) {
      showMessage(context, 'Password কমপক্ষে ৬ অক্ষরের দিন', error: true);
      return;
    }
    pushPage(
      context,
      CompleteProfileScreen(email: _email.text.trim(), password: _password.text),
      name: authRoute,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _form,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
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
                const SizedBox(height: 12),
                AppTextField(
                  controller: _password,
                  hint: 'Password',
                  obscure: true,
                  validator: requiredField,
                ),
                const SizedBox(height: 18),
                PrimaryButton(label: 'Next', onPressed: _login),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _createAccount,
                  child: const Text('নতুন? Create Account',
                      style: TextStyle(color: AppColors.primary, fontSize: 13)),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
