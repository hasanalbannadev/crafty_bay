import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/ui_utils.dart';
import '../providers/auth_provider.dart';
import '../screens/email_screen.dart';

/// Login এর পর্দাগুলোর (Email, Complete Profile, OTP) route নাম
const authRoute = 'auth';

/// Login না থাকলে login পর্দা খোলে। Login হলে true ফেরত দেয়।
/// শুধু checkout, wishlist, review, profile এর মতো জায়গায় ডাকা হয়।
Future<bool> ensureLoggedIn(BuildContext context) async {
  final container = ProviderScope.containerOf(context);
  if (container.read(authProvider).valueOrNull != null) return true;
  await pushPage(context, const EmailScreen(), name: authRoute);
  return container.read(authProvider).valueOrNull != null;
}

/// Login শেষ: login এর সব পর্দা বন্ধ করে আগের পর্দায় ফেরে
void finishAuth(BuildContext context) {
  Navigator.of(context).popUntil((r) => r.settings.name != authRoute);
}
