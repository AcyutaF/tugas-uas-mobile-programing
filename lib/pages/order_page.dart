import 'package:flutter/material.dart';

import '../models/product.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../theme/app_theme.dart';

/// Simulasi lokal. Data yang diisi tidak dikirim ke penyedia API.
class OrderPage extends StatefulWidget {
  const OrderPage({super.key, required this.product, required this.option,
    required this.requirements});

  final Product product;
  final ProductOption option;
  final OrderRequirements requirements;

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  bool _confirming = false;

  @override
  void initState() {
    super.initState();
    _controllers = {
      for (final field in widget.requirements.fields)
        field: TextEditingController(),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_confirming || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _confirming = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Simulasi'),
        content: SingleChildScrollView(child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(widget.option.name),
            Text(widget.option.priceLabel, style: const TextStyle(color: AppColors.gold)),
            const SizedBox(height: 12),
            for (final entry in _controllers.entries)
              Text('${OrderRequirements.labelFor(entry.key)}: ${entry.value.text.trim()}'),
            const SizedBox(height: 12),
            const Text('Tidak ada transaksi, pembayaran, atau pengiriman data akun ke PlayPay.'),
          ],
        )),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          FilledButton(key: const Key('finish-simulation'),
            onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Selesaikan')),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed == true) {
      try {
        await OrderService().save(SimulationOrder(
          productName: widget.product.name,
          optionName: widget.option.name,
          priceLabel: widget.option.priceLabel,
          createdAt: DateTime.now().toUtc(),
        ));
        if (!mounted) return;
        Navigator.pop(context, true);
      } catch (_) {
        if (!mounted) return;
        setState(() => _confirming = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Gagal menyimpan riwayat. Silakan coba lagi.'),
        ));
      }
    } else {
      setState(() => _confirming = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simulasi Pemesanan')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Ringkasan Produk', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(widget.product.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('Nominal: ${widget.option.name}'),
                  Text(widget.option.priceLabel, style: const TextStyle(color: AppColors.gold)),
                ]),
              ),
              const SizedBox(height: 24),
              const Text('Data Pemesanan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Gunakan data contoh untuk pengujian, bukan data akun pribadi.',
                style: TextStyle(color: AppColors.textMuted)),
              if (_controllers.isEmpty)
                const Padding(padding: EdgeInsets.only(top: 12), child: Text('Tidak ada isian tambahan.')),
              for (final entry in _controllers.entries) ...[
                const SizedBox(height: 16),
                TextFormField(
                  key: ValueKey('order-field-${entry.key}'),
                  controller: entry.value,
                  enabled: !_confirming,
                  decoration: InputDecoration(
                    labelText: '${OrderRequirements.labelFor(entry.key)} *',
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: AppColors.surface,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                    ? '${OrderRequirements.labelFor(entry.key)} wajib diisi.' : null,
                ),
              ],
              if (widget.requirements.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Catatan API: ${widget.requirements.notes}', style: const TextStyle(color: AppColors.textMuted)),
              ],
              const SizedBox(height: 24),
              const Text('Pemesanan hanya simulasi akademik. Tidak ada pembayaran atau top-up sungguhan.',
                style: TextStyle(color: AppColors.gold)),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('confirm-simulation'),
                onPressed: _confirming ? null : _confirm,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Konfirmasi Simulasi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
