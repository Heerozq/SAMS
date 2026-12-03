class PriceAlert {
  String id;
  String cropName;
  String market;
  double targetPrice;
  bool isAbove; // true if targeting price *above* targetPrice, false if *below*
  bool isActive;

  PriceAlert({
    required this.id,
    required this.cropName,
    required this.market,
    required this.targetPrice,
    this.isAbove = true,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'cropName': cropName,
    'market': market,
    'targetPrice': targetPrice,
    'isAbove': isAbove,
    'isActive': isActive,
  };

  factory PriceAlert.fromJson(Map<dynamic, dynamic> json) => PriceAlert(
    id: json['id'],
    cropName: json['cropName'],
    market: json['market'],
    targetPrice: json['targetPrice']?.toDouble() ?? 0.0,
    isAbove: json['isAbove'] ?? true,
    isActive: json['isActive'] ?? true,
  );
}
