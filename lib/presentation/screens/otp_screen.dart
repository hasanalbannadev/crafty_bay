import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/ui_utils.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_logo.dart';
import '../widgets/login_guard.dart';
import '../widgets/otp_input.dart';
import '../widgets/primary_button.dart';
import 'complete_profile_screen.dart';

/// "Enter OTP Code" screen. The API uses a static OTP (1234).
/// Existing users are signed in; new users continue to Complete Profile.
class OtpScreen extends ConsumerStatefulWidget {
  final String email;

  const OtpScreen({super.key, required this.email});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  String _code = '';
  int _left = 120;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _left = 120;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  Future<void> _next() async {
    if (_code.length != 4) throw const ApiException('Enter the 4 digit OTP');
    final result =
        await ref.read(authProvider.notifier).confirmOtp(widget.email, _code);
    if (!mounted) return;
    if (result == OtpResult.signedIn) {
      finishAuth(context);
    } else {
      pushPage(
        context,
        CompleteProfileScreen(email: widget.email, otp: _code),
        name: authRoute,
      );
    }
  }

  Future<void> _resend() async {
    try {
      await ref.read(authProvider.notifier).resendOtp(widget.email);
    } on ApiException catch (e) {
      // A new email is not registered yet, so the server may refuse; only a
      // missing connection is worth telling the user about.
      if (e.statusCode == null && mounted) showMessage(context, e, error: true);
    }
    if (!mounted) return;
    setState(_startTimer);
    showMessage(context, 'A new OTP has been sent');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const BackButton()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(children: [
          const SizedBox(height: 40),
          const AppLogo(size: 40),
          const SizedBox(height: 22),
          const Text('Enter OTP Code',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('A 4 Digit OTP Code has been Sent',
              style: TextStyle(fontSize: 12, color: AppColors.textLight)),
          const SizedBox(height: 26),
          OtpInput(onChanged: (v) => _code = v),
          const SizedBox(height: 26),
          PrimaryButton(label: 'Next', onPressed: _next),
          const SizedBox(height: 28),
          Text.rich(
            TextSpan(text: 'This code will expire in ', children: [
              TextSpan(
                text: '${_left < 0 ? 0 : _left}s',
                style: const TextStyle(color: AppColors.primary),
              ),
            ]),
            style: const TextStyle(fontSize: 12, color: AppColors.textLight),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _resend,
            child: const Text('Resend Code', style: TextStyle(fontSize: 12)),
          ),
        ]),
      ),
    );
  }
}
