/// Data satu game dari GET /games.
class Product {
  final int id;
  final String code;
  final String name;
  final String type;
  final String? imageUrl;
  final String base;

  const Product({required this.id, required this.code, required this.name,
    required this.type, required this.imageUrl, required this.base});

  factory Product.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final code = json['code'];
    final name = json['name'];
    if (id is! int || code is! String || code.trim().isEmpty ||
        name is! String || name.trim().isEmpty) {
      throw const FormatException('ID, kode atau nama game tidak valid.');
    }
    final image = json['image_url'];
    final uri = image is String ? Uri.tryParse(image) : null;
    return Product(id: id, code: code, name: name.trim(),
      type: json['kind'] is String ? json['kind'] as String : '',
      imageUrl: uri != null && uri.scheme == 'https' && uri.hasAuthority ? image as String : null,
      base: json['base'] is String ? json['base'] as String : '');
  }
}

/// Pilihan nominal dan harga dari GET /games/{code}/catalogue.
class ProductOption {
  final int id;
  final String name;
  final double amount;

  const ProductOption({required this.id, required this.name, required this.amount});

  factory ProductOption.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final amount = json['amount'];
    if (id is! int || name is! String || name.trim().isEmpty ||
        amount is! num || !amount.isFinite || amount < 0) {
      throw const FormatException('Nominal atau harga tidak valid.');
    }
    return ProductOption(id: id, name: name.trim(), amount: amount.toDouble());
  }

  // PlayPay mendokumentasikan harga dalam USD.
  String get priceLabel {
    var value = amount.toStringAsFixed(4);
    while (value.endsWith('0') && value.length - value.indexOf('.') > 3) {
      value = value.substring(0, value.length - 1);
    }
    return 'USD $value';
  }
}

class OrderRequirements {
  final List<String> fields;
  final String notes;

  const OrderRequirements({required this.fields, required this.notes});

  factory OrderRequirements.fromJson(Map<String, dynamic> json) {
    final raw = json['fields'];
    if (raw is! List || raw.any((field) => field is! String || field.trim().isEmpty)) {
      throw const FormatException('Daftar persyaratan tidak valid.');
    }
    return OrderRequirements(fields: raw.cast<String>().toSet().toList(),
      notes: json['notes'] is String ? json['notes'] as String : '');
  }

  static String labelFor(String field) {
    switch (field) {
      case 'userid': return 'User ID';
      case 'serverid': return 'Server ID';
      case 'charname': return 'Character Name';
      default: return field;
    }
  }
}

class ProductDetail {
  final List<ProductOption> options;
  final OrderRequirements requirements;
  final String base;

  const ProductDetail({required this.options, required this.requirements, required this.base});
}
