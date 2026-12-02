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

/// "Enter OTP Code" পর্দা। OTP ঠিক হলে নিজে থেকে login করে Home এ নিয়ে যায়
/// (API তে OTP সবসময় static: 1234)
class OtpScreen extends ConsumerStatefulWidget {
  final String email;
  final String password;

  const OtpScreen({super.key, required this.email, required this.password});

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

  Future<void> _verify() async {
    if (_code.length != 4) throw const ApiException('৪ সংখ্যার OTP দিন');
    final auth = ref.read(authProvider.notifier);
    await auth.verifyOtp(widget.email, _code);
    await auth.login(widget.email, widget.password);
    if (mounted) finishAuth(context);
  }

  Future<void> _resend() async {
    try {
      await ref.read(authProvider.notifier).resendOtp(widget.email);
      if (!mounted) return;
      setState(_startTimer);
      showMessage(context, 'নতুন OTP পাঠানো হয়েছে');
    } catch (e) {
      if (mounted) showMessage(context, e, error: true);
    }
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
          PrimaryButton(label: 'Next', onPressed: _verify),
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
            onPressed: _left <= 0 ? _resend : null,
            child: const Text('Resend Code', style: TextStyle(fontSize: 12)),
          ),
        ]),
      ),
    );
  }
}
