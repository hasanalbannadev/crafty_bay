import 'package:crafty_bay/presentation/screens/create_review_screen.dart';
import 'package:crafty_bay/presentation/screens/reviews_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

void main() {
  group('ReviewsScreen', () {
    const screen = ReviewsScreen(productId: 'p1');

    testWidgets('review list and count', (tester) async {
      await pumpScreen(tester, screen, TestEnv());

      expect(find.text('Great shoe'), findsOneWidget);
      expect(find.text('Okay'), findsOneWidget);
      expect(find.text('Reviews (2)'), findsOneWidget);
    });

    testWidgets('edit/delete only on your own review', (tester) async {
      final env = TestEnv()..auth.token = true; // user u1 owns review r1
      await pumpScreen(tester, screen, env);

      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('no edit/delete when signed out', (tester) async {
      await pumpScreen(tester, screen, TestEnv());

      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });

    testWidgets('delete removes it from the list', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, screen, env);

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(env.review.deleted, ['r1']);
      expect(find.text('Great shoe'), findsNothing);
      expect(find.text('Reviews (1)'), findsOneWidget);
    });

    testWidgets('plus opens Create Review when signed in', (tester) async {
      await pumpScreen(tester, screen, TestEnv()..auth.token = true);

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('Create Review'), findsOneWidget);
    });

    testWidgets('plus opens the login screen for a guest', (tester) async {
      await pumpScreen(tester, screen, TestEnv());

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Create Review'), findsNothing);
    });

    testWidgets('no stars on reviews, bottom nav present', (tester) async {
      await pumpScreen(tester, screen, TestEnv());

      expect(find.byIcon(Icons.star), findsNothing);
      expect(find.text('Wish'), findsOneWidget);
    });

    testWidgets('an empty list shows a message', (tester) async {
      final env = TestEnv();
      env.review.items.clear();
      await pumpScreen(tester, screen, env);

      expect(find.text('No reviews yet'), findsOneWidget);
    });
  });

  group('CreateReviewScreen', () {
    const screen = CreateReviewScreen(productId: 'p1');

    testWidgets('an empty review is not submitted', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, screen, env, push: true);

      await tester.tap(find.text('Submit'));
      await tester.pump();
      await tester.pump();

      expect(find.text('Write a review first'), findsOneWidget);
      expect(env.review.created, isEmpty);
    });

    testWidgets('submitting a written review sends it', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, screen, env, push: true);

      await tester.enterText(find.byType(TextFormField).at(2), 'Great');
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      expect(env.review.created, ['p1|Great']);
      expect(find.text('open'), findsOneWidget); // the screen closed and went back
    });
  });
}
