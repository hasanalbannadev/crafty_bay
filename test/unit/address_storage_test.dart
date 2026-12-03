import 'package:crafty_bay/core/storage/address_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<AddressStorage> storage() async {
    SharedPreferences.setMockInitialValues({});
    return AddressStorage(await SharedPreferences.getInstance());
  }

  test('starts empty', () async {
    expect((await storage()).address, '');
  });

  test('save and read the address', () async {
    final s = await storage();
    await s.save('Mirpur, Dhaka');
    expect(s.address, 'Mirpur, Dhaka');
  });

  test('clear removes the address', () async {
    final s = await storage();
    await s.save('Mirpur');
    await s.clear();
    expect(s.address, '');
  });
}
