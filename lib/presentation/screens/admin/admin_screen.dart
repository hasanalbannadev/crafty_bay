import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/ui_utils.dart';
import 'admin_list_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_resources_catalog.dart';
import 'admin_resources_product.dart';

/// Admin Panel: শুধু admin user এ Profile থেকে খোলে
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = <(String, IconData, Widget)>[
      ('Products', Icons.inventory_2_outlined, AdminListScreen(resource: productResource)),
      ('Brands', Icons.sell_outlined, AdminListScreen(resource: brandResource)),
      ('Categories', Icons.category_outlined, AdminListScreen(resource: categoryResource)),
      ('Slides', Icons.view_carousel_outlined, AdminListScreen(resource: slideResource)),
      ('Orders', Icons.receipt_long_outlined, const AdminOrdersScreen()),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel'), leading: const BackButton()),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final (title, icon, page) in items)
            ListTile(
              leading: Icon(icon, color: AppColors.primary),
              title: Text(title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => pushPage(context, page),
            ),
        ],
      ),
    );
  }
}
