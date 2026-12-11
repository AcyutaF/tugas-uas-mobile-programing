import 'package:flutter/material.dart';
import 'package:flutter_application_3/models/product.dart';
import 'package:flutter_application_3/pages/order_page.dart';
import 'package:flutter_application_3/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_3/services/order_service.dart';

const product = Product(id: 1068, code: 'mlbb_id', name: 'Mobile Legends Global · ID',
  type: 'topup', imageUrl: null, base: 'B2');
const option = ProductOption(id: 18394, name: '5', amount: 0.1012);
const submit = Key('confirm-simulation');
const finish = Key('finish-simulation');
const userId = ValueKey('order-field-userid');
const serverId = ValueKey('order-field-serverid');

Future<void> openForm(WidgetTester tester, List<String> fields) async {
  SharedPreferences.setMockInitialValues({});
  await tester.binding.setSurfaceSize(const Size(800, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: Builder(builder: (context) => Center(child: FilledButton(
      onPressed: () async {
        final result = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => OrderPage(
          product: product, option: option,
          requirements: OrderRequirements(fields: fields, notes: ''),
        )));
        if (context.mounted && result == true) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Simulasi berhasil')));
        }
      }, child: const Text('Buka form'),
    )))),
  ));
  await tester.tap(find.text('Buka form'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Mobile Legends menampilkan dua field dinamis', (tester) async {
    await openForm(tester, ['userid', 'serverid']);
    expect(find.byKey(userId), findsOneWidget);
    expect(find.byKey(serverId), findsOneWidget);
    expect(find.text('USD 0.1012'), findsOneWidget);
  });

  testWidgets('Free Fire hanya menampilkan User ID', (tester) async {
    await openForm(tester, ['userid']);
    expect(find.byKey(userId), findsOneWidget);
    expect(find.byKey(serverId), findsNothing);
  });

  testWidgets('Field kosong atau hanya spasi ditolak', (tester) async {
    await openForm(tester, ['userid', 'serverid']);
    await tester.enterText(find.byKey(userId), '   ');
    await tester.ensureVisible(find.byKey(submit));
    await tester.tap(find.byKey(submit));
    await tester.pumpAndSettle();
    expect(find.text('User ID wajib diisi.'), findsOneWidget);
    expect(find.text('Server ID wajib diisi.'), findsOneWidget);
    expect(find.byKey(finish), findsNothing);
  });

  testWidgets('Konfirmasi dapat dibatalkan, lalu diselesaikan', (tester) async {
    await openForm(tester, ['userid', 'serverid']);
    await tester.enterText(find.byKey(userId), '123456789');
    await tester.enterText(find.byKey(serverId), '1234');
    await tester.ensureVisible(find.byKey(submit));
    await tester.tap(find.byKey(submit));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.byKey(userId), findsOneWidget);
    await tester.ensureVisible(find.byKey(submit));
    await tester.tap(find.byKey(submit));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(finish));
    await tester.pumpAndSettle();
    expect(find.text('Buka form'), findsOneWidget);
    expect(find.text('Simulasi berhasil'), findsOneWidget);
    final orders = await OrderService().load();
    expect(orders.single.productName, product.name);
  });

  testWidgets('Produk tanpa field tambahan dapat dikonfirmasi', (tester) async {
    await openForm(tester, []);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text('Tidak ada isian tambahan.'), findsOneWidget);
    await tester.ensureVisible(find.byKey(submit));
    await tester.tap(find.byKey(submit));
    await tester.pumpAndSettle();
    expect(find.byKey(finish), findsOneWidget);
  });
}
