import 'package:crafty_bay/presentation/widgets/app_logo.dart';
import 'package:crafty_bay/presentation/widgets/net_image.dart';
import 'package:crafty_bay/presentation/widgets/option_selectors.dart';
import 'package:crafty_bay/presentation/widgets/otp_input.dart';
import 'package:crafty_bay/presentation/widgets/qty_stepper.dart';
import 'package:crafty_bay/presentation/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  group('QtyStepper', () {
    testWidgets('plus raises and minus lowers', (tester) async {
      int? got;
      await tester.pumpWidget(
          wrap(QtyStepper(qty: 2, onChanged: (v) => got = v)));
      expect(find.text('02'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.add));
      expect(got, 3);
      await tester.tap(find.byIcon(Icons.remove));
      expect(got, 1);
    });

    testWidgets('minus does nothing at the minimum', (tester) async {
      int? got;
      await tester.pumpWidget(
          wrap(QtyStepper(qty: 1, onChanged: (v) => got = v)));

      await tester.tap(find.byIcon(Icons.remove));

      expect(got, isNull);
    });
  });

  testWidgets('OtpInput joins the 4 boxes into one code', (tester) async {
    var code = '';
    await tester.pumpWidget(wrap(OtpInput(onChanged: (v) => code = v)));

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      await tester.enterText(fields.at(i), '${i + 1}');
    }

    expect(code, '1234');
  });

  group('ColorSelector / SizeSelector', () {
    testWidgets('color picker', (tester) async {
      String? picked;
      await tester.pumpWidget(wrap(ColorSelector(
        colors: const ['red', 'blue'],
        selected: 'red',
        onChanged: (v) => picked = v,
      )));
      expect(find.byIcon(Icons.check), findsOneWidget);

      final circles = find.descendant(
        of: find.byType(ColorSelector),
        matching: find.byType(GestureDetector),
      );
      expect(circles, findsNWidgets(2));
      await tester.tap(circles.last);
      expect(picked, 'blue');
    });

    testWidgets('size picker', (tester) async {
      String? picked;
      await tester.pumpWidget(wrap(SizeSelector(
        sizes: const ['M', 'XL'],
        selected: 'M',
        onChanged: (v) => picked = v,
      )));

      await tester.tap(find.text('XL'));
      expect(picked, 'XL');
    });
  });

  testWidgets('SectionHeader See All is tappable', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
        wrap(SectionHeader(title: 'Popular', onSeeAll: () => tapped = true)));

    expect(find.text('Popular'), findsOneWidget);
    await tester.tap(find.text('See All'));

    expect(tapped, isTrue);
  });

  testWidgets('NetImage shows an icon for an empty url', (tester) async {
    await tester.pumpWidget(wrap(const SizedBox(
      width: 50,
      height: 50,
      child: NetImage(url: ''),
    )));

    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
  });

  testWidgets('AppLogo shows the CraftyBay name', (tester) async {
    await tester.pumpWidget(wrap(const AppLogo()));

    final name = tester.widget<Text>(find.byType(Text));
    expect(name.textSpan!.toPlainText(), 'CraftyBay');
  });
}
