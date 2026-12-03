import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/ui_utils.dart';
import '../providers/auth_provider.dart';
import '../screens/email_screen.dart';

/// Route name of the sign in screens (Email, OTP, Complete Profile)
const authRoute = 'auth';

/// Opens the sign in screens when nobody is signed in. Returns true once signed in.
/// Only used for checkout, wishlist, reviews and the profile.
Future<bool> ensureLoggedIn(BuildContext context) async {
  final container = ProviderScope.containerOf(context);
  if (container.read(authProvider).valueOrNull != null) return true;
  await pushPage(context, const EmailScreen(), name: authRoute);
  return container.read(authProvider).valueOrNull != null;
}

/// Sign in finished: closes the sign in screens and returns to the previous screen
void finishAuth(BuildContext context) {
  Navigator.of(context).popUntil((r) => r.settings.name != authRoute);
}
