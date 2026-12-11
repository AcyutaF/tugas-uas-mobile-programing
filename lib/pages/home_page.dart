import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/product_service.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import 'product_detail_page.dart';
import 'order_history_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = ProductService();
  final _searchController = TextEditingController();
  late Future<List<Product>> _products;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _products = _service.fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _service.dispose();
    super.dispose();
  }

  void _retry() => setState(() => _products = _service.fetchProducts());

  Future<void> _refresh() async {
    final future = _service.fetchProducts();
    setState(() => _products = future);
    try {
      await future;
    } catch (_) {
      // FutureBuilder menampilkan pesan kesalahan.
    }
  }

  void _openDetail(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProductDetailPage(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FaaStore'), actions: [
        IconButton(
          tooltip: 'Riwayat Pemesanan',
          icon: const Icon(Icons.history),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const OrderHistoryPage(),
          )),
        ),
      ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v.trim()),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari produk...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty ? null : IconButton(
                icon: const Icon(Icons.close), onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                }),
              filled: true, fillColor: AppColors.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.gold)),
            ),
          ),
        ),
        Expanded(child: FutureBuilder<List<Product>>(
          future: _products,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _MessageView(icon: Icons.cloud_off_rounded, title: 'Gagal memuat data',
                message: '${snapshot.error}', actionLabel: 'Coba lagi', onAction: _retry);
            }
            final all = snapshot.data ?? [];
            if (all.isEmpty) {
              return _MessageView(icon: Icons.inventory_2_outlined, title: 'Belum ada produk',
                message: 'API tidak mengembalikan produk top-up.', actionLabel: 'Muat ulang', onAction: _retry);
            }
            final items = all.where((p) => p.name.toLowerCase().contains(_query.toLowerCase())).toList();
            if (items.isEmpty) {
              return _MessageView(icon: Icons.search_off_rounded, title: 'Produk tidak ditemukan',
                message: 'Tidak ada produk bernama "$_query".');
            }
            return RefreshIndicator(
              onRefresh: _refresh, color: AppColors.gold,
              child: CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
                SliverToBoxAdapter(child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text('Menampilkan ${items.length} dari ${all.length} produk top-up',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 12)))),
                SliverPadding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220, mainAxisExtent: 260, crossAxisSpacing: 12, mainAxisSpacing: 12),
                    delegate: SliverChildBuilderDelegate((context, i) => ProductCard(
                      product: items[i], onTap: () => _openDetail(items[i])), childCount: items.length),
                  )),
              ]),
            );
          },
        )),
      ]),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.gold),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
