import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ProductServiceException implements Exception {
  final String message;
  const ProductServiceException(this.message);
  @override
  String toString() => message;
}

class ProductService {
  ProductService({http.Client? client}) : _client = client ?? http.Client();

  static const baseUrl = 'https://playpay.uz/api/v1';
  static const _timeout = Duration(seconds: 20);
  final http.Client _client;

  /// API mengembalikan katalog sekaligus. Filter hanya jenis top-up.
  Future<List<Product>> fetchProducts() async {
    final json = await _request('/games');
    final raw = json['games'];
    if (raw is! List) {
      throw const ProductServiceException('Field games bukan daftar.');
    }
    final products = <Product>[];
    final codes = <String>{};
    for (final item in raw) {
      if (item is! Map<String, dynamic> || item['kind'] != 'topup') continue;
      try {
        final product = Product.fromJson(item);
        // URL detail menggunakan code, bukan id atau base.
        if (codes.add(product.code)) products.add(product);
      } on FormatException {
        // Lewati entri katalog yang tidak valid.
      }
    }
    products.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return products;
  }

  Future<ProductDetail> fetchDetail(String code) async {
    final catalogue = await _request('/games/${Uri.encodeComponent(code)}/catalogue');
    final raw = catalogue['catalogues'];
    if (raw is! List) {
      throw const ProductServiceException('Field catalogues bukan daftar.');
    }
    final options = <ProductOption>[];
    final ids = <int>{};
    for (final item in raw) {
      if (item is! Map<String, dynamic>) continue;
      try {
        final option = ProductOption.fromJson(item);
        if (ids.add(option.id)) options.add(option);
      } on FormatException {
        // Lewati nominal yang tidak valid.
      }
    }
    final game = catalogue['game'];
    if (game is! Map<String, dynamic> || game['code'] != code) {
      throw const ProductServiceException('Kode game pada respons tidak sesuai.');
    }
    final fields = await _request('/games/fields', body: {'game': code});
    final info = fields['info'];
    if (info is! Map<String, dynamic>) {
      throw const ProductServiceException('Informasi persyaratan tidak tersedia.');
    }
    try {
      return ProductDetail(options: options,
        requirements: OrderRequirements.fromJson(info),
        base: game['base'] is String ? game['base'] as String : '');
    } on FormatException catch (e) {
      throw ProductServiceException(e.message);
    }
  }

  Future<Map<String, dynamic>> _request(String path, {Map<String, String>? body}) async {
    final uri = Uri.parse('$baseUrl$path');
    final http.Response response;
    try {
      response = await (body == null
        ? _client.get(uri, headers: {'Accept': 'application/json'})
        : _client.post(uri, headers: {'Accept': 'application/json', 'Content-Type': 'application/json'}, body: jsonEncode(body)))
        .timeout(_timeout);
    } on TimeoutException {
      throw const ProductServiceException('Permintaan melebihi 20 detik. Periksa koneksi internet.');
    } on http.ClientException catch (e) {
      throw ProductServiceException('Tidak dapat terhubung ke server. (${e.message})');
    }
    if (response.statusCode == 429) {
      throw const ProductServiceException('Batas permintaan API tercapai. Coba lagi beberapa menit kemudian.');
    }
    if (response.statusCode != 200) {
      throw ProductServiceException('Server mengembalikan status HTTP ${response.statusCode}.');
    }
    final dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ProductServiceException('Respons server bukan JSON yang valid.');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const ProductServiceException('Root respons bukan objek JSON.');
    }
    if (decoded['success'] != true) {
      throw ProductServiceException('API menolak permintaan: ${decoded['message'] ?? decoded['code'] ?? '-'}');
    }
    return decoded;
  }

  void dispose() => _client.close();
}
