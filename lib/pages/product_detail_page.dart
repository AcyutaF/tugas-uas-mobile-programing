import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import 'order_page.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.product});
  final Product product;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final _service = ProductService();
  late Future<ProductDetail> _detail;
  ProductOption? _selected;

  @override
  void initState() {
    super.initState();
    _detail = _service.fetchDetail(widget.product.code);
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  void _retry() => setState(() {
    _selected = null;
    _detail = _service.fetchDetail(widget.product.code);
  });

  Future<void> _openOrder(ProductOption option, OrderRequirements requirements) async {
    final completed = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => OrderPage(product: widget.product, option: option, requirements: requirements),
    ));
    if (!mounted || completed != true) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Simulasi pemesanan berhasil. Tidak ada transaksi sungguhan.'),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Produk')),
      body: FutureBuilder<ProductDetail>(future: _detail, builder: (context, snapshot) {
        final detail = snapshot.connectionState == ConnectionState.done && !snapshot.hasError
          ? snapshot.data : null;
        return Column(children: [
          Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [
          Container(height: 200, padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppColors.surfaceHigh, borderRadius: BorderRadius.circular(16)),
            child: ProductImage(url: product.imageUrl)),
          const SizedBox(height: 16),
          Text(product.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text('Kode: ${product.code}', style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 20),
          if (snapshot.connectionState == ConnectionState.waiting) ...[
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 12),
            const Center(child: Text('Memuat harga dan persyaratan...')),
          ] else if (snapshot.hasError) ...[
            const Text('Gagal memuat detail produk', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('${snapshot.error}'),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _retry, child: const Text('Coba lagi')),
          ] else if (snapshot.hasData) ..._buildDetails(snapshot.data!),
          const SizedBox(height: 16),
          const Text('FaaStore adalah proyek akademik. Tidak ada transaksi atau pembayaran sungguhan.',
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
          ])),
          if (detail != null && detail.options.isNotEmpty)
            SafeArea(top: false, child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(width: double.infinity, child: FilledButton.icon(
                onPressed: _selected == null ? null : () => _openOrder(_selected!, detail.requirements),
                icon: const Icon(Icons.shopping_cart_outlined),
                label: const Text('Lanjut Simulasi Pemesanan'),
              )),
            )),
        ]);
      }),
    );
  }

  List<Widget> _buildDetails(ProductDetail detail) {
    final selected = _selected;
    return [
      if (detail.base.isNotEmpty) Text('Sumber katalog: ${detail.base}', style: const TextStyle(color: AppColors.textMuted)),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Data yang dibutuhkan', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (detail.requirements.fields.isEmpty) const Text('Tidak ada isian tambahan.'),
          for (final field in detail.requirements.fields) Text('• ${OrderRequirements.labelFor(field)}'),
          if (detail.requirements.notes.isNotEmpty) ...[
            const SizedBox(height: 8), Text(detail.requirements.notes, style: const TextStyle(color: AppColors.textMuted)),
          ],
        ])),
      const SizedBox(height: 12),
      const Text('Pilih nominal', style: TextStyle(color: AppColors.gold, fontSize: 16, fontWeight: FontWeight.bold)),
      if (detail.options.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Nominal belum tersedia.')),
      for (final option in detail.options)
        Card(
          color: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(
            color: selected?.id == option.id ? AppColors.gold : AppColors.surfaceHigh)),
          child: ListTile(
            title: Text(option.name),
            subtitle: Text(option.priceLabel, style: const TextStyle(color: AppColors.gold)),
            trailing: Icon(selected?.id == option.id ? Icons.check_circle : Icons.circle_outlined,
              color: selected?.id == option.id ? AppColors.gold : AppColors.textMuted),
            onTap: () => setState(() => _selected = option),
          ),
        ),
    ];
  }
}
