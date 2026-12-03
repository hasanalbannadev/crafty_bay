import 'dart:async';

import 'package:crafty_bay/core/network/api_exception.dart';
import 'package:crafty_bay/presentation/widgets/primary_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  group('PrimaryButton', () {
    testWidgets('a tap runs onPressed', (tester) async {
      var taps = 0;
      await tester.pumpWidget(wrap(PrimaryButton(
        label: 'Go',
        onPressed: () {
          taps++;
        },
      )));

      await tester.tap(find.text('Go'));
      await tester.pump();

      expect(taps, 1);
    });

    testWidgets('the button is disabled when onPressed is null', (tester) async {
      await tester.pumpWidget(wrap(const PrimaryButton(label: 'Go')));

      final btn = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(btn.onPressed, isNull);
    });

    testWidgets('a spinner while the async work runs, then the label again', (tester) async {
      final done = Completer<void>();
      await tester.pumpWidget(
          wrap(PrimaryButton(label: 'Go', onPressed: () => done.future)));

      await tester.tap(find.text('Go'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Go'), findsNothing);

      done.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Go'), findsOneWidget);
    });

    testWidgets('an exception shows its message in a snackbar', (tester) async {
      await tester.pumpWidget(wrap(PrimaryButton(
        label: 'Go',
        onPressed: () async => throw const ApiException('Something went wrong'),
      )));

      await tester.tap(find.text('Go'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Go'), findsOneWidget); // the spinner is gone
    });
  });
}
