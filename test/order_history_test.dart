import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_3/models/order.dart';
import 'package:flutter_application_3/pages/order_history_page.dart';
import 'package:flutter_application_3/services/order_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final first = SimulationOrder(productName: 'Free Fire Indonesia', optionName: '5',
  priceLabel: 'USD 0.0561', createdAt: DateTime.utc(2026, 11, 29, 1));
final second = SimulationOrder(productName: 'Mobile Legends Indonesia', optionName: '85',
  priceLabel: 'USD 1.4806', createdAt: DateTime.utc(2026, 11, 29, 2));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Model riwayat dapat dikonversi ke dan dari JSON', () {
    final restored = SimulationOrder.fromJson(first.toJson());
    expect(restored.productName, first.productName);
    expect(restored.optionName, first.optionName);
    expect(restored.priceLabel, first.priceLabel);
    expect(restored.createdAt, first.createdAt);
    expect(first.toJson().keys, unorderedEquals([
      'productName', 'optionName', 'priceLabel', 'createdAt',
    ]));
  });

  test('Riwayat awal kosong', () async {
    expect(await OrderService().load(), isEmpty);
  });

  test('Dua simulasi tersimpan dan dibaca terbaru dahulu', () async {
    final service = OrderService();
    await service.save(first);
    await service.save(second);
    final orders = await OrderService().load();
    expect(orders.map((order) => order.productName), [second.productName, first.productName]);
  });

  testWidgets('Halaman menampilkan kondisi riwayat kosong', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OrderHistoryPage()));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada riwayat pemesanan.'), findsOneWidget);
  });

  testWidgets('Halaman menampilkan ringkasan simulasi tersimpan', (tester) async {
    SharedPreferences.setMockInitialValues({
      OrderService.storageKey: [jsonEncode(first.toJson())],
    });
    await tester.pumpWidget(const MaterialApp(home: OrderHistoryPage()));
    await tester.pumpAndSettle();
    expect(find.text(first.productName), findsOneWidget);
    expect(find.text('Nominal: 5'), findsOneWidget);
    expect(find.text(first.priceLabel), findsOneWidget);
    expect(find.text('Simulasi selesai'), findsOneWidget);
  });
}
