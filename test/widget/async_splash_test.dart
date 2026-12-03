// ignore_for_file: prefer_const_constructors
import 'package:crafty_bay/core/network/api_exception.dart';
import 'package:crafty_bay/presentation/screens/splash_screen.dart';
import 'package:crafty_bay/presentation/widgets/async_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  group('AsyncView', () {
    testWidgets('a spinner while loading', (tester) async {
      await tester.pumpWidget(wrap(AsyncView<int>(
        value: const AsyncLoading(),
        builder: (d) => Text('v$d'),
      )));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('the builder runs with data', (tester) async {
      await tester.pumpWidget(wrap(AsyncView<int>(
        value: const AsyncData(5),
        builder: (d) => Text('v$d'),
      )));

      expect(find.text('v5'), findsOneWidget);
    });

    testWidgets('an error shows the message and retry', (tester) async {
      var retried = false;
      await tester.pumpWidget(wrap(AsyncView<int>(
        value: AsyncError(const ApiException('No network'), StackTrace.empty),
        builder: (d) => Text('v$d'),
        onRetry: () => retried = true,
      )));

      expect(find.text('No network'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      expect(retried, isTrue);
    });
  });

  testWidgets('SplashScreen shows an error and retry', (tester) async {
    var retried = false;
    await tester.pumpWidget(MaterialApp(
      home: SplashScreen(error: 'No connection', onRetry: () => retried = true),
    ));

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Version 1.0'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });
}
