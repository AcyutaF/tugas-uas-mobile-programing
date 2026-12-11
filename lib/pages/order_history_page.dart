import 'package:flutter/material.dart';

import '../models/order.dart';
import '../services/order_service.dart';
import '../theme/app_theme.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  final _service = OrderService();
  late Future<List<SimulationOrder>> _orders;

  @override
  void initState() {
    super.initState();
    _orders = _service.load();
  }

  void _retry() => setState(() => _orders = _service.load());

  String _formatDate(BuildContext context, DateTime date) {
    final local = date.toLocal();
    final locale = MaterialLocalizations.of(context);
    return '${locale.formatCompactDate(local)} ${locale.formatTimeOfDay(TimeOfDay.fromDateTime(local), alwaysUse24HourFormat: true)}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Riwayat Pemesanan')),
    body: SafeArea(child: FutureBuilder<List<SimulationOrder>>(
      future: _orders,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Gagal membaca riwayat.'),
            OutlinedButton(onPressed: _retry, child: const Text('Coba lagi')),
          ]));
        }
        final orders = snapshot.data ?? [];
        if (orders.isEmpty) {
          return const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.history, size: 52, color: AppColors.gold),
            SizedBox(height: 12),
            Text('Belum ada riwayat pemesanan.'),
          ]));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: orders.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Text('${orders.length} simulasi tersimpan secara lokal. Tidak ada transaksi sungguhan.',
                style: const TextStyle(color: AppColors.textMuted));
            }
            final order = orders[index - 1];
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(order.productName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('Nominal: ${order.optionName}'),
                Text(order.priceLabel, style: const TextStyle(color: AppColors.gold)),
                const SizedBox(height: 8),
                Text(_formatDate(context, order.createdAt), style: const TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 8),
                const Row(children: [
                  Icon(Icons.check_circle_outline, color: AppColors.gold, size: 18),
                  SizedBox(width: 6),
                  Text('Simulasi selesai', style: TextStyle(color: AppColors.gold)),
                ]),
              ]),
            );
          },
        );
      },
    )),
  );
}
