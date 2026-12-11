/// Ringkasan simulasi; tidak menyimpan User ID, Server ID, atau data akun.
class SimulationOrder {
  final String productName;
  final String optionName;
  final String priceLabel;
  final DateTime createdAt;

  const SimulationOrder({required this.productName, required this.optionName,
    required this.priceLabel, required this.createdAt});

  Map<String, dynamic> toJson() => {
    'productName': productName,
    'optionName': optionName,
    'priceLabel': priceLabel,
    'createdAt': createdAt.toIso8601String(),
  };

  factory SimulationOrder.fromJson(Map<String, dynamic> json) => SimulationOrder(
    productName: json['productName'] as String,
    optionName: json['optionName'] as String,
    priceLabel: json['priceLabel'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
