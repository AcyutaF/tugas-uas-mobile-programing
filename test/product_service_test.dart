import 'dart:convert';
import 'package:flutter_application_3/services/product_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response jsonResponse(Map<String, dynamic> data) => http.Response(
  jsonEncode(data), 200, headers: {'content-type': 'application/json; charset=utf-8'});

void main() {
  test('katalog top-up disaring dan kode duplikat dilewati', () async {
    final service = ProductService(client: MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.toString(), '${ProductService.baseUrl}/games');
      return jsonResponse({'success': true, 'games': [
        {'id': 1, 'code': 'mlbb_id', 'name': 'Mobile Legends', 'kind': 'topup'},
        {'id': 2, 'code': 'mlbb_id', 'name': 'Mobile Legends', 'kind': 'topup'},
        {'id': 3, 'code': 'steam', 'name': 'Steam', 'kind': 'steamgift'},
        {'id': 4, 'code': 'bad', 'kind': 'topup'},
      ]});
    }));
    addTearDown(service.dispose);
    final products = await service.fetchProducts();
    expect(products.length, 1);
    expect(products.single.code, 'mlbb_id');
  });
  test('detail mengambil harga lalu persyaratan dengan metode yang benar', () async {
    final requests = <http.Request>[];
    final service = ProductService(client: MockClient((request) async {
      requests.add(request);
      if (request.method == 'GET') {
        return jsonResponse({'success': true, 'game': {'code': 'mlbb_id', 'base': 'B2'},
          'catalogues': [{'id': 18394, 'name': '5', 'amount': 0.1012}]});
      }
      return jsonResponse({'success': true, 'info': {'fields': ['userid', 'serverid'], 'notes': 'ID'}});
    }));
    addTearDown(service.dispose);
    final detail = await service.fetchDetail('mlbb_id');
    expect(requests.length, 2);
    expect(requests[0].url.path, '/api/v1/games/mlbb_id/catalogue');
    expect(requests[1].method, 'POST');
    expect(requests[1].url.path, '/api/v1/games/fields');
    expect(jsonDecode(requests[1].body), {'game': 'mlbb_id'});
    expect(detail.options.single.amount, 0.1012);
    expect(detail.requirements.fields, ['userid', 'serverid']);
  });
  test('katalog kosong', () async {
    final service = ProductService(client: MockClient((_) async => jsonResponse({'success': true, 'games': []})));
    addTearDown(service.dispose);
    expect(await service.fetchProducts(), isEmpty);
  });
  test('HTTP 429 ditangani', () async {
    final service = ProductService(client: MockClient((_) async => http.Response('', 429)));
    addTearDown(service.dispose);
    await expectLater(service.fetchProducts(), throwsA(isA<ProductServiceException>()));
  });
  test('HTTP 500 ditangani', () async {
    final service = ProductService(client: MockClient((_) async => http.Response('', 500)));
    addTearDown(service.dispose);
    await expectLater(service.fetchProducts(), throwsA(isA<ProductServiceException>()));
  });
  test('JSON tidak valid ditangani', () async {
    final service = ProductService(client: MockClient((_) async => http.Response('invalid', 200)));
    addTearDown(service.dispose);
    await expectLater(service.fetchProducts(), throwsA(isA<ProductServiceException>()));
  });
  test('success false ditangani', () async {
    final service = ProductService(client: MockClient((_) async => jsonResponse({'success': false})));
    addTearDown(service.dispose);
    await expectLater(service.fetchProducts(), throwsA(isA<ProductServiceException>()));
  });
  test('kegagalan jaringan ditangani', () async {
    final service = ProductService(client: MockClient((_) async => throw http.ClientException('offline')));
    addTearDown(service.dispose);
    await expectLater(service.fetchProducts(), throwsA(isA<ProductServiceException>()));
  });
}
