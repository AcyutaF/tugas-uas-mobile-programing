import 'package:flutter_application_3/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parsing game PlayPay', () {
    final product = Product.fromJson({'id': 1068, 'code': 'mlbb_id',
      'name': 'Mobile Legends Global · ID', 'kind': 'topup', 'base': 'B2',
      'image_url': 'https://playpay.uz/image/mobile-legends-global.webp'});
    expect(product.code, 'mlbb_id');
    expect(product.imageUrl, isNotNull);
    expect(product.base, 'B2');
  });
  test('gambar kosong diperbolehkan', () {
    final p = Product.fromJson({'id': 1, 'code': 'a', 'name': 'Game A'});
    expect(p.imageUrl, isNull);
  });
  test('kode kosong ditolak', () {
    expect(() => Product.fromJson({'id': 1, 'name': 'Game A', 'code': ''}), throwsFormatException);
  });
  test('harga dengan presisi empat desimal', () {
    final option = ProductOption.fromJson({'id': 18394, 'name': '5', 'amount': 0.1012});
    expect(option.priceLabel, 'USD 0.1012');
  });
  test('harga bulat dan harga negatif', () {
    expect(ProductOption.fromJson({'id': 1, 'name': 'A', 'amount': 5}).priceLabel, 'USD 5.00');
    expect(() => ProductOption.fromJson({'id': 1, 'name': 'A', 'amount': -1}), throwsFormatException);
  });
  test('persyaratan Mobile Legends dan Free Fire berbeda', () {
    final ml = OrderRequirements.fromJson({'fields': ['userid', 'serverid'], 'notes': 'ID'});
    final ff = OrderRequirements.fromJson({'fields': ['userid']});
    expect(ml.fields.map(OrderRequirements.labelFor), ['User ID', 'Server ID']);
    expect(ff.fields, ['userid']);
  });
  test('persyaratan tidak valid ditolak', () {
    expect(() => OrderRequirements.fromJson({'fields': null}), throwsFormatException);
  });
}
