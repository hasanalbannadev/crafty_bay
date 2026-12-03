import 'package:crafty_bay/data/models/order_model.dart';
import 'package:crafty_bay/presentation/screens/orders_screen.dart';
import 'package:crafty_bay/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';
import '../helpers/test_env.dart';

void main() {
  group('ProfileScreen', () {
    testWidgets('the user details are prefilled', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, const ProfileScreen(), env);

      expect(find.text('Rahim'), findsOneWidget);
      expect(find.text('Uddin'), findsOneWidget);
      expect(find.text('rahim@mail.com'), findsOneWidget);
    });

    testWidgets('Update Profile saves a changed name', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, const ProfileScreen(), env);

      await tester.enterText(find.byType(TextFormField).at(0), 'Karim');
      await tester.tap(find.text('Update Profile'));
      await tester.pumpAndSettle();

      expect(env.auth.lastUpdate?['first_name'], 'Karim');
      expect(find.text('Profile updated'), findsOneWidget);
    });

    testWidgets('an empty name is not saved', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, const ProfileScreen(), env);

      await tester.enterText(find.byType(TextFormField).at(0), '');
      await tester.tap(find.text('Update Profile'));
      await tester.pumpAndSettle();

      expect(env.auth.lastUpdate, isNull);
    });

    testWidgets('Logout clears the token', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, const ProfileScreen(), env, push: true);

      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(env.auth.calls, ['logout']);
      expect(env.auth.token, isFalse);
    });

    testWidgets('My Orders opens the order list', (tester) async {
      final env = TestEnv()..auth.token = true;
      await pumpScreen(tester, const ProfileScreen(), env);

      await tester.tap(find.text('My Orders'));
      await tester.pumpAndSettle();

      expect(find.text('You have no orders yet'), findsOneWidget);
    });
  });

  group('OrdersScreen', () {
    TestEnv withOrders() {
      final env = TestEnv()..auth.token = true;
      env.order.orders = [
        OrderModel.fromJson(orderJson('order_000001', 'pending')),
        OrderModel.fromJson(orderJson('order_000002', 'delivered')),
      ];
      return env;
    }

    testWidgets('order list and status', (tester) async {
      await pumpScreen(tester, const OrdersScreen(), withOrders());

      expect(find.text('Order #000001'), findsOneWidget);
      expect(find.text('PENDING'), findsOneWidget);
      expect(find.text('DELIVERED'), findsOneWidget);
    });

    testWidgets('Cancel only on pending orders', (tester) async {
      await pumpScreen(tester, const OrdersScreen(), withOrders());

      expect(find.text('Cancel'), findsOneWidget);
    });

    testWidgets('Cancel cancels the order', (tester) async {
      final env = withOrders();
      await pumpScreen(tester, const OrdersScreen(), env);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(env.order.cancelled, ['order_000001']);
      expect(find.text('Cancel'), findsNothing);
      expect(find.text('CANCELED'), findsOneWidget);
    });

    testWidgets('tapping an order shows its details', (tester) async {
      await pumpScreen(tester, const OrdersScreen(), withOrders());

      await tester.tap(find.text('Order #000001'));
      await tester.pumpAndSettle();

      expect(find.text('Order Details'), findsOneWidget);
      expect(find.textContaining('Mirpur, Dhaka 1216'), findsOneWidget);
      expect(find.text('Shoe p1 × 2'), findsOneWidget);
    });
  });
}
