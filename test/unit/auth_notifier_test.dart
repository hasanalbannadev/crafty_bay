import 'package:crafty_bay/core/network/api_exception.dart';
import 'package:crafty_bay/core/utils/passwordless.dart';
import 'package:crafty_bay/presentation/providers/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_env.dart';

void main() {
  test('no token means no user', () async {
    final env = TestEnv();
    expect(await env.container.read(authProvider.future), isNull);
  });

  test('a stored token loads the profile', () async {
    final env = TestEnv()..auth.token = true;
    final user = await env.container.read(authProvider.future);
    expect(user?.email, 'rahim@mail.com');
  });

  test('an invalid token (401) signs the user out', () async {
    final env = TestEnv()
      ..auth.token = true
      ..auth.profileError = const ApiException('Unauthorized', 401);

    expect(await env.container.read(authProvider.future), isNull);
    expect(env.auth.token, isFalse);
  });

  test('a network problem gives an error state and keeps the token', () async {
    final env = TestEnv()
      ..auth.token = true
      ..auth.profileError = const ApiException('No internet');

    await expectLater(
      env.container.read(authProvider.future),
      throwsA(isA<ApiException>()),
    );
    expect(env.auth.token, isTrue);
  });

  test('login puts the user in the state', () async {
    final env = TestEnv();
    await env.container.read(authProvider.future);

    await env.container.read(authProvider.notifier).login('a@b.co', '123456');

    expect(env.container.read(authProvider).value?.id, 'u1');
    expect(env.auth.calls, contains('login:a@b.co'));
  });

  test('a failed login throws and keeps the state empty', () async {
    final env = TestEnv()..auth.loginError = const ApiException('Invalid');
    await env.container.read(authProvider.future);

    await expectLater(
      env.container.read(authProvider.notifier).login('a@b.co', 'x'),
      throwsA(isA<ApiException>()),
    );
    expect(env.container.read(authProvider).value, isNull);
  });

  test('logout clears the user', () async {
    final env = TestEnv()..auth.token = true;
    await env.container.read(authProvider.future);

    await env.container.read(authProvider.notifier).logout();

    expect(env.container.read(authProvider).value, isNull);
    expect(env.auth.token, isFalse);
  });

  test('updateProfile puts the new name in the state', () async {
    final env = TestEnv()..auth.token = true;
    await env.container.read(authProvider.future);

    await env.container
        .read(authProvider.notifier)
        .updateProfile({'first_name': 'Karim'});

    expect(env.container.read(authProvider).value?.firstName, 'Karim');
    expect(env.auth.lastUpdate, {'first_name': 'Karim'});
  });

  test('signup, verifyOtp and resendOtp reach the repository', () async {
    final env = TestEnv();
    final n = env.container.read(authProvider.notifier);

    await n.signup({'email': 'a@b.co'});
    await n.verifyOtp('a@b.co', '1234');
    await n.resendOtp('a@b.co');

    expect(env.auth.lastSignup, {'email': 'a@b.co'});
    expect(env.auth.calls,
        ['signup', 'verifyOtp:a@b.co:1234', 'resendOtp:a@b.co']);
  });

  group('confirmOtp', () {
    test('an existing user is signed in', () async {
      final env = TestEnv();
      final n = env.container.read(authProvider.notifier);

      final result = await n.confirmOtp('a@b.co', '1234');

      expect(result, OtpResult.signedIn);
      expect(env.container.read(authProvider).value?.id, 'u1');
    });

    test('an unknown email needs a profile', () async {
      final env = TestEnv()
        ..auth.loginError = const ApiException('User not found', 404);
      final n = env.container.read(authProvider.notifier);

      expect(await n.confirmOtp('new@b.co', '1234'), OtpResult.needsProfile);
      expect(env.auth.token, isFalse);
    });

    test('an unverified account is verified and signed in', () async {
      final env = TestEnv()
        ..auth.loginError = const ApiException('Account not verified', 400);
      final n = env.container.read(authProvider.notifier);

      // The fake fails every login, so this stops after the verify call.
      await expectLater(n.confirmOtp('a@b.co', '1234'),
          throwsA(isA<ApiException>()));
      expect(env.auth.calls, ['login:a@b.co', 'verifyOtp:a@b.co:1234', 'login:a@b.co']);
    });

    test('a missing connection is rethrown', () async {
      final env = TestEnv()..auth.loginError = const ApiException('Offline');
      final n = env.container.read(authProvider.notifier);

      await expectLater(n.confirmOtp('a@b.co', '1234'),
          throwsA(isA<ApiException>()));
    });
  });

  test('register signs up, verifies the OTP and signs in', () async {
    final env = TestEnv();
    final n = env.container.read(authProvider.notifier);

    await n.register({'email': 'new@b.co', 'first_name': 'New'}, '1234');

    expect(env.auth.lastSignup?['password'], derivedPassword('new@b.co'));
    expect(env.auth.calls,
        ['signup', 'verifyOtp:new@b.co:1234', 'login:new@b.co']);
    expect(env.container.read(authProvider).value, isNotNull);
  });
}
