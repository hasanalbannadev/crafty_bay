import 'package:crafty_bay/data/models/slide_model.dart';
import 'package:crafty_bay/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

void main() {
  group('HomeScreen', () {
    testWidgets('shows categories and the Popular/Special/New sections', (tester) async {
      final env = TestEnv();
      await pumpScreen(tester, const HomeScreen(), env);

      expect(find.text('All Categories'), findsOneWidget);
      for (final name in ['Electronics', 'Food', 'Fashion', 'Furniture']) {
        expect(find.text(name), findsOneWidget);
      }
      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('Special'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
      expect(find.text('Shoe p1'), findsWidgets);
    });

    testWidgets('a category opens its products', (tester) async {
      final env = TestEnv();
      env.product.items = [
        product(id: 'p1', categories: ['c1']),
        product(id: 'p2', title: 'Rice', categories: ['c2']),
      ];
      await pumpScreen(tester, const HomeScreen(), env);

      await tester.tap(find.text('Electronics'));
      await tester.pumpAndSettle();

      expect(env.product.lastFilters['category'], 'c1');
      final bar = find.byType(AppBar);
      expect(find.descendant(of: bar, matching: find.text('Electronics')),
          findsOneWidget);
      expect(find.text('Shoe p1'), findsOneWidget);
      expect(find.text('Rice'), findsNothing);
    });

    testWidgets('See All on Popular opens the list screen', (tester) async {
      final env = TestEnv();
      env.product.items = [product(id: 'p1', tags: ['popular'])];
      await pumpScreen(tester, const HomeScreen(), env);

      await tester.tap(find.text('See All').at(1)); // 0 = All Categories
      await tester.pumpAndSettle();

      expect(
        find.descendant(
            of: find.byType(AppBar), matching: find.text('Popular')),
        findsOneWidget,
      );
    });

    testWidgets('the banner shows the slide text and Buy Now opens the product', (tester) async {
      final env = TestEnv();
      env.catalog.slides = [
        SlideModel.fromJson({
          '_id': 's1',
          'photo_url': '',
          'description': 'Happy New Year Deal',
          'product': 'p1',
        }),
      ];
      await pumpScreen(tester, const HomeScreen(), env);

      expect(find.text('Happy New Year Deal'), findsOneWidget);
      await tester.tap(find.text('Buy Now'));
      await tester.pumpAndSettle();

      expect(find.text('Product Details'), findsOneWidget);
    });

    testWidgets('typing in Search and submitting filters', (tester) async {
      final env = TestEnv();
      env.product.items = [
        product(id: 'p1'),
        product(id: 'p3', title: 'Watch'),
      ];
      await pumpScreen(tester, const HomeScreen(), env);

      await tester.enterText(find.byType(TextField), 'watch');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();

      expect(find.text('Watch'), findsOneWidget);
      expect(find.text('Shoe p1'), findsNothing);
    });

    testWidgets('Home does not break without categories', (tester) async {
      final env = TestEnv();
      env.catalog.categories = [];
      await pumpScreen(tester, const HomeScreen(), env);

      expect(find.text('Electronics'), findsNothing);
    });

    testWidgets('the profile icon opens the login screen for a guest', (tester) async {
      await pumpScreen(tester, const HomeScreen(), TestEnv());

      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
    });

    testWidgets('the profile icon opens Profile when signed in', (tester) async {
      await pumpScreen(tester, const HomeScreen(), TestEnv()..auth.token = true);

      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();

      expect(find.text('Update Profile'), findsOneWidget);
    });
  });
}
