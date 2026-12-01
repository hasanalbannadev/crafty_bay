import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/ui_utils.dart';
import '../../core/utils/validators.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/usecases/order_usecases.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../providers/repository_providers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/primary_button.dart';

Future<void> showCheckoutSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const CheckoutSheet(),
  );
}

/// Checkout: shipping address (profile থেকে আগে ভরা), payment method, তারপর Place Order
class CheckoutSheet extends ConsumerStatefulWidget {
  const CheckoutSheet({super.key});

  @override
  ConsumerState<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<CheckoutSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _address, _city, _postal, _phone;
  String _method = 'cod';

  @override
  void initState() {
    super.initState();
    final u = ref.read(authProvider).valueOrNull;
    _name = TextEditingController(text: u?.fullName ?? '');
    _address = TextEditingController(text: u?.address ?? '');
    _city = TextEditingController(text: u?.city ?? '');
    _postal = TextEditingController();
    _phone = TextEditingController(text: u?.phone ?? '');
  }

  @override
  void dispose() {
    for (final c in [_name, _address, _city, _postal, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _place() async {
    if (!_form.currentState!.validate()) return;

    final paymentUrl = await CreateOrderUseCase(ref.read(orderRepositoryProvider))(
      paymentMethod: _method,
      shipping: ShippingAddress(
        fullName: _name.text.trim(),
        address: _address.text.trim(),
        city: _city.text.trim(),
        postalCode: _postal.text.trim(),
        phone: _phone.text.trim(),
      ),
      redirectUrl: 'https://jsonplaceholder.typicode.com/posts',
    );

    ref.invalidate(cartProvider);
    ref.invalidate(ordersProvider);
    if (!mounted) return;
    showMessage(context, 'Order হয়ে গেছে');
    Navigator.of(context).pop();

    // SSL হলে payment page browser এ খুলি
    if (paymentUrl != null) {
      await launchUrl(Uri.parse(paymentUrl), mode: LaunchMode.externalApplication);
    }
  }

  Widget _chip(String value, String label) => ChoiceChip(
        label: Text(label),
        selected: _method == value,
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: _method == value ? Colors.white : AppColors.text,
          fontSize: 12,
        ),
        onSelected: (_) => setState(() => _method = value),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Shipping Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            AppTextField(controller: _name, hint: 'Full Name', validator: requiredField),
            const SizedBox(height: 10),
            AppTextField(controller: _address, hint: 'Address', validator: requiredField),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: AppTextField(controller: _city, hint: 'City', validator: requiredField),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppTextField(
                  controller: _postal,
                  hint: 'Postal Code',
                  keyboardType: TextInputType.number,
                  validator: requiredField,
                ),
              ),
            ]),
            const SizedBox(height: 10),
            AppTextField(
              controller: _phone,
              hint: 'Phone',
              keyboardType: TextInputType.phone,
              validator: requiredField,
            ),
            const SizedBox(height: 14),
            Row(children: [
              _chip('cod', 'Cash on Delivery'),
              const SizedBox(width: 10),
              _chip('ssl', 'Online Payment'),
            ]),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Place Order', onPressed: _place),
          ]),
        ),
      ),
    );
  }
}
