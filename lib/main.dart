import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/di/core_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      // SharedPreferences একবারই তৈরি হয়, তারপর পুরো app এ provider দিয়ে পাওয়া যায়
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const CraftyBayApp(),
    ),
  );
}
