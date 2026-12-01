import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/api_client.dart';
import '../storage/token_storage.dart';

/// main.dart এ আসল value দিয়ে override করা হয়
final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('main.dart এ override করতে হবে'),
);

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => TokenStorage(ref.watch(sharedPrefsProvider)),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(tokenStorageProvider)),
);
